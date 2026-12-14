import requests
class PedidoOrquestadorFacade:
    def crear_pedido(self, payload: dict, token: str = "") -> dict:
        r = requests.post("http://localhost:8000/api/recomendar/", json=payload, headers={"Authorization": f"Bearer {token}"}, timeout=10)
        return r.json()
