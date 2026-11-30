from django.db import models


class ProgramaLavado(models.Model):
    codigo_clase = models.CharField(max_length=60, unique=True)
    nombre = models.CharField(max_length=100)
    descripcion = models.TextField()
    temperatura_c = models.IntegerField()
    duracion_min = models.IntegerField()
    tarifa_por_kg = models.DecimalField(max_digits=8, decimal_places=2)
    quimicos_base = models.CharField(max_length=200)

    def __str__(self):
        return f"{self.nombre} (${self.tarifa_por_kg}/kg)"


class OrdenLote(models.Model):
    ESTADOS = [
        ("recepcion", "Recepción y Pesaje"),
        ("lavado", "En Lavado"),
        ("secado", "Secado y Planchado"),
        ("listo_entrega", "Listo para Entrega"),
    ]

    folio = models.CharField(max_length=25, unique=True)
    cliente_nombre = models.CharField(max_length=120)
    peso_kg = models.FloatField()
    sector_cliente = models.CharField(max_length=40)
    tipo_textil = models.CharField(max_length=40)
    nivel_suciedad = models.CharField(max_length=40)
    servicio_express = models.BooleanField(default=False)

    clase_predicha = models.CharField(max_length=60)
    clase_final = models.CharField(max_length=60)
    confianza = models.FloatField()
    corregido_por_reglas = models.BooleanField(default=False)
    motivo_correccion = models.TextField(blank=True, default="")
    ranking_json = models.JSONField(default=list)

    total_cobrar = models.DecimalField(max_digits=10, decimal_places=2)
    estado_proceso = models.CharField(max_length=30, choices=ESTADOS, default="recepcion")
    fecha_creacion = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.folio} - {self.cliente_nombre}"
