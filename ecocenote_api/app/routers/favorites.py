from datetime import datetime, timezone
from typing import List

from fastapi import APIRouter, Depends, HTTPException
from google.cloud.firestore_v1.base_query import FieldFilter

from ..auth import get_current_user
from ..firebase_client import db
from ..models import FavoriteCreate, FavoriteOut

router = APIRouter(prefix="/api/favorites", tags=["favorites"])


def _fav_doc_id(uid: str, cenote_id: str) -> str:
    # ID compuesto: evita duplicados de forma natural (upsert-safe).
    return f"{uid}_{cenote_id}"


@router.get("", response_model=List[FavoriteOut])
def list_favorites(current=Depends(get_current_user)):
    """Devuelve los favoritos del usuario autenticado."""
    uid, _ = current
    try:
        query = db.collection("favorites").where(filter=FieldFilter("userId", "==", uid)).stream()
        return [FavoriteOut(cenoteId=doc.to_dict()["cenoteId"]) for doc in query]
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.post("", status_code=201)
def save_favorite(payload: FavoriteCreate, current=Depends(get_current_user)):
    """Guarda un favorito para el usuario autenticado. Duplicados = upsert seguro."""
    uid, _ = current
    try:
        doc_id = _fav_doc_id(uid, payload.cenoteId)
        doc_ref = db.collection("favorites").document(doc_id)

        if doc_ref.get().exists:
            return {"_id": doc_id, "duplicated": False, "message": "Ya existía, no se duplicó"}

        doc_ref.set(
            {
                "userId": uid,
                "cenoteId": payload.cenoteId,
                "createdAt": datetime.now(timezone.utc),
            }
        )
        return {"_id": doc_id, "duplicated": False}
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.delete("/{cenote_id}")
def delete_favorite(cenote_id: str, current=Depends(get_current_user)):
    """Elimina un favorito del usuario autenticado."""
    uid, _ = current
    try:
        doc_id = _fav_doc_id(uid, cenote_id)
        db.collection("favorites").document(doc_id).delete()
        return {"deleted": True}
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")
