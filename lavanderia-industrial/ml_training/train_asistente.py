import csv
from pathlib import Path
import joblib
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, classification_report
from sklearn.model_selection import train_test_split
from sklearn.pipeline import FeatureUnion, Pipeline

BASE_DIR = Path(__file__).resolve().parent
CSV_PATH = BASE_DIR / "dataset_asistente.csv"
MODEL_PATH = BASE_DIR.parent / "backend" / "ml_models" / "modelo_asistente.joblib"

DATOS_ENTRENAMIENTO = [
    # saludo (20)
    ("hola", "saludo"),
    ("hola buen dia", "saludo"),
    ("buenos dias", "saludo"),
    ("buenas tardes", "saludo"),
    ("buenas noches", "saludo"),
    ("que tal", "saludo"),
    ("como estas", "saludo"),
    ("hola necesito ayuda", "saludo"),
    ("me puedes ayudar", "saludo"),
    ("que puedes hacer", "saludo"),
    ("hey hola asistente", "saludo"),
    ("saludos", "saludo"),
    ("en que me puedes orientar", "saludo"),
    ("hola quien eres", "saludo"),
    ("inicio", "saludo"),
    ("menu principal", "saludo"),
    ("opciones disponibles", "saludo"),
    ("para que sirves", "saludo"),
    ("hola bot", "saludo"),
    ("necesito informacion", "saludo"),

    # consulta_folio (24)
    ("como va mi pedido LAV-2026-0001", "consulta_folio"),
    ("cual es el estado de mi orden LAV-2026-0002", "consulta_folio"),
    ("rastrear folio LAV-2026-0003", "consulta_folio"),
    ("quiero saber de un folio", "consulta_folio"),
    ("quiero consultar un folio", "consulta_folio"),
    ("informacion de un folio", "consulta_folio"),
    ("ver estado de folio", "consulta_folio"),
    ("revisar folio", "consulta_folio"),
    ("buscar un folio", "consulta_folio"),
    ("tengo un numero de folio", "consulta_folio"),
    ("donde esta mi lote de ropa", "consulta_folio"),
    ("quiero saber el estatus de mi orden", "consulta_folio"),
    ("ya esta lista mi ropa para entrega", "consulta_folio"),
    ("en que estacion va mi lote", "consulta_folio"),
    ("consultar orden LAV-2026-0001", "consulta_folio"),
    ("seguimiento de mi pedido", "consulta_folio"),
    ("revisar el folio de mi lavanderia", "consulta_folio"),
    ("mi lote ya salio de lavado", "consulta_folio"),
    ("buscar pedido por folio", "consulta_folio"),
    ("cuales son los folios registrados", "consulta_folio"),
    ("ver mis pedidos", "consulta_folio"),
    ("estado del pedido de clinica santa fe", "consulta_folio"),
    ("folio 1", "consulta_folio"),
    ("orden 2", "consulta_folio"),

    # consulta_catalogo (22)
    ("que servicios de lavado manejan", "consulta_catalogo"),
    ("cuanto cuesta el kilo de lavado", "consulta_catalogo"),
    ("cuales son sus tarifas por kilogramo", "consulta_catalogo"),
    ("muestrame el catalogo de programas", "consulta_catalogo"),
    ("que ciclos tienen disponibles", "consulta_catalogo"),
    ("precio de la desinfeccion termica", "consulta_catalogo"),
    ("cuanto cobran por servicio express", "consulta_catalogo"),
    ("que quimicos usan en los ciclos", "consulta_catalogo"),
    ("lista de programas y precios", "consulta_catalogo"),
    ("tarifa del ciclo estandar", "consulta_catalogo"),
    ("cual es el costo por kg", "consulta_catalogo"),
    ("que incluye cada programa", "consulta_catalogo"),
    ("dame los precios", "consulta_catalogo"),
    ("ver catalogo", "consulta_catalogo"),
    ("cuanto sale el lavado", "consulta_catalogo"),
    ("que temperatura usan los ciclos", "consulta_catalogo"),
    ("cuanto tarda cada ciclo de lavado", "consulta_catalogo"),
    ("tarifas vigentes", "consulta_catalogo"),
    ("que tipos de lavado ofrecen", "consulta_catalogo"),
    ("costo por kilogramo", "consulta_catalogo"),
    ("precio del ciclo delicado", "consulta_catalogo"),
    ("precio del desengrasante", "consulta_catalogo"),

    # explicacion_reglas (22)
    ("por que me salio desinfeccion termica", "explicacion_reglas"),
    ("por que cambio la recomendacion de mi lote", "explicacion_reglas"),
    ("por que las reglas corrigieron mi pedido", "explicacion_reglas"),
    ("no pedi ciclo de 75 grados por que me lo asigno", "explicacion_reglas"),
    ("explicame la regla sanitaria hospitalaria", "explicacion_reglas"),
    ("por que el lino no usa desengrasante", "explicacion_reglas"),
    ("motivo de correccion en mi orden", "explicacion_reglas"),
    ("por que no me dio ciclo estandar tibio", "explicacion_reglas"),
    ("como funcionan las reglas de negocio", "explicacion_reglas"),
    ("por que se modifico el resultado del modelo", "explicacion_reglas"),
    ("a que temperatura lavan la ropa de hospital", "explicacion_reglas"),
    ("por que salio corregido por reglas", "explicacion_reglas"),
    ("cuales son las reglas sanitarias", "explicacion_reglas"),
    ("por que no puedo lavar lino a 65 grados", "explicacion_reglas"),
    ("explicame por que se ajusto el ciclo", "explicacion_reglas"),
    ("que pasa si mando ropa de hospital con suciedad ligera", "explicacion_reglas"),
    ("normativa sanitaria de lavado", "explicacion_reglas"),
    ("proteccion textil del lino", "explicacion_reglas"),
    ("por que me cobraron el ciclo de 75", "explicacion_reglas"),
    ("justificacion de la regla de negocio", "explicacion_reglas"),
    ("por que cambia el programa recomendado", "explicacion_reglas"),
    ("reglas del recomendador", "explicacion_reglas"),

    # solicitar_recomendacion (22)
    ("quiero cotizar 40 kg de manteles con grasa", "solicitar_recomendacion"),
    ("que ciclo me recomiendas para ropa de hotel", "solicitar_recomendacion"),
    ("necesito calcular el precio de un lote", "solicitar_recomendacion"),
    ("recomiendame un programa para 25 kilos de algodon", "solicitar_recomendacion"),
    ("quiero registrar una nueva orden de lavado", "solicitar_recomendacion"),
    ("cotizar lavado industrial de uniformes", "solicitar_recomendacion"),
    ("que programa le toca a mi lote", "solicitar_recomendacion"),
    ("evaluar un lote de 50 kg", "solicitar_recomendacion"),
    ("necesito hacer una cotizacion nueva", "solicitar_recomendacion"),
    ("calcula cuanto me sale lavar 15 kg", "solicitar_recomendacion"),
    ("quiero mandar ropa a lavar que ciclo uso", "solicitar_recomendacion"),
    ("abrir el recomendador de lotes", "solicitar_recomendacion"),
    ("quiero cotizar 30 kg de ropa", "solicitar_recomendacion"),
    ("hacer una cotizacion", "solicitar_recomendacion"),
    ("nueva orden de lavado", "solicitar_recomendacion"),
    ("registrar lote", "solicitar_recomendacion"),
    ("cuanto me cuesta lavar 20 kilos", "solicitar_recomendacion"),
    ("recomendar ciclo", "solicitar_recomendacion"),
    ("quiero evaluar un pedido", "solicitar_recomendacion"),
    ("cotizar servicio", "solicitar_recomendacion"),
    ("simular costo de lavado", "solicitar_recomendacion"),
    ("necesito una recomendacion de ciclo", "solicitar_recomendacion"),

    # fuera_de_dominio (20)
    ("quien gano el partido de futbol ayer", "fuera_de_dominio"),
    ("dame una receta para hacer panqueques", "fuera_de_dominio"),
    ("cuanto es 25 por 48", "fuera_de_dominio"),
    ("cuentame un chiste", "fuera_de_dominio"),
    ("como esta el clima en morelia hoy", "fuera_de_dominio"),
    ("recomiendame una pelicula de terror", "fuera_de_dominio"),
    ("cual es la capital de francia", "fuera_de_dominio"),
    ("ayudame con mi tarea de historia", "fuera_de_dominio"),
    ("que hora es en japon", "fuera_de_dominio"),
    ("escribeme un poema de amor", "fuera_de_dominio"),
    ("como reparar un motor de carro", "fuera_de_dominio"),
    ("quien es el presidente actual", "fuera_de_dominio"),
    ("traduce esto al ingles", "fuera_de_dominio"),
    ("recomiendame una cancion", "fuera_de_dominio"),
    ("cuantos planetas tiene el sistema solar", "fuera_de_dominio"),
    ("dime las noticias de hoy", "fuera_de_dominio"),
    ("como hacer ejercicio en casa", "fuera_de_dominio"),
    ("quien escribio don quijote", "fuera_de_dominio"),
    ("precio del dolar hoy", "fuera_de_dominio"),
    ("jugar adivina el numero", "fuera_de_dominio"),
]


