# HydroClean OS

## Arranque
- Backend: `docker compose up -d --build` y `python backend/manage.py migrate`
- Flutter: `cd frontend_flutter && flutter pub get && flutter run -d windows --dart-define=API_BASE=http://localhost:8000`
