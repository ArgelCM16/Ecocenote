# EcoCenote 🌊

App móvil que ayuda a los viajeros a encontrar el cenote **menos concurrido**
según sus preferencias, evitando puntos turísticos sobrecontaminados —
construida con Flutter, un backend en Python/FastAPI, y Firebase (Auth +
Firestore) como base de datos.

Este repositorio contiene **tres proyectos independientes** que trabajan
juntos:

```
ecocenote-monorepo/
├── ecocenote/           → App móvil (Flutter)
├── ecocenote_api/       → Backend REST (Python + FastAPI + Firebase Admin SDK)
└── ecocenote_admin/     → Panel web de administración (HTML + Bootstrap + JS)
```

## Arquitectura

```
┌─────────────────┐        HTTPS        ┌──────────────────────┐
│   App Flutter    │ ───────────────────▶│   API Python/FastAPI  │
│ (iOS / Android)  │◀─────────────────── │     ecocenote_api/    │
└─────────────────┘   JSON + Bearer JWT  └──────────┬────────────┘
                                                     │ Admin SDK
                                                     ▼
┌─────────────────┐   HTTPS + X-Admin-Key ┌──────────────────────┐
│  Panel Admin     │──────────────────────▶│  Firebase             │
│ (navegador)       │                       │  ├── Authentication   │
│ ecocenote_admin/  │                       │  └── Firestore        │
└─────────────────┘                        └──────────────────────┘
```

**Ni la app ni el panel de administración hablan directo con Firebase.**
Todo pasa por el backend en Python, que:
- Verifica el **ID Token de Firebase Auth** en cada request de la app (favoritos, perfil).
- Verifica un **API Key propio** (`X-Admin-Key`) en cada request del panel de administración.
- Es el único que tiene la credencial de servicio de Firebase (`serviceAccountKey.json`).

Esto simplifica mucho la seguridad: no hay reglas de Firestore que mantener
para clientes, porque los clientes nunca tocan Firestore directamente.

## Los tres proyectos

| Carpeta | Qué es | Stack | README |
|---|---|---|---|
| `ecocenote/` | App móvil que usan los viajeros | Flutter + Firebase Auth | [ecocenote/README.md](ecocenote/README.md) |
| `ecocenote_api/` | Backend que conecta todo con Firebase | Python + FastAPI + firebase-admin | [ecocenote_api/README.md](ecocenote_api/README.md) |
| `ecocenote_admin/` | Panel para administrar cenotes y usuarios | HTML + Bootstrap 5 + JS puro | [ecocenote_admin/README.md](ecocenote_admin/README.md) |

## Orden recomendado para poner todo a correr desde cero

1. **Crea el proyecto de Firebase** (Firestore + Authentication con Email/Password y Anónimo habilitados).
   → Ver sección "Configurar Firebase" en `ecocenote_api/README.md`.

2. **Levanta el backend** (`ecocenote_api/`):
   ```bash
   cd ecocenote_api
   python -m venv venv && source venv/bin/activate
   pip install -r requirements.txt
   cp .env.example .env      # ajusta ADMIN_API_KEY y la ruta de tu credencial
   python scripts/seed_firestore.py
   uvicorn app.main:app --reload --port 8000
   ```

3. **Abre el panel de administración** (`ecocenote_admin/`) y confirma que puedes ver los cenotes de ejemplo:
   ```bash
   cd ecocenote_admin
   python -m http.server 5500
   ```
   → http://localhost:5500, configura URL del API + Admin Key.

4. **Conecta y corre la app** (`ecocenote/`):
   ```bash
   cd ecocenote
   flutter create . --org com.tuempresa --project-name ecocenote
   dart pub global activate flutterfire_cli
   flutterfire configure
   flutter pub get
   flutter run
   ```
   Antes de esto, actualiza `baseUrl` en `lib/services/api_service.dart` para que apunte a tu API.

5. **Cuando quieras que tu celular (no solo tu compu) alcance el backend**, despliega `ecocenote_api/` en Render, Cloud Run o Railway (gratis) y actualiza `baseUrl` con esa URL pública.

## Modelo de datos (Firestore)

**`cenotes`** — `name`, `distance_km`, `type` (`Abierto`/`Caverna`), `history_visit`, `kidsFriendly`, `restaurant`, `activity`, `recommended`, `img`.

**`favorites`** — un doc por favorito, ID = `{uid}_{cenoteId}` (evita duplicados automáticamente).

**`users`** — `email`, `visitedCount`, `createdAt`. Los Eco-Puntos se calculan al vuelo: `visitedCount * 15 + favoritesCount * 5`.

## El algoritmo (IPO)

- **Input**: filtros del usuario (distancia máxima, tipo, niños, restaurante, actividad).
- **Process**: filtra los cenotes por coincidencia exacta y calcula `predicted_capacity = history_visit * 1.20`.
- **Output**: el cenote elegible con la **menor** congestión esperada.

Corre del lado de la app (Flutter); el backend también expone una versión
opcional en `GET /api/cenotes/best` por si algún día se quiere mover al servidor.

## Autenticación

Firebase Authentication con dos métodos:
- **Correo/contraseña** (registro e inicio de sesión reales)
- **Anónimo** (botón "Continuar como Invitado")

El backend verifica el ID Token de cada usuario en cada request — la app
nunca puede hacerse pasar por otro usuario.
