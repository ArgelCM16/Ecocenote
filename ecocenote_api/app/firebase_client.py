"""
Inicializa la conexión a Firebase Firestore usando el Admin SDK.

Como el backend (este API) es quien habla con Firestore -y no la app
Flutter directamente- no necesitas configurar reglas de seguridad de
Firestore para el cliente móvil: basta con que este servicio tenga el
archivo de credenciales del Service Account.
"""
import os
from dotenv import load_dotenv
import firebase_admin
from firebase_admin import credentials, firestore

load_dotenv()

_CRED_PATH = os.getenv("FIREBASE_CREDENTIALS_PATH", "serviceAccountKey.json")


def get_firestore_client():
    if not firebase_admin._apps:
        if not os.path.exists(_CRED_PATH):
            raise RuntimeError(
                f"No se encontró el archivo de credenciales de Firebase en '{_CRED_PATH}'. "
                "Descárgalo desde Firebase Console > Configuración del proyecto > "
                "Cuentas de servicio > Generar nueva clave privada, y colócalo en la "
                "raíz del proyecto (o ajusta FIREBASE_CREDENTIALS_PATH en tu .env)."
            )
        cred = credentials.Certificate(_CRED_PATH)
        firebase_admin.initialize_app(cred)
    return firestore.client()


db = get_firestore_client()
