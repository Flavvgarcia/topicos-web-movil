# Entregables — Proyecto 1: Sistema Inteligente de Recomendación y Gestión de Lavandería Industrial

---

## 1. Código Backend y Flutter

El código fuente del **Proyecto 1** se encuentra versionado y congelado en el repositorio Git bajo la etiqueta **`v1.0-proyecto1`**, estructurado en dos capas desacopladas (API REST en Django + cliente multiplataforma en Flutter):

```text
lavanderia-industrial/
├── backend/                          # Backend en Django + Django REST Framework
│   ├── config/
│   │   ├── settings.py               # Configuración de SQLite, DRF y CORS
│   │   └── urls.py                   # Enrutador raíz (/api/)
│   ├── lavanderia/
│   │   ├── models.py                 # Modelos ProgramaLavado y OrdenLote
│   │   ├── repositories.py           # Patrón Repository (consultas y folios LAV-AAAA-NNNN)
│   │   ├── services/
│   │   │   └── reglas_lavado.py      # Inferencia Random Forest + Patrón Strategy
│   │   ├── views.py                  # Controladores REST (catálogo, recomendador, órdenes)
│   │   └── urls.py                   # Endpoints /catalogo/, /recomendar/, /ordenes/
│   ├── ml_models/
│   │   └── recomendador_lavado.joblib # Modelo Random Forest serializado
│   └── manage.py
├── frontend_flutter/                 # Aplicación cliente en Flutter (Windows / Android / iOS)
│   └── lib/
│       ├── core/api/
│       │   └── api_client.dart       # Cliente HTTP centralizado y URL configurable
│       ├── features/
│       │   ├── catalogo/             # Listado con búsqueda y detalle de cada ciclo
│       │   ├── recomendador/         # Formulario de lote, ranking ML y registro de orden
│       │   ├── seguimiento/          # Rastreo en tiempo real por número de folio
│       │   └── configuracion/        # Diálogo de configuración de IP/puerto del servidor
│       └── main.dart                 # Punto de entrada y navegación Material 3
├── ml_training/
│   └── train_model.py                # Script de generación de datos y entrenamiento ML
└── docs/
    └── capturas/                     # Evidencias gráficas del flujo completo
```

Para posicionarse exactamente en la versión congelada del Proyecto 1 dentro del repositorio:

```powershell
git checkout v1.0-proyecto1
```

---

## 2. Instrucciones de Instalación y Ejecución

### Requisitos Previos
* **Python 3.12** o superior.
* **Flutter SDK 3.x** con soporte habilitado para escritorio en Windows (`flutter config --enable-windows-desktop`).

### Paso 1: Configurar y levantar el Backend (Django + REST Framework)

```powershell
# 1. Entrar a la raíz del proyecto y crear/activar el entorno virtual
cd "lavanderia-industrial"
python -m venv .venv
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
.venv\Scripts\Activate.ps1

# 2. Instalar dependencias del servidor y Machine Learning
pip install django djangorestframework django-cors-headers scikit-learn pandas joblib

# 3. Ejecutar migraciones de base de datos SQLite e iniciar el servidor
cd backend
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

La API quedará escuchando en `http://127.0.0.1:8000/api/` (así como en la IP local de la red).

### Paso 2: Configurar y ejecutar la Aplicación Flutter

En una segunda terminal:

```powershell
cd "lavanderia-industrial\frontend_flutter"
flutter pub get
flutter run -d windows
```

> **Nota de conectividad:** Si el servidor Django corre en otra computadora dentro de la red local, presiona el ícono de engrane (**Configurar URL del servidor**) en la esquina superior derecha de la aplicación e ingresa `http://<IP_DEL_SERVIDOR>:8000`.

---

## 3. Datos de Prueba y Regeneración del `.joblib`

### Catálogo Base y Tarifas Cargadas en SQLite

| Código de Clase | Programa Industrial | Temperatura | Duración | Tarifa Base |
| :--- | :--- | :---: | :---: | :---: |
| `Ciclo_Estandar_Tibio` | Ciclo Estándar Tibio | 45 °C | 50 min | $22.00 MXN/kg |
| `Ciclo_Delicado_Baja_Temp` | Ciclo Delicado Baja Temperatura | 30 °C | 40 min | $26.00 MXN/kg |
| `Desengrasante_Alcalino_Intenso` | Desengrasante Alcalino Intenso | 65 °C | 65 min | $29.50 MXN/kg |
| `Desinfeccion_Termica_75C` | Desinfección Térmica Hospitalaria | 75 °C | 75 min | $34.00 MXN/kg |

