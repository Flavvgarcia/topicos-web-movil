#!/bin/sh
set -e

echo "Aplicando migraciones de base de datos..."
python manage.py makemigrations lavanderia --noinput
python manage.py migrate --noinput

echo "Cargando catalogo inicial, ordenes de prueba y usuarios por rol..."
python manage.py seed_lavanderia

echo "Recolectando archivos estaticos..."
python manage.py collectstatic --noinput

echo "Iniciando servidor Django en puerto 8000..."
exec gunicorn config.wsgi:application --bind 0.0.0.0:8000 --workers 2 --timeout 120