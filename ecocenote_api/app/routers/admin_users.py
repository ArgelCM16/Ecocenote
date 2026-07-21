from typing import List

from fastapi import APIRouter, Depends, HTTPException
from firebase_admin import auth as firebase_auth
from google.cloud.firestore_v1.base_query import FieldFilter

from ..admin_auth import require_admin
from ..firebase_client import db
from ..models import AdminUserOut

router = APIRouter(prefix="/api/admin/users", tags=["admin"])


@router.get("", response_model=List[AdminUserOut], dependencies=[Depends(require_admin)])
def list_users():
    try:
        users = []
        for doc in db.collection("users").stream():
            data = doc.to_dict()
            uid = doc.id
            favorites_count = len(
                list(db.collection("favorites").where(filter=FieldFilter("userId", "==", uid)).stream())
            )
            visited = data.get("visitedCount", 0)
            created_at = data.get("createdAt")
            users.append(
                AdminUserOut(
                    uid=uid,
                    email=data.get("email"),
                    ecoPoints=visited * 15 + favorites_count * 5,
                    visitedCount=visited,
                    favoritesCount=favorites_count,
                    createdAt=created_at.isoformat() if created_at else None,
                )
            )
        return users
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")


@router.delete("/{uid}", dependencies=[Depends(require_admin)])
def delete_user(uid: str):
    """
    Borra el perfil del usuario en Firestore, sus favoritos, y (si es
    posible) su cuenta de Firebase Authentication.
    """
    try:
        db.collection("users").document(uid).delete()

        for doc in db.collection("favorites").where(filter=FieldFilter("userId", "==", uid)).stream():
            doc.reference.delete()

        try:
            firebase_auth.delete_user(uid)
        except Exception:
            # El usuario puede ya no existir en Firebase Auth; no es un error fatal.
            pass

        return {"deleted": True}
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Error al conectar con el servidor: {err}")