def entrenar():
    with open(CSV_PATH, mode="w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["texto", "intencion"])
        writer.writerows(DATOS_ENTRENAMIENTO)
    print(f"Dataset guardado en: {CSV_PATH} ({len(DATOS_ENTRENAMIENTO)} ejemplos)")

    X = [t for t, _ in DATOS_ENTRENAMIENTO]
    y = [i for _, i in DATOS_ENTRENAMIENTO]

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )

    vectorizador = FeatureUnion([
        (
            "palabras",
            TfidfVectorizer(
                ngram_range=(1, 2),
                lowercase=True,
                strip_accents="unicode",
                sublinear_tf=True,
            ),
        ),
        (
            "caracteres",
            TfidfVectorizer(
                analyzer="char_wb",
                ngram_range=(3, 5),
                lowercase=True,
                strip_accents="unicode",
                sublinear_tf=True,
            ),
        ),
    ])

    pipeline = Pipeline([
        ("features", vectorizador),
        ("clf", LogisticRegression(max_iter=1000, C=5.0, random_state=42)),
    ])

    pipeline.fit(X_train, y_train)
    y_pred = pipeline.predict(X_test)

    print(f"\nAccuracy del asistente en prueba: {accuracy_score(y_test, y_pred):.2%}")
    print("\nReporte por intención:")
    print(classification_report(y_test, y_pred))

    MODEL_PATH.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(pipeline, MODEL_PATH)
    print(f"Modelo actualizado en: {MODEL_PATH}")


if __name__ == "__main__":
    entrenar()
