from django.contrib import admin
from lavanderia.models import BitacoraAuditoria, OrdenLote, PerfilUsuario, ProgramaLavado

admin.site.register(PerfilUsuario)
admin.site.register(ProgramaLavado)
admin.site.register(OrdenLote)
admin.site.register(BitacoraAuditoria)