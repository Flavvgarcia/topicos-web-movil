from abc import ABC, abstractmethod

class ReglaLavadoStrategy(ABC):
    @abstractmethod
    def es_posible(self, ctx: dict, prog: str) -> bool: ...
    @abstractmethod
    def aplicar_regla(self, ctx: dict, prog: str) -> tuple[str, bool, str]: ...

class ReglaSanitariaHospitalariaStrategy(ReglaLavadoStrategy):
    def es_posible(self, ctx: dict, prog: str) -> bool:
        crit = (ctx.get("sector_cliente") == "hospitalario" or ctx.get("nivel_suciedad") == "biologica")
        return (not crit) or prog == "Desinfeccion_Termica_Hospitalaria"
    def aplicar_regla(self, ctx: dict, prog: str) -> tuple[str, bool, str]:
        if not self.es_posible(ctx, prog):
            return "Desinfeccion_Termica_Hospitalaria", True, "Normativa sanitaria: carga hospitalaria o biologica."
        return prog, False, ""

class ReglaProteccionLinoStrategy(ReglaLavadoStrategy):
    def es_posible(self, ctx: dict, prog: str) -> bool:
        return not (ctx.get("tipo_textil") == "lino" and ctx.get("nivel_suciedad") != "biologica" and "Desengrasante" in prog)
    def aplicar_regla(self, ctx: dict, prog: str) -> tuple[str, bool, str]:
        if not self.es_posible(ctx, prog):
            return "Ciclo_Delicado_Frio", True, "Proteccion textil del lino fino a 30 C."
        return prog, False, ""

ESTRATEGIAS = [ReglaSanitariaHospitalariaStrategy(), ReglaProteccionLinoStrategy()]

def aplicar_reglas(ctx: dict, clase_predicha: str) -> dict:
    prog, corr, motivos = clase_predicha, False, []
    for est in ESTRATEGIAS:
        prog, c, m = est.aplicar_regla(ctx, prog)
        if c:
            corr = True
            motivos.append(m)
    return {"clase_final": prog, "corregido": corr, "motivo_correccion": " ".join(motivos)}
