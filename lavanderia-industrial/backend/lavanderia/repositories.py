from django.apps import apps

class OrdenRepository:
    @staticmethod
    def buscar_por_folio(folio: str):
        for m in apps.get_models():
            if "orden" in m.__name__.lower():
                return m.objects.filter(folio__iexact=folio).first()
        return None
