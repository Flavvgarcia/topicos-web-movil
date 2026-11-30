from lavanderia.models import ProgramaLavado, OrdenLote


class CatalogoRepository:
    @staticmethod
    def listar_todos():
        return ProgramaLavado.objects.all().order_by("id")

    @staticmethod
    def obtener_por_id(programa_id: int):
        return ProgramaLavado.objects.filter(id=programa_id).first()

    @staticmethod
    def obtener_por_codigo(codigo_clase: str):
        return ProgramaLavado.objects.filter(codigo_clase=codigo_clase).first()


class OrdenLoteRepository:
    @staticmethod
    def crear_orden(datos: dict) -> OrdenLote:
        ultimo = OrdenLote.objects.order_by("-id").first()
        siguiente_num = (ultimo.id + 1) if ultimo else 1
        folio = f"LAV-2026-{siguiente_num:04d}"
        return OrdenLote.objects.create(folio=folio, **datos)

    @staticmethod
    def obtener_por_folio(folio: str):
        return OrdenLote.objects.filter(folio__iexact=folio.strip()).first()

    @staticmethod
    def listar_recientes(limite: int = 20):
        return OrdenLote.objects.all().order_by("-fecha_creacion")[:limite]
