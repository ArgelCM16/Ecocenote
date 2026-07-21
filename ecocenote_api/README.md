# EcoCenote API (Python + Firebase)

Backend REST que conecta la app **EcoCenote** con **Firebase** (Authentication +
Firestore), y que además alimenta el panel web de administración.

## 1. Habilitar Firebase Authentication

1. Ve a **https://console.firebase.google.com** → tu proyecto.
2. Menú lateral → **Authentication** → pestaña **"Sign-in method"**.
3. Habilita estos dos proveedores:
   - **Correo electrónico/contraseña** (Email/Password)
   - **Anónimo** (Anonymous) — este es el que usa el botón "Continuar como Invitado"
4. Guarda.

Con eso, la app ya puede registrar usuarios, iniciar sesión y entrar como invitado.

## 2. Diseño de la base de datos (Firestore)

### Colección `cenotes`
Igual que antes: `name`, `distance_km`, `type`, `history_visit`, `kidsFriendly`,
`restaurant`, `activity`, `recommended`, `img`. ID del doc = `_id`.

### Colección `favorites`
Un documento por favorito, ID = `{uid}_{cenoteId}` (evita duplicados).
`userId` ahora es el **UID real de Firebase Auth** (ya no un email de mentira),
verificado en cada request — el cliente ya no puede falsear de quién es un favorito.

### Colección `users`
| Campo          | Tipo      | Notas                                    |
|----------------|-----------|--------------------------------------------|
| `email`        | string    | Tomado del token de Firebase Auth           |
| `visitedCount` | number    | Se incrementa al presionar "Finalizar ruta" |
| `createdAt`    | timestamp | Se crea la primera vez que el usuario entra |

`ecoPoints` y `favoritesCount` **no se guardan**: se calculan al vuelo
(`ecoPoints = visitedCount * 15 + favoritesCount * 5`) para que nunca se
desincronicen.

## 3. Endpoints

### Públicos
| Método | Ruta            | Uso                          |
|--------|-----------------|-------------------------------|
| GET    | `/api/cenotes`  | Lista completa de cenotes      |
| GET    | `/api/cenotes/best?...` | (Opcional) algoritmo IPO en servidor |

### Requieren `Authorization: Bearer <idToken de Firebase>`
| Método | Ruta                  | Uso                                       |
|--------|------------------------|--------------------------------------------|
| POST   | `/api/users/sync`      | Crear el perfil la primera vez que se entra |
| GET    | `/api/users/me`        | Perfil: email, ecoPoints, visitedCount, favoritesCount |
| POST   | `/api/users/me/visit`  | Registrar que se completó una ruta (GPS)   |
| GET    | `/api/favorites`       | Favoritos del usuario autenticado          |
| POST   | `/api/favorites`       | Guardar favorito `{cenoteId}`              |
| DELETE | `/api/favorites/{id}`  | Quitar favorito                            |

### Requieren header `X-Admin-Key` (panel de administración)
| Método | Ruta                        | Uso                          |
|--------|------------------------------|-------------------------------|
| POST   | `/api/cenotes`               | Crear cenote                  |
| PUT    | `/api/cenotes/{id}`           | Editar cenote                 |
| DELETE | `/api/cenotes/{id}`           | Borrar cenote                 |
| GET    | `/api/admin/users`            | Lista de usuarios con stats   |
| DELETE | `/api/admin/users/{uid}`      | Borra usuario (Firestore + Firebase Auth + sus favoritos) |

## 4. Configurar y correr

```bash
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt

cp .env.example .env
# Edita .env: pon una ADMIN_API_KEY larga y aleatoria (la usarás en el panel web)

python scripts/seed_firestore.py   # solo la primera vez

uvicorn app.main:app --reload --port 8000
```

Docs interactivas: http://localhost:8000/docs

## 5. Desplegarlo

Igual que antes: Render / Cloud Run / Railway. No olvides:
- Configurar `serviceAccountKey.json` como archivo secreto (o su contenido como variable de entorno)
- Configurar `ADMIN_API_KEY` como variable de entorno en el hosting

## 6. Conectar con Flutter

En `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'https://TU-URL-DESPLEGADA.com/api';
```

## 7. Panel de administración

Está en la carpeta `admin/` (entregada aparte). Ábrelo con cualquier
servidor estático (o `python -m http.server` dentro de esa carpeta) y
pídele la URL del API + la `ADMIN_API_KEY` que pusiste en el `.env`.
