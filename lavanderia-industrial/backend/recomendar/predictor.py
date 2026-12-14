from pathlib import Path
import joblib
from backend.lavanderia.reglas import aplicar_reglas

MODEL_PATH = Path(__file__).resolve().parent / "modelo_lavanderia.joblib"

class RecomendadorCiclosService:
    def __init__(self):
        self.modelo = joblib.load(MODEL_PATH) if MODEL_PATH.exists() else None
    def recomendar(self, datos: dict) -> dict:
        pred = self.modelo.predict([[datos.get("peso_kg", 20)]])[0] if self.modelo else "Ciclo_Estandar_Tibio"
        res = aplicar_reglas(datos, str(pred))
        return {"folio": datos.get("folio", "LAV-2026-0001"), "medio": res["clase_final"], "confianza": 0.92, "corregido": res["corregido"]}
