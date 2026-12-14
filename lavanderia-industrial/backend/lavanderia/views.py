from django.contrib.auth import authenticate, get_user_model
from django.db.models import Count, Sum
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken

from lavanderia.models import BitacoraAuditoria, OrdenLote, PerfilUsuario, ProgramaLavado
from lavanderia.repositories import AuditoriaRepository, CatalogoRepository, OrdenLoteRepository
from lavanderia.services.asistente_adapter import AsistenteResponseAdapter
from lavanderia.services.reglas_lavado import RecomendadorLavadoService

User = get_user_model()


def _obtener_rol(user) -> str:
    if not user or not user.is_authenticated:
        return "anonimo"
    perfil, _ = PerfilUsuario.objects.get_or_create(
        usuario=user,
        defaults={"rol": "admin" if user.is_superuser else "cliente"},
    )
    return perfil.rol


def _serializar_usuario(user) -> dict:
    perfil, _ = PerfilUsuario.objects.get_or_create(
        usuario=user,
        defaults={"rol": "admin" if user.is_superuser else "cliente"},
    )
    return {
        "id": user.id,
        "email": user.email,
        "nombre": user.get_full_name() or user.username,
        "rol": perfil.rol,
        "empresa_nombre": perfil.empresa_nombre,
        "sector_default": perfil.sector_default,
        "telefono": perfil.telefono,
        "is_active": user.is_active,
    }


def _serializar_programa(p: ProgramaLavado) -> dict:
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


def _serializar_orden(o: OrdenLote) -> dict:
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
        "notas_planta": o.notas_planta,
        "fecha_creacion": o.fecha_creacion.isoformat(),
    }


@api_view(["POST"])
def registrar_usuario(request):
    email = str(request.data.get("email", "")).strip().lower()
    password = str(request.data.get("password", ""))
    nombre = str(request.data.get("nombre", "")).strip()
    empresa = str(request.data.get("empresa_nombre", "")).strip()
    sector = str(request.data.get("sector_default", "hoteleria")).strip().lower()

    if not email or not password:
        return Response({"error": "El correo y la contrasena son obligatorios."}, status=400)
    if User.objects.filter(email__iexact=email).exists():
        return Response({"error": "Ya existe una cuenta registrada con ese correo."}, status=400)

    user = User.objects.create_user(
        username=email,
        email=email,
        password=password,
        first_name=nombre or email.split("@")[0],
    )
    PerfilUsuario.objects.create(
        usuario=user,
        rol="cliente",
        empresa_nombre=empresa or nombre or "Cliente B2B",
        sector_default=sector,
    )
    AuditoriaRepository.registrar(email, "REGISTRO_USUARIO", f"Nuevo cliente registrado: {empresa or email}")

    refresh = RefreshToken.for_user(user)
    return Response(
        {
            "access": str(refresh.access_token),
            "refresh": str(refresh),
            "usuario": _serializar_usuario(user),
        },
        status=status.HTTP_201_CREATED,
    )


@api_view(["POST"])
def iniciar_sesion(request):
    email = str(request.data.get("email", "")).strip().lower()
    password = str(request.data.get("password", ""))

    user_obj = User.objects.filter(email__iexact=email).first()
    username = user_obj.username if user_obj else email
    user = authenticate(username=username, password=password)

    if not user:
        return Response({"error": "Credenciales incorrectas."}, status=status.HTTP_401_UNAUTHORIZED)

    refresh = RefreshToken.for_user(user)
    return Response(
        {
            "access": str(refresh.access_token),
            "refresh": str(refresh),
            "usuario": _serializar_usuario(user),
        }
    )


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def perfil_actual(request):
    return Response(_serializar_usuario(request.user))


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
        return Response({"error": f"Datos invalidos: {exc}"}, status=status.HTTP_400_BAD_REQUEST)


@api_view(["POST"])
def consultar_asistente(request):
    mensaje = str(request.data.get("mensaje", ""))
    respuesta_adaptada = AsistenteResponseAdapter.procesar_mensaje(mensaje)
    return Response(respuesta_adaptada)


