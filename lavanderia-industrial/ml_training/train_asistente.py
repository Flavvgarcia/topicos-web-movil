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
    # saludo (22)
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
    ("buen dia asistente", "saludo"),
    ("hola sistema", "saludo"),

    # consulta_folio (28)
    ("como va mi pedido LAV-2026-0001", "consulta_folio"),
    ("cual es el estado de mi orden LAV-2026-0002", "consulta_folio"),
    ("rastrear folio LAV-2026-0003", "consulta_folio"),
    ("es LAV-2026-0005", "consulta_folio"),
    ("LAV-2026-0004", "consulta_folio"),
    ("quiero saber de un folio", "consulta_folio"),
    ("quiero consultar un folio", "consulta_folio"),
    ("consulta de mi folio", "consulta_folio"),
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
    ("estatus de entrega del lote", "consulta_folio"),

    # consulta_catalogo (24)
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
    ("que programas existen en la planta", "consulta_catalogo"),
    ("cuanto vale el lavado industrial", "consulta_catalogo"),

    # explicacion_reglas (36)
    ("por que me salio desinfeccion termica", "explicacion_reglas"),
    ("porque me salio desengrasante alcalino intenso", "explicacion_reglas"),
    ("por que me asigno desengrasante alcalino intenso", "explicacion_reglas"),
    ("porque me salio ciclo delicado", "explicacion_reglas"),
    ("porque me salio ciclo estandar tibio", "explicacion_reglas"),
    ("por que me toco ese programa de lavado", "explicacion_reglas"),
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
    ("cuando se aplica desengrasante alcalino intenso", "explicacion_reglas"),
    ("cuando se usa desinfeccion termica", "explicacion_reglas"),
    ("por que mi lote de restaurante salio con desengrasante", "explicacion_reglas"),
    ("explicame el resultado de mi cotizacion", "explicacion_reglas"),
    ("por que el sistema eligio ese ciclo", "explicacion_reglas"),
    ("razon del programa asignado a mi orden", "explicacion_reglas"),
    ("porque salio ese ciclo en mi folio", "explicacion_reglas"),
    ("cual fue el criterio para elegir el ciclo", "explicacion_reglas"),
    ("explicacion tecnica del ciclo recomendado", "explicacion_reglas"),

    # solicitar_recomendacion (24)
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
    ("cotizar un nuevo pedido de lavanderia", "solicitar_recomendacion"),
    ("calcular tarifa de lavado para mi empresa", "solicitar_recomendacion"),

    # fuera_de_dominio (84)
    ("quien gano el partido de futbol ayer", "fuera_de_dominio"),
    ("quien gano el partido ayer", "fuera_de_dominio"),
    ("a que hora juega la seleccion mexicana", "fuera_de_dominio"),
    ("como quedo el marcador del juego de anoche", "fuera_de_dominio"),
    ("quien metio gol en la final de champions", "fuera_de_dominio"),
    ("cuantos mundiales tiene brasil", "fuera_de_dominio"),
    ("dame una receta para hacer panqueques", "fuera_de_dominio"),
    ("como se preparan los chilaquiles rojos", "fuera_de_dominio"),
    ("ingredientes para hacer pastel de chocolate", "fuera_de_dominio"),
    ("como cocinar arroz blanco esponjoso", "fuera_de_dominio"),
    ("cuanto es 25 por 48", "fuera_de_dominio"),
    ("resuelve esta ecuacion cuadratica", "fuera_de_dominio"),
    ("cuanto es la raiz cuadrada de 144", "fuera_de_dominio"),
    ("calcula la derivada de x al cuadrado", "fuera_de_dominio"),
    ("cuentame un chiste", "fuera_de_dominio"),
    ("dime algo gracioso para reir", "fuera_de_dominio"),
    ("como esta el clima en morelia hoy", "fuera_de_dominio"),
    ("va a llover manana en la ciudad", "fuera_de_dominio"),
    ("que temperatura hace afuera hoy", "fuera_de_dominio"),
    ("pronostico del tiempo para el fin de semana", "fuera_de_dominio"),
    ("recomiendame una pelicula de terror", "fuera_de_dominio"),
    ("cual es la mejor serie en netflix", "fuera_de_dominio"),
    ("de que trata la pelicula de inception", "fuera_de_dominio"),
    ("quien gano el oscar a mejor pelicula", "fuera_de_dominio"),
    ("cual es la capital de francia", "fuera_de_dominio"),
    ("donde queda machu picchu", "fuera_de_dominio"),
    ("cuantos habitantes tiene mexico", "fuera_de_dominio"),
    ("cual es el rio mas largo del mundo", "fuera_de_dominio"),
    ("ayudame con mi tarea de historia", "fuera_de_dominio"),
    ("cuando fue la revolucion mexicana", "fuera_de_dominio"),
    ("quien descubrio america", "fuera_de_dominio"),
    ("en que ano termino la segunda guerra mundial", "fuera_de_dominio"),
    ("que hora es en japon", "fuera_de_dominio"),
    ("escribeme un poema de amor", "fuera_de_dominio"),
    ("redacta una carta de despedida", "fuera_de_dominio"),
    ("inventa un cuento corto de ciencia ficcion", "fuera_de_dominio"),
    ("como reparar un motor de carro", "fuera_de_dominio"),
    ("por que no prende mi computadora", "fuera_de_dominio"),
    ("como programar un bucle en python", "fuera_de_dominio"),
    ("cual es la diferencia entre java y javascript", "fuera_de_dominio"),
    ("quien es el presidente actual", "fuera_de_dominio"),
    ("traduce esto al ingles por favor", "fuera_de_dominio"),
    ("como se dice perro en frances", "fuera_de_dominio"),
    ("recomiendame una cancion de rock", "fuera_de_dominio"),
    ("quien canta esta cancion", "fuera_de_dominio"),
    ("cuantos planetas tiene el sistema solar", "fuera_de_dominio"),
    ("a que distancia esta la luna de la tierra", "fuera_de_dominio"),
    ("dime las noticias de hoy", "fuera_de_dominio"),
    ("que paso hoy en el mundo", "fuera_de_dominio"),
    ("como hacer ejercicio en casa", "fuera_de_dominio"),
    ("rutina de cardio para bajar de peso", "fuera_de_dominio"),
    ("quien escribio don quijote de la mancha", "fuera_de_dominio"),
    ("resumen del libro cien anos de soledad", "fuera_de_dominio"),
    ("precio del dolar hoy en mexico", "fuera_de_dominio"),
    ("cuanto vale un bitcoin hoy", "fuera_de_dominio"),
    ("jugar adivina el numero", "fuera_de_dominio"),
    ("dime un dato curioso", "fuera_de_dominio"),
    ("que signo zodiacal soy si naci en abril", "fuera_de_dominio"),
    ("horoscopo de hoy para aries", "fuera_de_dominio"),
    ("como cuidar un gato pequeno", "fuera_de_dominio"),
    ("que comen las tortugas de agua", "fuera_de_dominio"),
    ("cual es el videojuego mas vendido de la historia", "fuera_de_dominio"),
    ("consejos para dormir mejor en la noche", "fuera_de_dominio"),
    ("que es la fotosintesis de las plantas", "fuera_de_dominio"),
    ("cuantos huesos tiene el cuerpo humano", "fuera_de_dominio"),
    ("donde comprar boletos de avion baratos", "fuera_de_dominio"),
    ("cual es la velocidad de la luz", "fuera_de_dominio"),
    ("explicame la teoria de la relatividad", "fuera_de_dominio"),
    ("como preparar cafe espresso", "fuera_de_dominio"),
    ("que medicamentos tomar para el dolor de cabeza", "fuera_de_dominio"),
    ("cuantos dias tiene un ano bisiesto", "fuera_de_dominio"),
    ("quien pinto la mona lisa", "fuera_de_dominio"),
    ("cual es la moneda oficial de japon", "fuera_de_dominio"),
    ("como aprender a tocar guitarra", "fuera_de_dominio"),
    ("dime los colores del arcoiris", "fuera_de_dominio"),
    ("que es la inteligencia artificial generativa", "fuera_de_dominio"),
    ("cual es el animal mas rapido del mundo", "fuera_de_dominio"),
    ("como se hace el pan artesanal", "fuera_de_dominio"),
    ("quien invento el telefono", "fuera_de_dominio"),
    ("cuantos continentes hay en el mundo", "fuera_de_dominio"),
    ("cual es la montana mas alta del mundo", "fuera_de_dominio"),
    ("dame consejos para estudiar mejor", "fuera_de_dominio"),
    ("que significa hakuna matata", "fuera_de_dominio"),
    ("asdfghjkl qwerty", "fuera_de_dominio"),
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

    pesos = {
        "fuera_de_dominio": 2.8,
        "saludo": 1.0,
        "consulta_folio": 1.0,
        "consulta_catalogo": 1.0,
        "explicacion_reglas": 1.25,
        "solicitar_recomendacion": 1.0,
    }

    pipeline = Pipeline([
        ("features", vectorizador),
        ("clf", LogisticRegression(max_iter=2000, C=10.0, class_weight=pesos, random_state=42)),
    ])

    pipeline.fit(X_train, y_train)
    y_pred = pipeline.predict(X_test)

    print(f"\nAccuracy del asistente en prueba: {accuracy_score(y_test, y_pred):.2%}")
    print("\nReporte por intencion:")
    print(classification_report(y_test, y_pred))

    MODEL_PATH.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(pipeline, MODEL_PATH)
    print(f"Modelo actualizado en: {MODEL_PATH}\n")


if __name__ == "__main__":
    entrenar()