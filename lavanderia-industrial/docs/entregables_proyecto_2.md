# Entregables — Proyecto 2: Asistente Inteligente Integrado y Motor Híbrido Ampliado

## 1. Código Actualizado (Backend + Flutter)

El código fuente completo del **Proyecto 2** está versionado en Git bajo la etiqueta **`v2.0-proyecto2`**, integrando el módulo conversacional sobre la arquitectura REST existente sin romper compatibilidad con las funcionalidades del Proyecto 1.

### Estructura Actualizada del Repositorio

```text
lavanderia-industrial/
├── backend/
│   ├── config/                       # Configuración global, CORS y enrutamiento raíz
│   ├── lavanderia/
│   │   ├── models.py                 # Entidades ProgramaLavado y OrdenLote (SQLite)
│   │   ├── repositories.py           # Patrón Repository (consultas de catálogo y folios)
│   │   ├── services/
│   │   │   ├── reglas_lavado.py      # Recomendador Random Forest + 5 Estrategias + Descuentos B2B
│   │   │   └── asistente_adapter.py  # Patrón Adapter (NLP + Regex + SQLite + Corpus + Memoria)
│   │   ├── views.py                  # Controladores REST (incluye POST /api/asistente/)
│   │   └── urls.py                   # Rutas /catalogo/, /recomendar/, /ordenes/, /asistente/
│   ├── ml_models/
│   │   ├── recomendador_lavado.joblib # Modelo Random Forest (Proyecto 1 mejorado)
│   │   └── modelo_asistente.joblib    # Modelo NLP TF-IDF híbrido + LogisticRegression (Proyecto 2)
│   └── db.sqlite3                    # Base de datos operativa con catálogo y órdenes de prueba
├── frontend_flutter/
│   └── lib/
│       ├── core/api/
│       │   └── api_client.dart       # Cliente HTTP centralizado (GET/POST)
│       ├── features/
│       │   ├── asistente/
│       │   │   └── asistente_screen.dart # Interfaz de chat, chips rápidos, confianza y redirección
│       │   ├── catalogo/             # Consulta y detalle de programas industriales
│       │   ├── recomendador/         # Formulario oficial ML + reglas + emisión de folio
│       │   ├── seguimiento/          # Rastreo de órdenes por folio
│       │   └── configuracion/        # Configuración dinámica de IP/puerto del servidor
│       └── main.dart                 # NavigationBar Material 3 (4 pestañas) + callback de navegación
├── ml_training/
│   ├── dataset_asistente.csv         # Dataset etiquetado de intenciones (9 clases)
│   ├── corpus_lavanderia.json        # Base de conocimiento normativo y operativo
│   ├── train_asistente.py            # Script de entrenamiento y exportación de modelo_asistente.joblib
│   └── train_model.py                # Script de entrenamiento de recomendador_lavado.joblib
└── docs/
    └── capturas/                     # Evidencias gráficas de Proyecto 1 y Proyecto 2
```

Para posicionarse en la versión final del Proyecto 2 dentro del repositorio:

```powershell
git checkout v2.0-proyecto2
```

---

## 2. Dataset y Script de Entrenamiento

### Base de Conocimiento (`ml_training/corpus_lavanderia.json`)
Almacena las respuestas verificadas del dominio sobre normativa sanitaria hospitalaria (75 °C), protección textil de lino fino (30 °C), desengrase alcalino (65 °C), servicio *Express* (`+20%`), logística de recolección B2B, facturación electrónica CFDI 4.0 y garantías de trazabilidad.

### Dataset Etiquetado (`ml_training/dataset_asistente.csv`)
Contiene **240 ejemplos naturales en español** distribuidos de forma balanceada en **9 intenciones** (`saludo`, `despedida`, `consulta_folio`, `consulta_catalogo`, `explicacion_reglas`, `solicitar_recomendacion`, `consulta_estadisticas`, `soporte_operativo` y `fuera_de_dominio`), incluyendo variantes coloquiales, consultas sin tilde y referencias temporales.