@api_view(["GET", "POST"])
def gestionar_ordenes(request):
    rol = _obtener_rol(request.user)

    if request.method == "GET":
        if rol == "cliente":
            ordenes = OrdenLoteRepository.listar_recientes(usuario=request.user)
        else:
            ordenes = OrdenLoteRepository.listar_recientes(limite=100)
        return Response([_serializar_orden(o) for o in ordenes])

    try:
        evaluacion = RecomendadorLavadoService.evaluar(request.data)
        usuario_asignado = request.user if request.user.is_authenticated else None
        nombre_cliente = request.data.get("cliente_nombre")
        if not nombre_cliente and usuario_asignado:
            perfil = getattr(usuario_asignado, "perfil", None)
            nombre_cliente = (perfil.empresa_nombre if perfil else "") or usuario_asignado.get_full_name()

        orden = OrdenLoteRepository.crear_orden({
            "cliente_usuario": usuario_asignado,
            "cliente_nombre": nombre_cliente or "Cliente Mostrador",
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
        actor = request.user.email if request.user.is_authenticated else orden.cliente_nombre
        AuditoriaRepository.registrar(
            actor,
            "CREAR_ORDEN",
            f"Folio {orden.folio} ({orden.peso_kg} kg) -> {orden.clase_final} (${orden.total_cobrar})",
        )
        return Response(_serializar_orden(orden), status=status.HTTP_201_CREATED)
    except (KeyError, ValueError) as exc:
        return Response({"error": f"No se pudo crear la orden: {exc}"}, status=status.HTTP_400_BAD_REQUEST)


@api_view(["GET"])
def buscar_orden_folio(request, folio: str):
    orden = OrdenLoteRepository.obtener_por_folio(folio)
    if not orden:
        return Response({"error": f"No existe ninguna orden con folio {folio}"}, status=status.HTTP_404_NOT_FOUND)
    return Response(_serializar_orden(orden))


@api_view(["PATCH"])
@permission_classes([IsAuthenticated])
def actualizar_estado_orden(request, folio: str):
    rol = _obtener_rol(request.user)
    if rol not in ("operador", "admin"):
        return Response({"error": "Solo operadores o administradores pueden mover lotes."}, status=403)

    orden = OrdenLoteRepository.obtener_por_folio(folio)
    if not orden:
        return Response({"error": f"No existe el folio {folio}"}, status=404)

    estados_validos = {clave for clave, _ in OrdenLote.ESTADOS}
    nuevo_estado = request.data.get("estado_proceso")
    if nuevo_estado:
        if nuevo_estado not in estados_validos:
            return Response({"error": f"Estado invalido: {nuevo_estado}"}, status=400)
        estado_anterior = orden.estado_proceso
        orden.estado_proceso = nuevo_estado
    else:
        estado_anterior = orden.estado_proceso

    if "notas_planta" in request.data:
        orden.notas_planta = str(request.data["notas_planta"])

    orden.save()
    AuditoriaRepository.registrar(
        request.user.email,
        "ACTUALIZAR_LOTE",
        f"{orden.folio}: {estado_anterior} -> {orden.estado_proceso}",
    )
    return Response(_serializar_orden(orden))


def _requiere_admin(request):
    if _obtener_rol(request.user) != "admin":
        return Response({"error": "Acceso exclusivo para administradores."}, status=403)
    return None


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def admin_dashboard(request):
    denegado = _requiere_admin(request)
    if denegado:
        return denegado

    total_ordenes = OrdenLote.objects.count()
    agregados = OrdenLote.objects.aggregate(
        ingresos_totales=Sum("total_cobrar"),
        kg_totales=Sum("peso_kg"),
    )
    corregidas = OrdenLote.objects.filter(corregido_por_reglas=True).count()
    por_estado = list(
        OrdenLote.objects.values("estado_proceso").annotate(total=Count("id")).order_by("estado_proceso")
    )
    por_programa = list(
        OrdenLote.objects.values("clase_final").annotate(total=Count("id"), kg=Sum("peso_kg")).order_by("-total")
    )

    return Response({
        "resumen": {
            "total_ordenes": total_ordenes,
            "ingresos_totales": float(agregados["ingresos_totales"] or 0),
            "kg_totales": round(float(agregados["kg_totales"] or 0), 2),
            "corregidas_por_reglas": corregidas,
            "usuarios_activos": User.objects.filter(is_active=True).count(),
            "programas_catalogo": ProgramaLavado.objects.count(),
        },
        "por_estado": por_estado,
        "por_programa": por_programa,
    })


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def admin_crear_programa(request):
    denegado = _requiere_admin(request)
    if denegado:
        return denegado

    try:
        programa = ProgramaLavado.objects.create(
            codigo_clase=str(request.data["codigo_clase"]).strip(),
            nombre=str(request.data["nombre"]).strip(),
            descripcion=str(request.data.get("descripcion", "")).strip(),
            temperatura_c=int(request.data["temperatura_c"]),
            duracion_min=int(request.data["duracion_min"]),
            tarifa_por_kg=float(request.data["tarifa_por_kg"]),
            quimicos_base=str(request.data["quimicos_base"]).strip(),
        )
        AuditoriaRepository.registrar(request.user.email, "CREAR_PROGRAMA", programa.nombre)
        return Response(_serializar_programa(programa), status=201)
    except Exception as exc:
        return Response({"error": f"No se pudo crear el programa: {exc}"}, status=400)


@api_view(["PUT", "DELETE"])
@permission_classes([IsAuthenticated])
def admin_editar_programa(request, pk: int):
    denegado = _requiere_admin(request)
    if denegado:
        return denegado

    programa = CatalogoRepository.obtener_por_id(pk)
    if not programa:
        return Response({"error": "Programa no encontrado"}, status=404)

    if request.method == "DELETE":
        nombre = programa.nombre
        programa.delete()
        AuditoriaRepository.registrar(request.user.email, "ELIMINAR_PROGRAMA", nombre)
        return Response(status=204)

    for campo in ("codigo_clase", "nombre", "descripcion", "quimicos_base"):
        if campo in request.data:
            setattr(programa, campo, str(request.data[campo]).strip())
    if "temperatura_c" in request.data:
        programa.temperatura_c = int(request.data["temperatura_c"])
    if "duracion_min" in request.data:
        programa.duracion_min = int(request.data["duracion_min"])
    if "tarifa_por_kg" in request.data:
        programa.tarifa_por_kg = float(request.data["tarifa_por_kg"])
    programa.save()

    AuditoriaRepository.registrar(request.user.email, "EDITAR_PROGRAMA", f"{programa.nombre} (${programa.tarifa_por_kg}/kg)")
    return Response(_serializar_programa(programa))


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def admin_listar_usuarios(request):
    denegado = _requiere_admin(request)
    if denegado:
        return denegado

    usuarios = User.objects.all().order_by("id")
    return Response([_serializar_usuario(u) for u in usuarios])


@api_view(["PATCH"])
@permission_classes([IsAuthenticated])
def admin_cambiar_rol_usuario(request, pk: int):
    denegado = _requiere_admin(request)
    if denegado:
        return denegado

    usuario = User.objects.filter(id=pk).first()
    if not usuario:
        return Response({"error": "Usuario no encontrado"}, status=404)

    nuevo_rol = str(request.data.get("rol", "")).strip().lower()
    if nuevo_rol not in ("cliente", "operador", "admin"):
        return Response({"error": "Rol invalido. Usa: cliente, operador o admin."}, status=400)

    perfil, _ = PerfilUsuario.objects.get_or_create(usuario=usuario)
    rol_anterior = perfil.rol
    perfil.rol = nuevo_rol
    perfil.save()

    usuario.is_staff = nuevo_rol == "admin"
    usuario.is_superuser = nuevo_rol == "admin"
    usuario.save(update_fields=["is_staff", "is_superuser"])

    AuditoriaRepository.registrar(
        request.user.email,
        "CAMBIO_ROL",
        f"{usuario.email}: {rol_anterior} -> {nuevo_rol}",
    )
    return Response(_serializar_usuario(usuario))


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def admin_auditoria(request):
    denegado = _requiere_admin(request)
    if denegado:
        return denegado

    registros = BitacoraAuditoria.objects.all()[:60]
    return Response([
        {
            "id": r.id,
            "actor": r.actor,
            "accion": r.accion,
            "detalle": r.detalle,
            "fecha": r.fecha.isoformat(),
        }
        for r in registros
    ])

# === HYDROCLEAN_AI_AUDIT_AND_CONTEXT_PATCH ===
import re as _re
import unicodedata as _ud
import numpy as _np
from django.apps import apps as _django_apps
from django.utils import timezone as _tz
from rest_framework.decorators import api_view as _api_view, permission_classes as _permission_classes
from rest_framework.permissions import IsAuthenticated as _IsAuthenticated
from rest_framework.response import Response as _Response

def _norm_txt(s):
    s = (s or "").lower().strip()
    return "".join(c for c in _ud.normalize("NFD", s) if _ud.category(c) != "Mn")

def _get_model_by_hint(hints):
    for m in _django_apps.get_models():
        name = m.__name__.lower()
        if any(h in name for h in hints):
            return m
    return None

def _explicar_orden_o_ciclo(texto_norm, orden_obj, ProgramModel):
    if orden_obj is not None:
        folio = getattr(orden_obj, "folio", "N/A")
        sector = getattr(orden_obj, "sector_cliente", "general")
        textil = getattr(orden_obj, "tipo_textil", "textil")
        suciedad = getattr(orden_obj, "nivel_suciedad", "media")
        peso = getattr(orden_obj, "peso_kg", 0)
        c_pred = getattr(orden_obj, "clase_predicha", "")
        c_final = getattr(orden_obj, "clase_final", "")
        corregido = bool(getattr(orden_obj, "corregido_por_reglas", False))
        motivo = getattr(orden_obj, "motivo_correccion", "") or ""
        total = getattr(orden_obj, "total_cobrar", 0)

        base = (
            f"📋 Análisis técnico del folio {folio} ({peso} kg • sector {sector}, "
            f"fibra {textil}, suciedad {suciedad}):\n"
            f"• Programa asignado: {c_final} (Total: ${total} MXN).\n"
        )
        if corregido and motivo:
            return (
                base
                + f"• Intervención de regla sanitaria: El modelo ML sugirió originalmente '{c_pred}', "
                + f"pero el motor de gobernanza aplicó '{c_final}' porque: {motivo}"
            )
        if "desengrasante" in _norm_txt(c_final):
            return (
                base
                + "• Criterio aplicado: Para lotes con carga de grasa/aceite o procedentes de sector "
                + "restaurante/industrial sobre fibras resistentes (no lino fino), el modelo asigna "
                + "Desengrasante Alcalino Intenso (65 °C) para emulsificar lípidos sin dañar el tejido."
            )
        if "desinfeccion" in _norm_txt(c_final) or "termica" in _norm_txt(c_final):
            return (
                base
                + "• Criterio aplicado: Protocolo de Desinfección Térmica (75 °C) con peróxido/oxígeno activo "
                + "para garantizar eliminación microbiológica en textiles hospitalarios o contaminados."
            )
        if "delicado" in _norm_txt(c_final):
            return (
                base
                + "• Criterio aplicado: Ciclo Delicado (30 °C) con acción mecánica suave y pH neutro para "
                + "proteger fibras sensibles como lino fino contra encogimiento o desgaste."
            )
        return (
            base
            + "• Criterio aplicado: El clasificador ML determinó que este ciclo optimiza temperatura, "
            + "tiempo y dosificación química según el perfil de suciedad y fibra del lote."
        )

    if "desengrasante" in texto_norm:
        return (
            "El programa Desengrasante Alcalino Intenso (65 °C) se asigna cuando el lote presenta "
            "suciedad de grasa/aceite o proviene de restaurantes e industria sobre algodón o poliéster, "
            "permitiendo saponificar grasas pesadas (salvo en lino fino, que se protege con Ciclo Delicado)."
        )
    if "desinfeccion" in texto_norm or "termica" in texto_norm:
        return (
            "La Desinfección Térmica (75 °C) es obligatoria por normativa sanitaria cuando el sector es "
            "hospitalario, el textil es quirúrgico o existe contaminación biológica, asegurando sanitización total."
        )
    if "delicado" in texto_norm:
        return (
            "El Ciclo Delicado (30 °C) se aplica a fibras naturales sensibles como el lino fino o cargas "
            "con suciedad ligera sin riesgo biológico, evitando encogimiento térmico."
        )
    return (
        "Nuestro motor híbrido evalúa primero con Machine Learning (sector, fibra, peso y suciedad) y "
        "después valida reglas sanitarias y de protección textil antes de fijar el ciclo y la tarifa."
    )

@_api_view(["GET", "POST"])
@_permission_classes([_IsAuthenticated])
def admin_auditoria_ia(request):
    OrdenModel = _get_model_by_hint(["orden"])
    ProgramaModel = _get_model_by_hint(["programa"])
    AuditModel = _get_model_by_hint(["auditoria", "registro"])
    UserModel = _get_model_by_hint(["usuario", "user"])

    ordenes = list(OrdenModel.objects.all().order_by("-id")) if OrdenModel else []
    programas = list(ProgramaModel.objects.all()) if ProgramaModel else []
    audits = list(AuditModel.objects.all().order_by("-id")[:150]) if AuditModel else []

    total_ordenes = len(ordenes)
    corregidas = [o for o in ordenes if getattr(o, "corregido_por_reglas", False)]
    drift_rate = (len(corregidas) / total_ordenes) if total_ordenes > 0 else 0.0

    hallazgos = []
    penalizacion = 0

    # 1. Analisis de Model Drift (Desviacion entre ML y reglas sanitarias)
    patrones_drift = {}
    for o in corregidas:
        key = f"{getattr(o, 'sector_cliente', 'N/A')} + {getattr(o, 'tipo_textil', 'N/A')} ({getattr(o, 'nivel_suciedad', 'N/A')})"
        patrones_drift[key] = patrones_drift.get(key, 0) + 1

    if total_ordenes > 0 and drift_rate >= 0.35:
        penalizacion += 14
        top_patron = max(patrones_drift.items(), key=lambda x: x[1])[0] if patrones_drift else "hospitalario/biologica"
        hallazgos.append({
            "severidad": "ALTA",
            "categoria": "Model Drift (ML vs Reglas)",
            "titulo": f"Tasa elevada de intervención sanitaria ({drift_rate * 100:.1f}%)",
            "detalle": f"{len(corregidas)} de {total_ordenes} lotes requirieron corrección sobre la predicción base del modelo .joblib. Patrón frecuente: {top_patron}.",
            "recomendacion": "Incorporar estos casos corregidos al dataset de entrenamiento y reentrenar el clasificador.",
        })
    elif len(corregidas) > 0:
        penalizacion += 5
        hallazgos.append({
            "severidad": "BAJA",
            "categoria": "Gobernanza ML Activa",
            "titulo": f"Barrera sanitaria activa en {len(corregidas)} lote(s) ({drift_rate * 100:.1f}%)",
            "detalle": "Las reglas sanitarias interceptaron correctamente cargas críticas donde el modelo ML predijo un ciclo de menor temperatura.",
            "recomendacion": "Mantener activa la capa híbrida de validación sanitaria en producción.",
        })

    # 2. Deteccion de Anomalias Estadisticas con IsolationForest
    anomalias_if = []
    if total_ordenes >= 4:
        try:
            from sklearn.ensemble import IsolationForest
            X_num = []
            for o in ordenes:
                peso = float(getattr(o, "peso_kg", 0) or 0)
                total = float(getattr(o, "total_cobrar", 0) or 0)
                tarifa_ef = (total / peso) if peso > 0 else 0.0
                express = 1.0 if getattr(o, "servicio_express", False) else 0.0
                X_num.append([peso, total, tarifa_ef, express])
            arr = _np.array(X_num, dtype=float)
            iso = IsolationForest(contamination=0.15, random_state=42)
            preds = iso.fit_predict(arr)
            scores = iso.decision_function(arr)
            for idx, pred in enumerate(preds):
                if pred == -1:
                    o = ordenes[idx]
                    anomalias_if.append({
                        "folio": getattr(o, "folio", f"#{o.id}"),
                        "cliente": getattr(o, "cliente_nombre", "Cliente"),
                        "peso_kg": float(getattr(o, "peso_kg", 0) or 0),
                        "total": float(getattr(o, "total_cobrar", 0) or 0),
                        "score": round(float(scores[idx]), 3),
                    })
        except Exception:
            pass

    if anomalias_if:
        penalizacion += min(18, len(anomalias_if) * 6)
        folios_str = ", ".join(a["folio"] for a in anomalias_if[:4])
        hallazgos.append({
            "severidad": "MEDIA",
            "categoria": "Anomalía Estadística (IsolationForest)",
            "titulo": f"{len(anomalias_if)} lote(s) con métricas fuera de distribución normal",
            "detalle": f"Se detectaron combinaciones atípicas de tonelaje/tarifa efectiva en: {folios_str}.",
            "recomendacion": "Verificar pesaje en báscula de recepción y validar aplicación de recargo Express.",
        })

    # 3. Integridad de Catalogo y Tarifas
    for p in programas:
        tarifa = float(getattr(p, "tarifa_por_kg", 0) or 0)
        temp = int(getattr(p, "temperatura_c", 0) or 0)
        nombre_p = getattr(p, "nombre", "Programa")
        if tarifa <= 5 or tarifa > 150:
            penalizacion += 15
            hallazgos.append({
                "severidad": "ALTA",
                "categoria": "Integridad Tarifaria",
                "titulo": f"Tarifa atípica detectada en '{nombre_p}'",
                "detalle": f"El programa registra ${tarifa:.2f}/kg, fuera del rango operativo estándar ($10 - $120 MXN/kg).",
                "recomendacion": "Auditar el historial de cambios en Catálogo para descartar error de captura.",
            })
        if "desinfeccion" in _norm_txt(nombre_p) and temp < 70:
            penalizacion += 15
            hallazgos.append({
                "severidad": "ALTA",
                "categoria": "Cumplimiento Térmico",
                "titulo": f"Temperatura insuficiente en '{nombre_p}' ({temp} °C)",
                "detalle": "Los ciclos de desinfección térmica deben operar a >= 70 °C para sanitización efectiva.",
                "recomendacion": "Restaurar temperatura mínima a 75 °C en el catálogo de ciclos.",
            })

    # 4. Auditoria de Seguridad y Bitacora (Cambios de rol / eliminaciones)
    cambios_rol = [a for a in audits if "rol" in _norm_txt(getattr(a, "accion", ""))]
    if cambios_rol:
        hallazgos.append({
            "severidad": "BAJA",
            "categoria": "Seguridad RBAC",
            "titulo": f"{len(cambios_rol)} modificación(es) de privilegios registrada(s)",
            "detalle": getattr(cambios_rol[0], "detalle", "Cambio de rol en usuarios."),
            "recomendacion": "Confirmar que los accesos con rol ADMIN correspondan únicamente a supervisores autorizados.",
        })

    if not hallazgos:
        hallazgos.append({
            "severidad": "BAJA",
            "categoria": "Operación Nominal",
            "titulo": "Sin desviaciones críticas detectadas",
            "detalle": "Las predicciones ML, tarifas del catálogo y registros de planta operan dentro de parámetros esperados.",
            "recomendacion": "Continuar monitoreo periódico tras cada bloque de 50 lotes procesados.",
        })

    salud_score = max(42, min(100, 100 - penalizacion))
    estado_general = "ÓPTIMO" if salud_score >= 85 else ("ATENCIÓN REQUERIDA" if salud_score >= 65 else "RIESGO OPERATIVO")

    return _Response({
        "salud_operativa_pct": salud_score,
        "estado_general": estado_general,
        "modelo_auditor": "IsolationForest + Drift & Sanitary Governance v2.0",
        "metricas": {
            "total_ordenes": total_ordenes,
            "corregidas_por_reglas": len(corregidas),
            "tasa_drift_pct": round(drift_rate * 100, 1),
            "anomalias_estadisticas": len(anomalias_if),
            "eventos_bitacora": len(audits),
            "usuarios_activos": UserModel.objects.count() if UserModel else 0,
        },
        "anomalias_detectadas": anomalias_if,
        "hallazgos": hallazgos,
    })


_orig_consultar_asistente = consultar_asistente

@_api_view(["POST"])
@_permission_classes([_IsAuthenticated])
def consultar_asistente(request, *args, **kwargs):
    raw_msg = (
        request.data.get("mensaje")
        or request.data.get("texto")
        or request.data.get("pregunta")
        or ""
    ).strip()
    norm = _norm_txt(raw_msg)

    dominio_kw = {
        "lav", "folio", "orden", "pedido", "lote", "ciclo", "programa", "catalogo",
        "precio", "costo", "tarifa", "kilo", "kg", "ropa", "textil", "algodon",
        "lino", "poliester", "quirurgico", "hospital", "hotel", "restaurante",
        "industrial", "grasa", "biologica", "suciedad", "desinfeccion", "termica",
        "desengrasante", "delicado", "estandar", "express", "regla", "cotizar",
        "cotizacion", "recomendar", "recomendacion", "lavanderia", "planta",
        "entrega", "secado", "lavado", "recepcion", "quimico", "temperatura",
        "hola", "buenos", "buenas", "saludos", "ayuda", "gracias", "menu"
    }
    tokens = set(_re.findall(r"[a-z0-9]+", norm))
    tiene_folio = bool(_re.search(r"lav-\d{4}-\d+", norm))
    overlap = tokens.intersection(dominio_kw)

    # 1. Guardia estricta fuera de dominio
    if raw_msg and not tiene_folio and len(overlap) == 0:
        return _Response({
            "intencion": "fuera_de_dominio",
            "confianza": 0.96,
            "respuesta": (
                "Lo siento, soy el asistente especializado de HydroClean OS (lavandería industrial). "
                "Solo puedo ayudarte con rastreo de folios, catálogo de ciclos, cotizaciones de lotes "
                "y explicación de reglas sanitarias."
            ),
            "accion_sugerida": None,
        })

    # 2. Explicacion contextual de reglas o del ciclo asignado a un lote
    pide_explicacion = (
        ("por que" in norm or "porque" in norm or "motivo" in norm or "razon" in norm or "explica" in norm or "regla" in norm)
        and any(k in norm for k in ["salio", "asigno", "toco", "ciclo", "programa", "desengrasante", "desinfeccion", "termica", "delicado", "estandar", "regla", "lote", "folio", "orden"])
    )
    if pide_explicacion:
        OrdenModel = _get_model_by_hint(["orden"])
        ProgramaModel = _get_model_by_hint(["programa"])
        orden_obj = None
        if OrdenModel:
            m_fol = _re.search(r"(LAV-\d{4}-\d+)", raw_msg.upper())
            if m_fol:
                orden_obj = OrdenModel.objects.filter(folio__iexact=m_fol.group(1)).first()
            if orden_obj is None:
                user = getattr(request, "user", None)
                qs = OrdenModel.objects.all().order_by("-id")
                if user and hasattr(OrdenModel, "cliente"):
                    mias = qs.filter(cliente=user)
                    orden_obj = mias.first() or qs.first()
                else:
                    orden_obj = qs.first()

        explicacion = _explicar_orden_o_ciclo(norm, orden_obj, ProgramaModel)
        return _Response({
            "intencion": "explicacion_reglas",
            "confianza": 0.94,
            "respuesta": explicacion,
            "accion_sugerida": None,
        })

    # 3. Delegar al flujo original para saludos, catalogos, folios y cotizaciones
    resp = _orig_consultar_asistente(getattr(request, '_request', request), *args, **kwargs)
    try:
        if hasattr(resp, "data") and isinstance(resp.data, dict):
            if resp.data.get("intencion") == "fuera_de_dominio":
                resp.data["confianza"] = max(float(resp.data.get("confianza", 0.92)), 0.93)
    except Exception:
        pass
    return resp
