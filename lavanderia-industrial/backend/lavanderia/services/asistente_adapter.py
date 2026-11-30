import json
import re
from pathlib import Path
import joblib
from django.conf import settings
from lavanderia.models import OrdenLote
from lavanderia.repositories import CatalogoRepository, OrdenLoteRepository

MODEL_ASISTENTE_PATH = Path(settings.BASE_DIR) / "ml_models" / "modelo_asistente.joblib"
CORPUS_PATH = Path(settings.BASE_DIR).parent / "ml_training" / "corpus_lavanderia.json"

_MODELO_ASISTENTE = joblib.load(MODEL_ASISTENTE_PATH)
with open(CORPUS_PATH, encoding="utf-8-sig") as f:
    _CORPUS = json.load(f)


class AsistenteResponseAdapter:
    _ultima_intencion: str | None = None

    @classmethod
    def _adaptar_salida(
        cls,
        intencion: str,
        confianza: float,
        respuesta: str,
        accion_sugerida: str | None = None,
        datos: dict | list | None = None,
    ) -> dict:
        cls._ultima_intencion = intencion
        return {
            "intencion": intencion,
            "confianza": round(confianza, 4),
            "respuesta": respuesta,
            "accion_sugerida": accion_sugerida,
            "datos": datos,
        }

    @staticmethod
    def _formatear_orden(orden: OrdenLote) -> str:
        extra_regla = (
            f"\n⚠️ Ajuste aplicado: {orden.motivo_correccion}."
            if orden.corregido_por_reglas
            else ""
        )
        return (
            f"📋 Folio {orden.folio} — {orden.cliente_nombre}\n"
            f"• Estado en planta: {orden.estado_proceso.upper()}\n"
            f"• Lote: {orden.peso_kg} kg ({orden.sector_cliente})\n"
            f"• Programa asignado: {orden.clase_final}\n"
            f"• Total: ${orden.total_cobrar} MXN{extra_regla}"
        )

    @classmethod
    def procesar_mensaje(cls, mensaje: str) -> dict:
        texto = mensaje.strip()
        if not texto:
            return cls._adaptar_salida(
                "saludo", 1.0, "Escribe tu consulta sobre folios, tarifas o ciclos de lavado."
            )

        texto_low = texto.lower()

        # Extracción de entidades y referencias temporales
        match_folio = re.search(r"LAV-\d{4}-\d+", texto, re.IGNORECASE)
        match_folio_corto = re.search(r"\b(?:folio|orden|pedido)\s*#?\s*(\d{1,4})\b", texto, re.IGNORECASE)
        match_ultimo = re.search(r"\b(ultim[oa]|reciente|acabo de hacer|mas nuevo|el que se hizo)\b", texto_low)
        match_kg = re.search(r"(\d+(?:\.\d+)?)\s*(?:kg|kilos?|kilogramos?)\b", texto_low)

        probs = _MODELO_ASISTENTE.predict_proba([texto])[0]
        clases = _MODELO_ASISTENTE.classes_
        idx_max = probs.argmax()
        intencion = str(clases[idx_max])
        confianza = float(probs[idx_max])

        # Priorización híbrida: entidades + memoria de contexto + umbral calibrado
        if match_folio or match_folio_corto or match_ultimo:
            intencion = "consulta_folio"
            confianza = max(confianza, 0.93)
        elif match_kg and any(k in texto_low for k in ["cotiz", "lavar", "costo", "cuanto", "lote", "ropa", "recom"]):
            intencion = "solicitar_recomendacion"
            confianza = max(confianza, 0.88)
        elif confianza < 0.25 and cls._ultima_intencion == "consulta_folio":
            intencion = "consulta_folio"
            confianza = 0.78
        elif confianza < 0.23:
            intencion = "fuera_de_dominio"

        if intencion == "saludo":
            return cls._adaptar_salida(
                intencion,
                confianza,
                "¡Hola! Soy el asistente inteligente de Lavandería Industrial. Puedo:\n"
                "• Rastrear órdenes por folio (ej. LAV-2026-0002), por cliente o mostrarte el último registrado.\n"
                "• Mostrarte el catálogo de ciclos y tarifas por kg.\n"
                "• Explicarte nuestras reglas sanitarias y textiles.\n"
                "• Ayudarte a iniciar una cotización.",
            )

        if intencion == "consulta_folio":
            if match_ultimo:
                ultima_orden = OrdenLote.objects.order_by("-id").first()
                if not ultima_orden:
                    return cls._adaptar_salida(
                        intencion, confianza, "Aún no hay órdenes registradas en la base de datos."
                    )
                return cls._adaptar_salida(
                    intencion,
                    confianza,
                    f"Este es el último folio registrado en planta:\n\n{cls._formatear_orden(ultima_orden)}",
                    datos={"folio": ultima_orden.folio, "estado": ultima_orden.estado_proceso},
                )

            folio_objetivo = None
            if match_folio:
                folio_objetivo = match_folio.group(0).upper()
            elif match_folio_corto:
                num = int(match_folio_corto.group(1))
                folio_objetivo = f"LAV-2026-{num:04d}"

            if folio_objetivo:
                orden = OrdenLoteRepository.obtener_por_folio(folio_objetivo)
                if not orden:
                    return cls._adaptar_salida(
                        intencion,
                        confianza,
                        f"No encontré ninguna orden registrada con el folio {folio_objetivo}. Verifica el número e intenta de nuevo.",
                    )
                return cls._adaptar_salida(
                    intencion,
                    confianza,
                    cls._formatear_orden(orden),
                    datos={"folio": orden.folio, "estado": orden.estado_proceso},
                )

            ordenes_recientes = list(OrdenLote.objects.order_by("-id")[:10])
            for o in ordenes_recientes:
                palabras_cliente = [p for p in o.cliente_nombre.lower().split() if len(p) > 3]
                if any(p in texto_low for p in palabras_cliente):
                    return cls._adaptar_salida(
                        intencion,
                        confianza,
                        f"Encontré la orden más reciente de {o.cliente_nombre}:\n\n{cls._formatear_orden(o)}",
                        datos={"folio": o.folio, "estado": o.estado_proceso},
                    )

            if ordenes_recientes:
                lista = "\n".join(
                    f"• {o.folio} — {o.cliente_nombre} ({o.estado_proceso.upper()})"
                    for o in ordenes_recientes[:4]
                )
                return cls._adaptar_salida(
                    intencion,
                    confianza,
                    "Con gusto. Dime el número de folio o el nombre del cliente que buscas.\n\n"
                    f"Últimos folios en planta:\n{lista}",
                )

            return cls._adaptar_salida(
                intencion,
                confianza,
                "Indícame tu número de folio (por ejemplo: LAV-2026-0001) para consultar su estatus.",
            )

        if intencion == "consulta_catalogo":
            programas = CatalogoRepository.listar_todos()
            lineas = [
                f"• {p.nombre}: ${p.tarifa_por_kg} MXN/kg ({p.duracion_min} min — {p.quimicos_base})"
                for p in programas
            ]
            msg = (
                "Estos son nuestros programas activos en catálogo:\n"
                + "\n".join(lineas)
                + "\n\nNota: El servicio Express (<12 hrs) aplica +20% sobre la tarifa base."
            )
            return cls._adaptar_salida(intencion, confianza, msg)

        if intencion == "explicacion_reglas":
            if any(k in texto_low for k in ["hospital", "termica", "75", "sanitaria", "quirurgico"]):
                explicacion = _CORPUS["regla_hospitalaria"]
            elif any(k in texto_low for k in ["lino", "delicado", "encog", "desengrasante", "65"]):
                explicacion = _CORPUS["regla_lino"]
            else:
                explicacion = f"{_CORPUS['general']}\n\n{_CORPUS['regla_hospitalaria']}"
            return cls._adaptar_salida(intencion, confianza, explicacion)

        if intencion == "solicitar_recomendacion":
            estimacion = ""
            if match_kg:
                kg = float(match_kg.group(1))
                min_costo = kg * 22.0
                max_costo = kg * 34.0
                estimacion = (
                    f"Para un lote de {kg:g} kg, el costo estimado oscila entre "
                    f"${min_costo:,.2f} y ${max_costo:,.2f} MXN según el ciclo asignado.\n\n"
                )
            return cls._adaptar_salida(
                intencion,
                confianza,
                f"{estimacion}Para obtener el ciclo oficial y el precio exacto según sector, textil y suciedad, abre nuestro Recomendador ML:",
                accion_sugerida="abrir_recomendador",
            )

        return cls._adaptar_salida(
            "fuera_de_dominio",
            confianza,
            "Lo siento, solo estoy entrenado para temas de nuestra lavandería industrial: seguimiento de folios, catálogo de ciclos, tarifas y explicación de reglas de lavado.",
        )
