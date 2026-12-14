# Tópicos Selectos de Tecnologías Web y Móvil

Repositorio de entregas, análisis de arquitectura y proyecto integrador de la materia **Tópicos Selectos de Tecnologías Web y Móvil** (Instituto Tecnológico de Morelia).

## Estructura del Repositorio

- **`lavanderia-industrial/` — HydroClean OS (Proyecto Integrador P1 + P2 + P3):**
  Sistema full-stack de gestión para lavandería industrial construido con **Django REST Framework + PostgreSQL** (Docker) y cliente multiplataforma **Flutter** (Windows, Web y Android).
  - **Parte 1 (Recomendador Híbrido):** Clasificador `Random Forest` (`.joblib`) + motor de reglas sanitarias (`Strategy` en `backend/lavanderia/reglas.py`).
  - **Parte 2 (Asistente NLP Contextual):** Pipeline `TF-IDF + Logistic Regression` (`modelo_asistente.joblib`) + adaptador (`Adapter` en `backend/lavanderia/adapters.py`) conectado a folios y corpus normativo.
  - **Integración y Auditoría IA:** Separación de módulos (`pedidos/` y `recomendar/`), `Repository`, `Facade`, `Gateway` (`nginx.conf`) y detección de anomalías con `IsolationForest`.
  - Documentación detallada y guía de arranque en [`lavanderia-industrial/README.md`](lavanderia-industrial/README.md) y [`lavanderia-industrial/docs/ANALISIS_PATRONES_DISENO.md`](lavanderia-industrial/docs/ANALISIS_PATRONES_DISENO.md).
- **`actividades/`:** Prácticas de implementación, análisis de patrones de diseño, exámenes diagnósticos y entregables parciales del curso.
