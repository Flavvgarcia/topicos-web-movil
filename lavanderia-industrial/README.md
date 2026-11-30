# Sistema Inteligente de Lavanderia Industrial (Django REST + Flutter + ML)

Plataforma integral para la gestion operativa de lavanderia industrial que combina un motor hibrido de recomendacion de ciclos de lavado (**Random Forest + Reglas de Negocio**) con un asistente conversacional acotado al dominio (**NLP TF-IDF + Logistic Regression + Patron Adapter**).

## Indice de Entregables

* **Proyecto 1 - Recomendador Hibrido y Gestion de Folios (v1.0-proyecto1):**
  * Documentacion completa: [docs/ENTREGA_PROYECTO_1.md](docs/ENTREGA_PROYECTO_1.md)
  * Artefacto ML: backend/ml_models/recomendador_lavado.joblib (regenerable con ml_training/train_model.py)
* **Proyecto 2 - Asistente Inteligente Integrado (v2.0-proyecto2):**
  * Documentacion completa: [docs/ENTREGA_PROYECTO_2.md](docs/ENTREGA_PROYECTO_2.md)
  * Artefacto NLP y Dataset: backend/ml_models/modelo_asistente.joblib, ml_training/dataset_asistente.csv y ml_training/corpus_lavanderia.json (regenerable con ml_training/train_asistente.py)
* **Evidencias Graficas (Proyectos 1 y 2):**
  * Carpeta de capturas: [docs/capturas/](docs/capturas/)

## Ejecucion Rapida

1. **Backend (Django):** Activar .venv, entrar a backend/ y ejecutar: python manage.py runserver 0.0.0.0:8000
2. **Frontend (Flutter):** Entrar a frontend_flutter/ y ejecutar: flutter run -d windows
