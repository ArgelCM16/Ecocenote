"""
Autenticación simple para el panel de administración: un API key fijo
guardado en el .env del servidor. El panel web lo pide una vez y lo manda
en cada request como header `X-Admin-Key`.

Esto NO es Firebase Auth a propósito: el panel lo usarás tú (el dueño de
la app), no los usuarios finales, así que un API key es suficiente y mucho
más simple de operar.
"""
import os
from dotenv import load_dotenv
from fastapi import Header, HTTPException

load_dotenv()

ADMIN_API_KEY = os.getenv("ADMIN_API_KEY", "changeme")


def require_admin(x_admin_key: str = Header(..., alias="X-Admin-Key")):
    if not ADMIN_API_KEY or ADMIN_API_KEY == "changeme":
        raise HTTPException(
            status_code=500,
            detail="ADMIN_API_KEY no está configurado de forma segura en el servidor (.env).",
        )
    if x_admin_key != ADMIN_API_KEY:
        raise HTTPException(status_code=401, detail="X-Admin-Key inválido.")
    return True