*(La modalidad **Servicio Express `< 12 hrs`** aplica un multiplicador de `1.20x` sobre la tarifa base por kilogramo).*

### Casos de Prueba (`POST /api/recomendar/` y `POST /api/ordenes/`)

| Caso de Prueba | Payload JSON de Entrada | Resultado Esperado |
| :--- | :--- | :--- |
| **1. Hotelería Estándar** | `{"cliente_nombre": "Hotel Real", "peso_kg": 25, "sector_cliente": "hoteleria", "tipo_textil": "algodon", "nivel_suciedad": "media", "servicio_express": false}` | `Ciclo_Estandar_Tibio` — **$550.00 MXN** |
| **2. Restaurante con Grasa (Express)** | `{"cliente_nombre": "Bistro Centro", "peso_kg": 30, "sector_cliente": "restaurante", "tipo_textil": "mezcla", "nivel_suciedad": "grasa", "servicio_express": true}` | `Desengrasante_Alcalino_Intenso` — **$1,062.00 MXN** |
| **3. Corrección Hospitalaria** | `{"cliente_nombre": "Clínica Santa Fe", "peso_kg": 18, "sector_cliente": "hospitalario", "tipo_textil": "algodon", "nivel_suciedad": "ligera", "servicio_express": false}` | Corrige a `Desinfeccion_Termica_75C` — **$612.00 MXN** |
| **4. Corrección Lino Fino** | `{"cliente_nombre": "Eventos Gala", "peso_kg": 12, "sector_cliente": "hoteleria", "tipo_textil": "lino", "nivel_suciedad": "grasa", "servicio_express": false}` | Corrige a `Ciclo_Delicado_Baja_Temp` — **$312.00 MXN** |

### Cómo Regenerar `recomendador_lavado.joblib`

El artefacto de Machine Learning encapsula un `Pipeline` de Scikit-learn compuesto por un `ColumnTransformer` (`OneHotEncoder` para `sector_cliente`, `tipo_textil`, `nivel_suciedad` y `StandardScaler` para `peso_kg` y `servicio_express`) seguido de un clasificador **`RandomForestClassifier`**.

Para reentrenar el modelo desde cero y sobrescribir el binario de producción:

```powershell
cd "lavanderia-industrial"
.venv\Scripts\Activate.ps1
python ml_training\train_model.py
```

El script genera el conjunto de entrenamiento estratificado, imprime las métricas de evaluación (`accuracy` y reporte de clasificación) y exporta nuevamente el archivo en `backend/ml_models/recomendador_lavado.joblib`.

---

## 4. Capturas del Flujo Completo

Las evidencias gráficas del flujo completo (`entradas → recomendación → reglas → registro → folio`) se encuentran guardadas en `docs/capturas/`:

* **Catálogo y detalle de programas (`docs/capturas/Catalogo.png` y `docs/capturas/Detalle.png`):** Listado interactivo con buscador por programa, temperatura o químico y vista detallada de parámetros técnicos.
* **Captura de entradas (`docs/capturas/Recomendar.png`):** Formulario en Flutter donde se ingresan cliente, peso en kg, sector, tipo de textil, nivel de suciedad y opción de servicio Express.
* **Recomendación ML y aplicación de reglas (`docs/capturas/Resultado_recomendador.png`):** Pantalla de resultados con la decisión final, nivel de confianza del modelo, tarjeta de alerta cuando interviene una regla de negocio y barras de probabilidad de las 4 clases.
* **Registro transaccional y emisión de folio (`docs/capturas/Resultado_folio.png`):** Confirmación de guardado en SQLite mediante `POST /api/ordenes/` con asignación automática del folio único `LAV-2026-NNNN`.
* **Rastreo por folio (`docs/capturas/Rastreo_folio.png`):** Consulta en tiempo real mediante `GET /api/ordenes/<folio>/` mostrando el estado operativo del lote en planta.

---

## 5. Caso en el que las Reglas Corrigen al Modelo

### Entradas del Caso
* **Cliente:** Clínica Santa Fe
* **Peso del lote:** `18.0 kg`
* **Sector del cliente:** `hospitalario`
* **Tipo de textil:** `algodon`
* **Nivel de suciedad:** `ligera`
* **Servicio Express:** `false`

