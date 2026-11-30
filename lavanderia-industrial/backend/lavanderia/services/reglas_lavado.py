from abc import ABC, abstractmethod
import math
from pathlib import Path
import joblib
import pandas as pd
from django.conf import settings
from lavanderia.repositories import CatalogoRepository

MODEL_PATH = Path(settings.BASE_DIR) / "ml_models" / "recomendador_lavado.joblib"
_MODELO_CARGADO = joblib.load(MODEL_PATH)


class EstrategiaReglaLavado(ABC):
    @abstractmethod
    def aplicar(self, entrada: dict, clase_actual: str) -> tuple[str, str | None]:
        """Devuelve (nueva_clase, motivo_si_hubo_cambio)."""


class ReglaContaminacionBiologica(EstrategiaReglaLavado):
    def aplicar(self, entrada: dict, clase_actual: str) -> tuple[str, str | None]:
        if entrada["nivel_suciedad"] == "biologica" and clase_actual != "Desinfeccion_Termica_75C":
            return (
                "Desinfeccion_Termica_75C",
                "Protocolo de bioseguridad: todo lote con contaminación biológica requiere desinfección térmica a 75 °C sin importar el sector.",
            )
        return clase_actual, None


class ReglaSanitariaHospitalaria(EstrategiaReglaLavado):
    def aplicar(self, entrada: dict, clase_actual: str) -> tuple[str, str | None]:
        if entrada["sector_cliente"] == "hospitalario" and clase_actual != "Desinfeccion_Termica_75C":
            return (
                "Desinfeccion_Termica_75C",
                "Normativa sanitaria: todo lote del sector hospitalario requiere desinfección térmica a 75 °C sin importar el nivel de suciedad.",
            )
        return clase_actual, None


class ReglaProteccionLinoFino(EstrategiaReglaLavado):
    def aplicar(self, entrada: dict, clase_actual: str) -> tuple[str, str | None]:
        if (
            entrada["tipo_textil"] == "lino"
            and entrada["nivel_suciedad"] != "biologica"
            and entrada["sector_cliente"] != "hospitalario"
            and clase_actual == "Desengrasante_Alcalino_Intenso"
        ):
            return (
                "Ciclo_Delicado_Baja_Temp",
                "Protección textil: el lino natural no debe someterse a desengrasante alcalino a alta temperatura por riesgo de encogimiento.",
            )
        return clase_actual, None


class ReglaGrasaPesadaIndustrial(EstrategiaReglaLavado):
    def aplicar(self, entrada: dict, clase_actual: str) -> tuple[str, str | None]:
        if (
            entrada["nivel_suciedad"] in ("grasa", "alta")
            and entrada["tipo_textil"] not in ("lino", "delicado", "seda")
            and entrada["sector_cliente"] != "hospitalario"
            and clase_actual in ("Ciclo_Estandar_Tibio", "Ciclo_Delicado_Baja_Temp")
        ):
            return (
                "Desengrasante_Alcalino_Intenso",
                "Eficacia química: la suciedad por grasa pesada en textiles resistentes requiere desengrasante alcalino a 65 °C.",
            )
        return clase_actual, None


class ReglaIncertidumbreConservadora(EstrategiaReglaLavado):
    def aplicar(self, entrada: dict, clase_actual: str) -> tuple[str, str | None]:
        if entrada.get("confianza", 1.0) < 0.55 and not entrada.get("ya_corregido", False):
            if entrada["tipo_textil"] == "lino" and clase_actual != "Ciclo_Delicado_Baja_Temp":
                return (
                    "Ciclo_Delicado_Baja_Temp",
                    "Respaldo preventivo: baja certeza del modelo sobre fibra delicada; se asigna lavado a baja temperatura (30 °C).",
                )
        return clase_actual, None


