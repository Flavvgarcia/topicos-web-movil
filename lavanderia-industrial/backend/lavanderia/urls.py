from django.urls import path
from lavanderia import views

urlpatterns = [
    path("auth/registro/", views.registrar_usuario, name="auth-registro"),
    path("auth/login/", views.iniciar_sesion, name="auth-login"),
    path("auth/me/", views.perfil_actual, name="auth-me"),
    path("catalogo/", views.listar_catalogo, name="catalogo-lista"),
    path("catalogo/<int:pk>/", views.detalle_catalogo, name="catalogo-detalle"),
    path("recomendar/", views.recomendar_programa, name="recomendar-programa"),
    path("asistente/", views.consultar_asistente, name="asistente-chat"),
    path("ordenes/", views.gestionar_ordenes, name="ordenes-lista-crear"),
    path("ordenes/<str:folio>/", views.buscar_orden_folio, name="ordenes-por-folio"),
    path("ordenes/<str:folio>/estado/", views.actualizar_estado_orden, name="ordenes-actualizar-estado"),
    path("admin/dashboard/", views.admin_dashboard, name="admin-dashboard"),
    path("admin/catalogo/", views.admin_crear_programa, name="admin-catalogo-crear"),
    path("admin/catalogo/<int:pk>/", views.admin_editar_programa, name="admin-catalogo-editar"),
    path("admin/usuarios/", views.admin_listar_usuarios, name="admin-usuarios"),
    path("admin/usuarios/<int:pk>/rol/", views.admin_cambiar_rol_usuario, name="admin-usuarios-rol"),
    path("admin/auditoria/", views.admin_auditoria, name="admin-auditoria"),
    path('admin/auditoria/ia/', views.admin_auditoria_ia, name='admin_auditoria_ia'),
]