"""
Script para poblar la colección `cenotes` en Firestore con datos iniciales.
Corre esto UNA VEZ después de crear tu proyecto de Firebase:

    python scripts/seed_firestore.py

Requiere que serviceAccountKey.json (o la ruta indicada en
FIREBASE_CREDENTIALS_PATH) ya exista en la raíz del proyecto.
"""
import os
import sys

sys.path.append(os.path.join(os.path.dirname(__file__), ".."))

from app.firebase_client import db  # noqa: E402

CENOTES = [
    {
        "name": "Cenote Azul Profundo",
        "distance_km": 8,
        "type": "Abierto",
        "history_visit": 320,
        "kidsFriendly": True,
        "restaurant": True,
        "activity": "Nado",
        "recommended": True,
        "img": "https://images.unsplash.com/photo-1544552866-d3ed42536cfd?w=600",
    },
    {
        "name": "Caverna del Silencio",
        "distance_km": 15,
        "type": "Caverna",
        "history_visit": 90,
        "kidsFriendly": False,
        "restaurant": False,
        "activity": "Buceo",
        "recommended": True,
        "img": "https://images.unsplash.com/photo-1602002418082-a4443e081dd1?w=600",
    },
    {
        "name": "Cenote Raíz Sagrada",
        "distance_km": 5,
        "type": "Abierto",
        "history_visit": 410,
        "kidsFriendly": True,
        "restaurant": True,
        "activity": "Snorkel",
        "recommended": False,
        "img": "https://images.unsplash.com/photo-1559825481-12a05cc00344?w=600",
    },
    {
        "name": "Gruta Esmeralda",
        "distance_km": 22,
        "type": "Caverna",
        "history_visit": 60,
        "kidsFriendly": False,
        "restaurant": False,
        "activity": "Rappel",
        "recommended": True,
        "img": "https://images.unsplash.com/photo-1516815231560-8f41ec531527?w=600",
    },
    {
        "name": "Cenote Luz del Alba",
        "distance_km": 12,
        "type": "Abierto",
        "history_visit": 150,
        "kidsFriendly": True,
        "restaurant": False,
        "activity": "Nado",
        "recommended": False,
        "img": "https://images.unsplash.com/photo-1580537659466-0a9bfa916a54?w=600",
    },
    {
        "name": "Caverna Jaguar Blanco",
        "distance_km": 30,
        "type": "Caverna",
        "history_visit": 40,
        "kidsFriendly": False,
        "restaurant": True,
        "activity": "Buceo",
        "recommended": False,
        "img": "https://images.unsplash.com/photo-1590055531615-f16d36ffe8ec?w=600",
    },
    {
        "name": "Cenote Flor de Ceiba",
        "distance_km": 3,
        "type": "Abierto",
        "history_visit": 260,
        "kidsFriendly": True,
        "restaurant": True,
        "activity": "Snorkel",
        "recommended": True,
        "img": "https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=600",
    },
    {
        "name": "Gruta del Eco",
        "distance_km": 18,
        "type": "Caverna",
        "history_visit": 75,
        "kidsFriendly": True,
        "restaurant": False,
        "activity": "Rappel",
        "recommended": False,
        "img": "https://images.unsplash.com/photo-1518709268805-4e9042af2176?w=600",
    },
]


def seed():
    collection = db.collection("cenotes")

    existing = list(collection.limit(1).stream())
    if existing:
        answer = input(
            "La colección 'cenotes' ya tiene datos. ¿Agregar de todas formas? (s/N): "
        )
        if answer.strip().lower() != "s":
            print("Cancelado.")
            return

    for cenote in CENOTES:
        collection.add(cenote)
        print(f"  + {cenote['name']}")

    print(f"\nListo: {len(CENOTES)} cenotes agregados a Firestore.")


if __name__ == "__main__":
    seed()
