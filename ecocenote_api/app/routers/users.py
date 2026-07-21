from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from google.cloud import firestore
from google.cloud.firestore_v1.base_query import FieldFilter

from ..auth import get_current_user
from ..firebase_client import db
from ..models import UserProfile

router = APIRouter(prefix="/api/users", tags=["users"])


def _favorites_count(uid: str) -> int:
    return len(list(db.collection("favorites").where(filter=FieldFilter("userId", "==", uid)).stream()))


def _profile_from_doc(data: dict, uid: str, fallback_email: str | None) -> UserProfile:
    visited = data.get("visitedCount", 0)
    favorites = _favorites_count(uid)
    # Misma fórmula de Eco-Puntos que usaba la app: 15 por visita + 5 por favorito.
    eco_points = visited * 15 + favorites * 5
    return UserProfile(
        email=data.get("email", fallback_email),
        ecoPoints=eco_points,
        visitedCount=visited,
        favoritesCount=favorites,
    )


@router.post("/sync", status_code=200)
def sync_user(current=Depends(get_current_user)):
    """
    Llamar justo después de iniciar sesión / registrarse en la app.
    Crea el documento del usuario en Firestore si es la primera vez que entra.
    """
    uid, email = current
    try:
        doc_ref = db.collection("users").document(uid)
        if not doc_ref.get().exists:
            doc_ref.set(
                {
                    "email": email,
                    "visitedCount": 0,
                    "createdAt": datetime.now(timezone.utc),
                }
            )
        return {"uid": uid, "email": email}
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.get("/me", response_model=UserProfile)
def get_me(current=Depends(get_current_user)):
    uid, email = current
    try:
        doc = db.collection("users").document(uid).get()
        data = doc.to_dict() if doc.exists else {}
        return _profile_from_doc(data, uid, email)
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.post("/me/visit", response_model=UserProfile)
def register_visit(current=Depends(get_current_user)):
    """
    Llamar cuando el usuario presiona 'Finalizar ruta' en el simulador GPS.
    Incrementa visitedCount de forma atómica.
    """
    uid, email = current
    try:
        doc_ref = db.collection("users").document(uid)
        doc_ref.set({"visitedCount": firestore.Increment(1)}, merge=True)
        doc = doc_ref.get()
        return _profile_from_doc(doc.to_dict(), uid, email)
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")
