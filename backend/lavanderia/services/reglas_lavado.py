from abc import ABC, abstractmethod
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
        if entrada["tipo_textil"] == "lino" and entrada["nivel_suciedad"] != "biologica" and clase_actual == "Desengrasante_Alcalino_Intenso":
            return (
                "Ciclo_Delicado_Baja_Temp",
                "Protección textil: el lino natural no debe someterse a desengrasante alcalino a alta temperatura por riesgo de encogimiento.",
            )
        return clase_actual, None


class RecomendadorLavadoService:
    ESTRATEGIAS: list[EstrategiaReglaLavado] = [
        ReglaSanitariaHospitalaria(),
        ReglaProteccionLinoFino(),
    ]

    @classmethod
    def evaluar(cls, datos_entrada: dict) -> dict:
        peso_kg = float(datos_entrada["peso_kg"])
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
        }

        for estrategia in cls.ESTRATEGIAS:
            clase_final, motivo = estrategia.aplicar(entrada_normalizada, clase_final)
            if motivo:
                motivos.append(motivo)

        corregido = clase_final != clase_predicha
        programa = CatalogoRepository.obtener_por_codigo(clase_final)
        tarifa_kg = float(programa.tarifa_por_kg) if programa else 25.0
        multiplicador_express = 1.20 if express else 1.0
        costo_estimado = round(peso_kg * tarifa_kg * multiplicador_express, 2)

        return {
            "clase_predicha": clase_predicha,
            "clase_final": clase_final,
            "nombre_programa": programa.nombre if programa else clase_final,
            "confianza": confianza,
            "corregido_por_reglas": corregido,
            "motivo_correccion": " ".join(motivos),
            "ranking_alternativas": ranking,
            "tarifa_por_kg": tarifa_kg,
            "costo_estimado": costo_estimado,
        }