class RecomendadorLavadoService:
    ESTRATEGIAS: list[EstrategiaReglaLavado] = [
        ReglaContaminacionBiologica(),
        ReglaSanitariaHospitalaria(),
        ReglaProteccionLinoFino(),
        ReglaGrasaPesadaIndustrial(),
        ReglaIncertidumbreConservadora(),
    ]

    @classmethod
    def evaluar(cls, datos_entrada: dict) -> dict:
        peso_kg = float(datos_entrada["peso_kg"])
        if peso_kg <= 0 or peso_kg > 5000:
            raise ValueError("El peso del lote debe ser mayor a 0 kg y máximo 5,000 kg.")

        sector = str(datos_entrada["sector_cliente"]).strip().lower()
        textil = str(datos_entrada["tipo_textil"]).strip().lower()
        suciedad = str(datos_entrada["nivel_suciedad"]).strip().lower()
        express = bool(datos_entrada.get("servicio_express", False))

        df_features = pd.DataFrame([{
            "peso_kg": peso_kg,
            "sector_cliente": sector,
            "tipo_textil": textil,
            "nivel_suciedad": suciedad,
            "servicio_express": 1 if express else 0,
        }])

        clase_predicha = str(_MODELO_CARGADO.predict(df_features)[0])
        probabilidades = _MODELO_CARGADO.predict_proba(df_features)[0]
        clases = _MODELO_CARGADO.classes_

        ranking = sorted(
            [
                {"clase": str(c), "probabilidad": round(float(p), 4)}
                for c, p in zip(clases, probabilidades)
            ],
            key=lambda x: x["probabilidad"],
            reverse=True,
        )
        confianza = ranking[0]["probabilidad"]

        clase_final = clase_predicha
        motivos = []
        entrada_normalizada = {
            "peso_kg": peso_kg,
            "sector_cliente": sector,
            "tipo_textil": textil,
            "nivel_suciedad": suciedad,
            "servicio_express": express,
            "confianza": confianza,
            "ya_corregido": False,
        }

        for estrategia in cls.ESTRATEGIAS:
            clase_final, motivo = estrategia.aplicar(entrada_normalizada, clase_final)
            if motivo:
                motivos.append(motivo)
                entrada_normalizada["ya_corregido"] = True

        corregido = clase_final != clase_predicha
        programa = CatalogoRepository.obtener_por_codigo(clase_final)
        tarifa_kg = float(programa.tarifa_por_kg) if programa else 25.0

        # Precios dinámicos: recargo express (+20%) y descuento B2B por volumen
        multiplicador_express = 1.20 if express else 1.0
        descuento_volumen = 0.15 if peso_kg >= 100 else (0.10 if peso_kg >= 50 else 0.0)
        costo_estimado = round(
            peso_kg * tarifa_kg * multiplicador_express * (1.0 - descuento_volumen), 2
        )

        cargas_lavadora = math.ceil(peso_kg / 50.0)
        duracion_ciclo = programa.duracion_min if programa else 50
        notas_operativas = [
            f"Cargas requeridas en lavadora industrial (50 kg/carga): {cargas_lavadora}.",
            f"Tiempo estimado en máquina: {duracion_ciclo} min por carga.",
        ]
        if descuento_volumen > 0:
            notas_operativas.append(
                f"Descuento B2B por volumen aplicado: -{int(descuento_volumen * 100)}%."
            )
        if express:
            notas_operativas.append("Prioridad Express (<12 hrs): +20% aplicado.")

        return {
            "clase_predicha": clase_predicha,
            "clase_final": clase_final,
            "nombre_programa": programa.nombre if programa else clase_final,
            "confianza": confianza,
            "corregido_por_reglas": corregido,
            "motivo_correccion": " ".join(motivos),
            "ranking_alternativas": ranking,
            "tarifa_por_kg": tarifa_kg,
            "descuento_volumen_pct": int(descuento_volumen * 100),
            "cargas_lavadora": cargas_lavadora,
            "explicacion_tecnica": " ".join(notas_operativas),
            "costo_estimado": costo_estimado,
        }