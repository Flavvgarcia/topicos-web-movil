from .repositories import OrdenRepository
from .corpus_normativo import recuperar_normativa

class AsistenteContextAdapter:
    AVISO_ROL = "Para calcular el ciclo optimo usa la pantalla de recomendar; este asistente no inventa el medio."
    @staticmethod
    def buscar_pedido(folio: str): return OrdenRepository.buscar_por_folio(folio)
    @staticmethod
    def sacar_folio(obj): return getattr(obj, "folio", "N/A") if obj else "N/A"
    @classmethod
    def adaptar_respuesta(cls, intencion: str, confianza: float, respuesta: str, folio: str = None) -> dict:
        doc = recuperar_normativa(respuesta)[0]["id"]
        return {"intencion": intencion, "confianza": confianza, "respuesta": respuesta, "folio": folio, "normativa": doc}
