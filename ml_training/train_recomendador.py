import random
from pathlib import Path
import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder

BASE_DIR = Path(__file__).resolve().parent
CSV_PATH = BASE_DIR / "dataset_lavado.csv"
MODEL_PATH = BASE_DIR.parent / "backend" / "ml_models" / "recomendador_lavado.joblib"


def generar_dataset(n_muestras: int = 300, seed: int = 42) -> pd.DataFrame:
    random.seed(seed)
    filas = []

    sectores = ["hoteleria", "hospitalario", "restaurante", "industrial"]
    textiles = ["algodon", "poliester", "lino", "quirurgico"]
    suciedades = ["ligera", "media", "grasa", "biologica"]

    for _ in range(n_muestras):
        sector = random.choice(sectores)
        textil = random.choice(textiles)
        suciedad = random.choice(suciedades)
        peso_kg = round(random.uniform(5.0, 120.0), 1)
        express = random.choice([0, 1])

        if suciedad == "biologica" or textil == "quirurgico":
            programa = "Desinfeccion_Termica_75C"
        elif sector == "hospitalario" and suciedad != "ligera":
            programa = "Desinfeccion_Termica_75C"
        elif suciedad == "grasa" or (sector in ["restaurante", "industrial"] and suciedad == "media"):
            programa = "Desengrasante_Alcalino_Intenso"
        elif textil in ["lino", "poliester"] and suciedad == "ligera":
            programa = "Ciclo_Delicado_Baja_Temp"
        else:
            programa = "Ciclo_Estandar_Tibio"

        filas.append({
            "peso_kg": peso_kg,
            "sector_cliente": sector,
            "tipo_textil": textil,
            "nivel_suciedad": suciedad,
            "servicio_express": express,
            "programa_recomendado": programa,
        })

    df = pd.DataFrame(filas)
    df.to_csv(CSV_PATH, index=False, encoding="utf-8")
    return df


def entrenar():
    df = generar_dataset()
    print(f"Dataset guardado en: {CSV_PATH} ({len(df)} registros)")

    X = df[["peso_kg", "sector_cliente", "tipo_textil", "nivel_suciedad", "servicio_express"]]
    y = df["programa_recomendado"]

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.25, random_state=42, stratify=y
    )

    preprocesador = ColumnTransformer(
        transformers=[
            ("cat", OneHotEncoder(handle_unknown="ignore"), ["sector_cliente", "tipo_textil", "nivel_suciedad"]),
            ("num", "passthrough", ["peso_kg", "servicio_express"]),
        ]
    )

    pipeline = Pipeline(
        steps=[
            ("preprocessor", preprocesador),
            ("classifier", RandomForestClassifier(n_estimators=120, random_state=42)),
        ]
    )

    pipeline.fit(X_train, y_train)
    y_pred = pipeline.predict(X_test)

    print(f"\nAccuracy en prueba: {accuracy_score(y_test, y_pred):.2%}")
    print("\nReporte de clasificación:")
    print(classification_report(y_test, y_pred))

    MODEL_PATH.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(pipeline, MODEL_PATH)
    print(f"Modelo exportado exitosamente en: {MODEL_PATH}")


if __name__ == "__main__":
    entrenar()
