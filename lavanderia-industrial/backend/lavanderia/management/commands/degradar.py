from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand, CommandError
from lavanderia.models import PerfilUsuario
from lavanderia.repositories import AuditoriaRepository

User = get_user_model()


class Command(BaseCommand):
    help = "Degrada un usuario a cliente u operador"

    def add_arguments(self, parser):
        parser.add_argument("correo", type=str, help="Correo del usuario registrado")
        parser.add_argument("rol", nargs="?", default="cliente", type=str, help="Rol destino (cliente u operador)")

    def handle(self, *args, **options):
        correo = options["correo"].strip().lower()
        rol = options["rol"].strip().lower()
        if rol not in ("cliente", "operador"):
            raise CommandError("El rol destino debe ser 'cliente' u 'operador'.")

        usuario = User.objects.filter(email__iexact=correo).first()
        if not usuario:
            raise CommandError(f"No existe ningun usuario con el correo '{correo}'.")

        perfil, _ = PerfilUsuario.objects.get_or_create(usuario=usuario)
        perfil.rol = rol
        perfil.save()

        usuario.is_staff = False
        usuario.is_superuser = False
        usuario.save(update_fields=["is_staff", "is_superuser"])

        AuditoriaRepository.registrar("CLI_DOCKER", "DEGRADAR_USUARIO", f"{correo} cambiado a {rol}")
        self.stdout.write(self.style.SUCCESS(f"Usuario {correo} actualizado al rol '{rol}'."))