| Texto de Entrada (`texto`) | Intención Etiquetada (`intencion`) | Comportamiento del Backend |
| :--- | :--- | :--- |
| `"hola buen dia"` | `saludo` | Presenta capacidades del asistente y ejemplos de consulta. |
| `"muchas gracias por la ayuda"` | `despedida` | Cierra cordialmente manteniendo disponibilidad en sesión. |
| `"cual es el estado de mi orden LAV-2026-0002"` | `consulta_folio` | Consulta SQLite (`OrdenLoteRepository`) y devuelve ficha del lote. |
| `"el ultimo que se hizo"` | `consulta_folio` | Recupera la última orden registrada (`OrdenLote.objects.order_by("-id").first()`). |
| `"cuanto cuesta el kilo de lavado"` | `consulta_catalogo` | Lista los 4 programas activos con tarifa/kg, duración y químicos. |
| `"por que me salio desinfeccion termica"` | `explicacion_reglas` | Extrae la normativa sanitaria del corpus (y contexto del último folio). |
| `"quiero cotizar 30 kg de ropa"` | `solicitar_recomendacion` | Ejecuta pre-evaluación ML y habilita el botón al Recomendador Oficial. |
| `"dame un resumen de la planta"` | `consulta_estadisticas` | Calcula en tiempo real órdenes, kilos lavados e ingresos desde SQLite. |
| `"emiten factura electronica"` | `soporte_operativo` | Informa políticas de CFDI 4.0, pagos SPEI/crédito y horarios. |
| `"quien gano el partido de futbol ayer"` | `fuera_de_dominio` | Rechaza la consulta fuera del alcance de la lavandería industrial. |

### Arquitectura del Script de Entrenamiento (`ml_training/train_asistente.py`)
* **Extracción de características (`FeatureUnion`):** Combina n-gramas de palabras (`TfidfVectorizer(ngram_range=(1, 2), strip_accents="unicode", sublinear_tf=True)`) con n-gramas de caracteres (`analyzer="char_wb", ngram_range=(3, 5)`), logrando tolerancia a errores tipográficos, plurales y omisión de acentos.
* **Clasificador:** `LogisticRegression(max_iter=1200, C=6.0, random_state=42)` evaluado mediante partición estratificada `80%` entrenamiento / `20%` prueba (`train_test_split(..., stratify=y)`).

---

## 3. Artefacto del Modelo e Instrucciones Inequívocas para Generarlo

El artefacto entrenado se encuentra incluido y listo para producción en:
`backend/ml_models/modelo_asistente.joblib`

### Instrucciones Exactas de Regeneración desde Cero

1. **Abrir una terminal en la raíz del proyecto y activar el entorno virtual:**
   ```powershell
   cd "lavanderia-industrial"
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
   .venv\Scripts\Activate.ps1
   ```
2. **Ejecutar el script de entrenamiento (genera `dataset_asistente.csv`, imprime métricas de precisión por intención y exporta `modelo_asistente.joblib`):**
   ```powershell
   python ml_training\train_asistente.py
   ```
3. **Reiniciar el servidor Django para cargar el nuevo binario en memoria:**
   ```powershell
   cd backend
   python manage.py runserver 0.0.0.0:8000
   ```
4. **Ejecutar el cliente Flutter en una segunda terminal:**
   ```powershell
   cd "lavanderia-industrial\frontend_flutter"
   flutter run -d windows
   ```

---

## 4. Capturas del Chat

Las evidencias gráficas del asistente conversacional están almacenadas en `docs/capturas/`:

* **Saludo (`docs/capturas/Saludo.png`):** Clasificación `saludo` y despliegue de capacidades operativas del asistente.
* **Consulta con folio (`docs/capturas/Consulta_confolio.png`):** Búsqueda real en SQLite (`intencion: consulta_folio`) mostrando cliente, estado del lote en planta, peso, ciclo asignado y total a cobrar.
* **Pregunta del dominio (`docs/capturas/Pregunta_del_dominio.png`):** Respuesta normativa extraída del corpus técnico (`explicacion_reglas` / `consulta_catalogo`) sobre los criterios de lavado industrial.
* **Fuera de dominio (`docs/capturas/Fuera_de_dominio.png`):** Bloqueo controlado (`intencion: fuera_de_dominio`) ante preguntas ajenas al dominio de la lavandería.

---

## 5. Enfoque del Asistente y Por Qué No Inventa la Decisión del Recomendador

El asistente adopta un **enfoque híbrido y acotado al dominio** que combina un clasificador NLP ligero (`TF-IDF` híbrido + `LogisticRegression`), extracción determinista de entidades mediante expresiones regulares (folios `LAV-AAAA-NNNN`, pesos en kg, nombres de cliente y contexto conversacional) y consultas directas a SQLite y a un corpus técnico verificado.