### Ejecución y Explicación Técnica
1. **Predicción Inicial del Modelo (`clase_predicha`):** El *Random Forest* evalúa las características físicas de la prenda (algodón con suciedad ligera, sin grasa ni fluidos visibles) y predice **`Ciclo_Estandar_Tibio`** (45 °C, $22.00 MXN/kg).
2. **Intervención de la Regla de Negocio (`clase_final`):** El servicio `RecomendadorLavadoService` ejecuta su cadena de estrategias antes de emitir el veredicto. La clase **`ReglaSanitariaHospitalaria`** detecta `sector_cliente == "hospitalario"` y fuerza la transición hacia **`Desinfeccion_Termica_75C`** (75 °C, $34.00 MXN/kg), activando la bandera `corregido_por_reglas: true`.
3. **Justificación Operativa:** En una lavandería industrial, confiar exclusivamente en la probabilidad estadística de un modelo ML representa un riesgo sanitario crítico: un ciclo tibio a 45 °C no elimina carga microbiológica nosocomial en ropa clínica aunque parezca limpia a simple vista. Por normativa sanitaria obligatoria, cualquier textil proveniente del sector hospitalario debe desinfectarse térmicamente a 75 °C con peróxido. De igual manera, **`ReglaProteccionLinoFino`** intercepta lotes de lino sin riesgo biológico que el modelo envíe a desengrasante alcalino a 65 °C y los redirige a **`Ciclo_Delicado_Baja_Temp`** (30 °C) para evitar encogimiento irreversible.

---

## 6. Qué Recomienda Nuestro Sistema Frente al Ejemplo de Clase

A diferencia del ejemplo básico de clase —donde un modelo supervisado aislado se limita a devolver la etiqueta más probable sobre datos estáticos sin reglas de seguridad, persistencia ni interfaz operativa—, nuestro sistema implementa una **arquitectura híbrida orientada a producción que audita la inferencia estadística (*Random Forest*) mediante un motor determinista de reglas sanitarias y textiles**. Cuando el modelo propone un programa técnicamente inseguro para el sector o la fibra, el backend intercepta y corrige la decisión, documenta explícitamente la justificación normativa, calcula la tarifa exacta por kilogramo y urgencia *Express*, y persiste la operación en SQLite bajo un folio único trazable (`LAV-AAAA-NNNN`) desde una aplicación cliente en Flutter.

---

## 7. Análisis de Patrones de Diseño Web y Móvil

### Patrones en el Backend Web (Django + REST Framework)

| Patrón | Ubicación en el Código | Función y Beneficio |
| :--- | :--- | :--- |
| **Front Controller** | `backend/config/urls.py`, `backend/lavanderia/urls.py` y `@api_view` en `views.py`. | Centraliza el enrutamiento HTTP, validación de métodos, negociación JSON y políticas CORS desde un punto único de entrada. |
| **Repository** | `CatalogoRepository` y `OrdenLoteRepository` en `backend/lavanderia/repositories.py`. | Encapsula las consultas al ORM de Django y la generación secuencial de folios, desacoplando la persistencia de los controladores REST. |
| **Strategy** | `EstrategiaReglaLavado` (`ReglaSanitariaHospitalaria`, `ReglaProteccionLinoFino`) en `reglas_lavado.py`. | Permite definir cada regla de negocio como una estrategia intercambiable y extensible sin modificar el núcleo de predicción del modelo ML. |
| **Service Layer** | `RecomendadorLavadoService` en `backend/lavanderia/services/reglas_lavado.py`. | Coordina la normalización de entradas, la ejecución de `predict_proba`, el ordenamiento del ranking, la aplicación de estrategias y el cálculo de costos. |

### Patrones en la Aplicación Móvil / Cliente (Flutter)

| Patrón | Ubicación en el Código | Función y Beneficio |
| :--- | :--- | :--- |
| **Feature-First Modular Architecture** | `frontend_flutter/lib/features/` (`catalogo`, `recomendador`, `seguimiento`, `configuracion`). | Organiza pantallas y estado por dominio funcional, manteniendo alta cohesión y facilitando el mantenimiento de cada módulo. |
| **Gateway / Centralized API Client** | `ApiClient` en `frontend_flutter/lib/core/api/api_client.dart`. | Centraliza las peticiones `GET` y `POST`, el manejo uniforme de errores de red y la configuración dinámica de la URL base del servidor. |
| **Reactive State Management** | `StatefulWidget` con gestión explícita de estados asíncronos (`Future`, cargas y actualizaciones locales). | Mantiene la interfaz sincronizada con las respuestas en tiempo real del backend sin bloquear el hilo principal. |