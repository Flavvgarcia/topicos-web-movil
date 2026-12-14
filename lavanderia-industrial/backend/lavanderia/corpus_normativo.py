CORPUS_RAG = [
    {"id": "NORM-75", "chunk": "Carga hospitalaria o biologica requiere Desinfeccion Termica a 75 C."},
    {"id": "NORM-30", "chunk": "Lino fino sin carga biologica se protege en Ciclo Delicado a 30 C."},
]

def recuperar_normativa(q: str):
    return [c for c in CORPUS_RAG if any(w in c["chunk"].lower() for w in q.lower().split())] or CORPUS_RAG[:1]
