from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .routers import cenotes, favorites, users, admin_users

app = FastAPI(
    title="EcoCenote API",
    description="Backend REST sobre Firebase (Auth + Firestore) para la app EcoCenote.",
    version="1.1.0",
)

# En producción, reemplaza "*" por el dominio/paquete real de tu app si aplica.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(cenotes.router)
app.include_router(favorites.router)
app.include_router(users.router)
app.include_router(admin_users.router)


@app.get("/")
def health_check():
    return {"status": "ok", "service": "EcoCenote API"}
