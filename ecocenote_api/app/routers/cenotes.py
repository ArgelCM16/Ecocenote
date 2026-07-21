from typing import List
from fastapi import APIRouter, Depends, HTTPException, Query

from ..admin_auth import require_admin
from ..firebase_client import db
from ..models import Cenote, CenoteCreate, CenoteWithCapacity

router = APIRouter(prefix="/api/cenotes", tags=["cenotes"])


def _doc_to_cenote(doc) -> Cenote:
    data = doc.to_dict()
    data["_id"] = doc.id
    return Cenote(**data)


@router.get("", response_model=List[Cenote])
def list_cenotes():
    """
    Devuelve todos los cenotes disponibles. Este es el endpoint que
    consume `ApiService.fetchCenotes()` en la app.
    """
    try:
        docs = db.collection("cenotes").stream()
        return [_doc_to_cenote(doc) for doc in docs]
    except Exception as err:
        raise HTTPException(
            status_code=500,
            detail=f"Error al conectar con el servidor: {err}",
        )


@router.get("/best")
def get_best_cenote(
    maxDistance: float = Query(20, description="Distancia máxima en km"),
    type: str = Query("all", description="'all' | 'Abierto' | 'Caverna'"),
    kidsFriendly: bool = Query(False),
    restaurant: bool = Query(False),
    activity: str = Query("Cualquiera"),
):
    """
    Endpoint opcional que replica el Algoritmo IPO en el servidor:
    Input  -> filtros recibidos por query params
    Process -> filtra por coincidencia EXACTA y calcula predicted_capacity = history_visit * 1.20
    Output -> el cenote elegible con la MENOR predicted_capacity

    La app Flutter ya implementa este mismo algoritmo del lado del cliente
    (lib/utils/ipo_algorithm.dart) usando la lista completa de /api/cenotes,
    así que usar este endpoint es opcional — está aquí por si en el futuro
    prefieres mover el cálculo al servidor.
    """
    try:
        docs = list(db.collection("cenotes").stream())
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")

    eligible: List[CenoteWithCapacity] = []
    for doc in docs:
        c = _doc_to_cenote(doc)
        if c.distance_km > maxDistance:
            continue
        if type != "all" and c.type != type:
            continue
        if kidsFriendly and not c.kidsFriendly:
            continue
        if restaurant and not c.restaurant:
            continue
        if activity != "Cualquiera" and c.activity != activity:
            continue
        predicted_capacity = round(c.history_visit * 1.20)
        eligible.append(CenoteWithCapacity(**c.model_dump(by_alias=True), predicted_capacity=predicted_capacity))

    if not eligible:
        return {"winner": None}

    winner = min(eligible, key=lambda c: c.predicted_capacity)
    return {"winner": winner.model_dump(by_alias=True)}


# ============================================================================
# ENDPOINTS DE ADMINISTRACIÓN (requieren header X-Admin-Key)
# Usados por el panel web (admin/index.html).
# ============================================================================

@router.post("", response_model=Cenote, status_code=201, dependencies=[Depends(require_admin)])
def create_cenote(payload: CenoteCreate):
    try:
        doc_ref = db.collection("cenotes").document()
        doc_ref.set(payload.model_dump())
        return Cenote(_id=doc_ref.id, **payload.model_dump())
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.put("/{cenote_id}", response_model=Cenote, dependencies=[Depends(require_admin)])
def update_cenote(cenote_id: str, payload: CenoteCreate):
    try:
        doc_ref = db.collection("cenotes").document(cenote_id)
        if not doc_ref.get().exists:
            raise HTTPException(status_code=404, detail="Cenote no encontrado.")
        doc_ref.set(payload.model_dump())
        return Cenote(_id=cenote_id, **payload.model_dump())
    except HTTPException:
        raise
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.delete("/{cenote_id}", dependencies=[Depends(require_admin)])
def delete_cenote(cenote_id: str):
    try:
        db.collection("cenotes").document(cenote_id).delete()
        return {"deleted": True}
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")
