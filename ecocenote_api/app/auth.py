"""
Dependencia de FastAPI que verifica el ID Token de Firebase Authentication
enviado por la app en el header `Authorization: Bearer <token>`.

Esto es lo que permite que /api/favorites y /api/users/* sepan con certeza
quién es el usuario, sin confiar en un userId que mande el cliente.
"""
from fastapi import Header, HTTPException
from firebase_admin import auth as firebase_auth


def get_current_user(authorization: str = Header(..., description="Bearer <idToken>")):
    if not authorization.startswith("Bearer "):
        raise HTTPException(
            status_code=401,
            detail="Falta el token de autenticación. Envía el header "
                   "'Authorization: Bearer <idToken>'.",
        )
    token = authorization.split(" ", 1)[1]
    try:
        decoded = firebase_auth.verify_id_token(token)
    except Exception as err:
        raise HTTPException(status_code=401, detail=f"Token inválido o expirado: {err}")

    uid = decoded["uid"]
    email = decoded.get("email") or decoded.get("firebase", {}).get("identities", {}).get("email", [None])[0]
    return uid, email