**Por qué no inventa ni sustituye la decisión del recomendador:** En una lavandería industrial, asignar un ciclo de lavado implica riesgos críticos de bioseguridad (inactivación térmica de patógenos hospitalarios a 75 °C) e integridad textil (prevención de encogimiento en fibras delicadas como el lino). Un modelo conversacional de lenguaje está diseñado para comprender la *intención* del usuario, no para sustituir una evaluación fisicoquímica estructurada ni para generar respuestas libres sin control. Por ello, ante una solicitud de cotización o recomendación (`solicitar_recomendacion`), el asistente **nunca improvisa un ciclo por su cuenta**: delega el cálculo al servicio oficial `RecomendadorLavadoService` (Random Forest + motor determinista de reglas) y devuelve la acción `abrir_recomendador`, habilitando en Flutter el botón **`Ir al Recomendador Oficial`** para que toda orden registrada pase obligatoriamente por el formulario validado, el ranking probabilístico y las reglas de seguridad de planta.

---

## 6. Análisis de Patrones Web y Móvil Actualizado

### Patrones en la Capa Web / Backend (Django + REST Framework)

| Patrón de Diseño | Ubicación en el Código | Función y Beneficio en el Sistema |
| :--- | :--- | :--- |
| **Adapter** *(Nuevo)* | `AsistenteResponseAdapter` en `backend/lavanderia/services/asistente_adapter.py`. | Adapta las salidas heterogéneas del modelo NLP (`predict_proba`), extractores regex, consultas ORM y `corpus_lavanderia.json` hacia una interfaz JSON uniforme (`intencion`, `confianza`, `respuesta`, `accion_sugerida`, `datos`) desacoplada de Flutter. |
| **Front Controller** | `config/urls.py`, `lavanderia/urls.py` y `@api_view` en `views.py`. | Centraliza el enrutamiento HTTP, validación de métodos, negociación JSON y CORS, incorporando `POST /api/asistente/` bajo el mismo punto de control. |
| **Repository** | `CatalogoRepository` y `OrdenLoteRepository` en `backend/lavanderia/repositories.py`. | Reutilizado tanto por las vistas transaccionales como por `AsistenteResponseAdapter` para consultar folios, clientes y tarifas vigentes sin duplicar lógica ORM. |
| **Strategy** *(Ampliado)* | `EstrategiaReglaLavado` en `backend/lavanderia/services/reglas_lavado.py`. | Encapsula 5 reglas deterministas intercambiables (`ReglaContaminacionBiologica`, `ReglaSanitariaHospitalaria`, `ReglaProteccionLinoFino`, `ReglaGrasaPesadaIndustrial`, `ReglaIncertidumbreConservadora`) sobre la predicción ML. |
| **Service Layer** | `RecomendadorLavadoService` en `reglas_lavado.py`. | Orquesta inferencia ML, reglas de negocio, cargas de máquina (50 kg) y descuentos B2B por volumen, siendo invocado tanto por `/api/recomendar/` como por la pre-cotización del chat. |

### Patrones en la Capa Móvil / Escritorio (Flutter)

| Patrón de Diseño | Ubicación en el Código | Función y Beneficio en el Sistema |
| :--- | :--- | :--- |
| **Feature-First Modular Architecture** | `frontend_flutter/lib/features/asistente/` (`asistente_screen.dart`, `MensajeChat`). | Integra la interfaz conversacional como un módulo autónomo con su propio modelo de dominio sin acoplarse ni modificar las pantallas de catálogo, recomendador o seguimiento. |
| **Gateway / Centralized API Client** | `ApiClient` en `frontend_flutter/lib/core/api/api_client.dart`. | Centraliza las llamadas `POST /api/asistente/`, el parseo JSON, el manejo uniforme de errores de red y la URL configurable del servidor. |
| **Observer / Callback Navigation** | `VoidCallback onIrARecomendador` inyectado desde `main.dart` hacia `AsistenteScreen`. | Desacopla la vista del chat del `NavigationBar` principal, permitiendo cambiar de pestaña automáticamente cuando el backend sugiere abrir el recomendador oficial. |
| **Reactive State Management** | `StatefulWidget` + `ScrollController` + `LinearProgressIndicator`. | Gestiona de forma reactiva el historial de burbujas, chips de sugerencia rápida, indicadores de confianza e intención y desplazamiento automático en tiempo real. |