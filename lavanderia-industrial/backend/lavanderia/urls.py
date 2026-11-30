from django.urls import path
from lavanderia import views

urlpatterns = [
    path("catalogo/", views.listar_catalogo, name="catalogo-lista"),
    path("catalogo/<int:pk>/", views.detalle_catalogo, name="catalogo-detalle"),
    path("recomendar/", views.recomendar_programa, name="recomendar-programa"),
    path("ordenes/", views.gestionar_ordenes, name="ordenes-lista-crear"),
    path("ordenes/<str:folio>/", views.buscar_orden_folio, name="ordenes-por-folio"),
    path("asistente/", views.consultar_asistente, name="asistente-chat"),
]
