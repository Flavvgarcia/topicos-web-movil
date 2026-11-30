from rest_framework import status
from rest_framework.decorators import api_view
from rest_framework.response import Response
from lavanderia.repositories import CatalogoRepository, OrdenLoteRepository
from lavanderia.services.reglas_lavado import RecomendadorLavadoService


def _serializar_programa(p):
    return {
        "id": p.id,
        "codigo_clase": p.codigo_clase,
        "nombre": p.nombre,
        "descripcion": p.descripcion,
        "temperatura_c": p.temperatura_c,
        "duracion_min": p.duracion_min,
        "tarifa_por_kg": float(p.tarifa_por_kg),
        "quimicos_base": p.quimicos_base,
    }


def _serializar_orden(o):
    return {
        "id": o.id,
        "folio": o.folio,
        "cliente_nombre": o.cliente_nombre,
        "peso_kg": o.peso_kg,
        "sector_cliente": o.sector_cliente,
        "tipo_textil": o.tipo_textil,
        "nivel_suciedad": o.nivel_suciedad,
        "servicio_express": o.servicio_express,
        "clase_predicha": o.clase_predicha,
        "clase_final": o.clase_final,
        "confianza": o.confianza,
        "corregido_por_reglas": o.corregido_por_reglas,
        "motivo_correccion": o.motivo_correccion,
        "ranking_alternativas": o.ranking_json,
        "total_cobrar": float(o.total_cobrar),
        "estado_proceso": o.estado_proceso,
        "fecha_creacion": o.fecha_creacion.isoformat(),
    }


@api_view(["GET"])
def listar_catalogo(request):
    programas = CatalogoRepository.listar_todos()
    return Response([_serializar_programa(p) for p in programas])


@api_view(["GET"])
def detalle_catalogo(request, pk: int):
    programa = CatalogoRepository.obtener_por_id(pk)
    if not programa:
        return Response({"error": "Programa no encontrado"}, status=status.HTTP_404_NOT_FOUND)
    return Response(_serializar_programa(programa))


@api_view(["POST"])
def recomendar_programa(request):
    try:
        resultado = RecomendadorLavadoService.evaluar(request.data)
        return Response(resultado)
    except (KeyError, ValueError) as exc:
        return Response({"error": f"Datos inválidos: {exc}"}, status=status.HTTP_400_BAD_REQUEST)


@api_view(["GET", "POST"])
def gestionar_ordenes(request):
    if request.method == "GET":
        ordenes = OrdenLoteRepository.listar_recientes()
        return Response([_serializar_orden(o) for o in ordenes])

    try:
        evaluacion = RecomendadorLavadoService.evaluar(request.data)
        orden = OrdenLoteRepository.crear_orden({
            "cliente_nombre": request.data.get("cliente_nombre", "Cliente Mostrador"),
            "peso_kg": float(request.data["peso_kg"]),
            "sector_cliente": request.data["sector_cliente"],
            "tipo_textil": request.data["tipo_textil"],
            "nivel_suciedad": request.data["nivel_suciedad"],
            "servicio_express": bool(request.data.get("servicio_express", False)),
            "clase_predicha": evaluacion["clase_predicha"],
            "clase_final": evaluacion["clase_final"],
            "confianza": evaluacion["confianza"],
            "corregido_por_reglas": evaluacion["corregido_por_reglas"],
            "motivo_correccion": evaluacion["motivo_correccion"],
            "ranking_json": evaluacion["ranking_alternativas"],
            "total_cobrar": evaluacion["costo_estimado"],
        })
        return Response(_serializar_orden(orden), status=status.HTTP_201_CREATED)
    except (KeyError, ValueError) as exc:
        return Response({"error": f"No se pudo crear la orden: {exc}"}, status=status.HTTP_400_BAD_REQUEST)


@api_view(["GET"])
def buscar_orden_folio(request, folio: str):
    orden = OrdenLoteRepository.obtener_por_folio(folio)
    if not orden:
        return Response({"error": f"No existe ninguna orden con folio {folio}"}, status=status.HTTP_404_NOT_FOUND)
    return Response(_serializar_orden(orden))

from lavanderia.services.asistente_adapter import AsistenteResponseAdapter


@api_view(["POST"])
def consultar_asistente(request):
    mensaje = str(request.data.get("mensaje", ""))
    respuesta_adaptada = AsistenteResponseAdapter.procesar_mensaje(mensaje)
    return Response(respuesta_adaptada)
