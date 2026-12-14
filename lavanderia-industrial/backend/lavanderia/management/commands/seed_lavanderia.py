from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from lavanderia.models import OrdenLote, PerfilUsuario, ProgramaLavado

User = get_user_model()


class Command(BaseCommand):
    help = "Puebla PostgreSQL/SQLite con catalogo, ordenes y cuentas de demostracion por rol"

    def _crear_usuario_demo(self, email, password, nombre, rol, empresa="", sector="hoteleria"):
        user, creado = User.objects.get_or_create(
            email=email,
            defaults={
                "username": email,
                "first_name": nombre,
                "is_staff": rol == "admin",
                "is_superuser": rol == "admin",
            },
        )
        if creado:
            user.set_password(password)
            user.save()
        PerfilUsuario.objects.get_or_create(
            usuario=user,
            defaults={
                "rol": rol,
                "empresa_nombre": empresa,
                "sector_default": sector,
            },
        )
        return user

    def handle(self, *args, **kwargs):
        admin_user = self._crear_usuario_demo(
            "admin@lavanderia.mx", "Admin1234!", "Administrador General", "admin", "Planta Central"
        )
        self._crear_usuario_demo(
            "operador@lavanderia.mx", "Operador1234!", "Supervisor de Planta", "operador", "Nave Lavado 1"
        )
        cliente_user = self._crear_usuario_demo(
            "cliente@lavanderia.mx", "Cliente1234!", "Clinica Santa Fe", "cliente", "Clinica Santa Fe", "hospitalario"
        )

        programas = [
            {
                "codigo_clase": "Ciclo_Estandar_Tibio",
                "nombre": "Ciclo Estandar Tibio (45 C)",
                "descripcion": "Lavado balanceado para blancos de hoteleria con suciedad leve o media.",
                "temperatura_c": 45,
                "duracion_min": 50,
                "tarifa_por_kg": 22.00,
                "quimicos_base": "Detergente neutro + Suavizante textil",
            },
            {
                "codigo_clase": "Desinfeccion_Termica_75C",
                "nombre": "Desinfeccion Termica Hospitalaria (75 C)",
                "descripcion": "Protocolo sanitario de alta temperatura para blancos clinicos o contaminacion biologica.",
                "temperatura_c": 75,
                "duracion_min": 75,
                "tarifa_por_kg": 34.00,
                "quimicos_base": "Detergente alcalino + Peroxido desinfectante + Neutralizador",
            },
            {
                "codigo_clase": "Desengrasante_Alcalino_Intenso",
                "nombre": "Desengrasante Alcalino Intenso (65 C)",
                "descripcion": "Remocion profunda de grasas y manchas pesadas en manteleria y uniformes industriales.",
                "temperatura_c": 65,
                "duracion_min": 65,
                "tarifa_por_kg": 29.50,
                "quimicos_base": "Detergente alcalino alto poder + Emulsionante de grasas",
            },
            {
                "codigo_clase": "Ciclo_Delicado_Baja_Temp",
                "nombre": "Ciclo Delicado Baja Temperatura (30 C)",
                "descripcion": "Accion mecanica suave para lino fino y fibras sinteticas sensibles.",
                "temperatura_c": 30,
                "duracion_min": 40,
                "tarifa_por_kg": 26.00,
                "quimicos_base": "Detergente enzimatico suave + Acondicionador de fibras",
            },
        ]

        for p in programas:
            ProgramaLavado.objects.update_or_create(codigo_clase=p["codigo_clase"], defaults=p)

        OrdenLote.objects.get_or_create(
            folio="LAV-2026-0001",
            defaults={
                "cliente_usuario": admin_user,
                "cliente_nombre": "Hotel Alameda Centro",
                "peso_kg": 45.0,
                "sector_cliente": "hoteleria",
                "tipo_textil": "algodon",
                "nivel_suciedad": "media",
                "servicio_express": False,
                "clase_predicha": "Ciclo_Estandar_Tibio",
                "clase_final": "Ciclo_Estandar_Tibio",
                "confianza": 0.96,
                "corregido_por_reglas": False,
                "motivo_correccion": "",
                "ranking_json": [
                    {"clase": "Ciclo_Estandar_Tibio", "probabilidad": 0.96},
                    {"clase": "Ciclo_Delicado_Baja_Temp", "probabilidad": 0.04},
                ],
                "total_cobrar": 990.00,
                "estado_proceso": "lavado",
                "notas_planta": "Carga en lavadora industrial #2.",
            },
        )

        OrdenLote.objects.get_or_create(
            folio="LAV-2026-0002",
            defaults={
                "cliente_usuario": cliente_user,
                "cliente_nombre": "Clinica Santa Fe",
                "peso_kg": 18.0,
                "sector_cliente": "hospitalario",
                "tipo_textil": "algodon",
                "nivel_suciedad": "ligera",
                "servicio_express": True,
                "clase_predicha": "Ciclo_Estandar_Tibio",
                "clase_final": "Desinfeccion_Termica_75C",
                "confianza": 0.91,
                "corregido_por_reglas": True,
                "motivo_correccion": "Normativa sanitaria: todo lote del sector hospitalario requiere desinfeccion termica a 75 C.",
                "ranking_json": [
                    {"clase": "Ciclo_Estandar_Tibio", "probabilidad": 0.91},
                    {"clase": "Desinfeccion_Termica_75C", "probabilidad": 0.09},
                ],
                "total_cobrar": 734.40,
                "estado_proceso": "listo_entrega",
                "notas_planta": "Empaquetado esteril completado.",
            },
        )

        self.stdout.write(self.style.SUCCESS("Base de datos poblada correctamente (catalogo, ordenes y usuarios demo)."))