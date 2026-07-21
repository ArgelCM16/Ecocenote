# EcoCenote — Prototipo Flutter

Prototipo funcional de la app móvil **EcoCenote**, con autenticación real de
Firebase (registro, login, invitado) y conectada al backend en
`ecocenote_api/`.

## 0. Completar la estructura del proyecto (importante)

Este zip solo trae la carpeta `lib/` y `pubspec.yaml` — te falta generar las
carpetas nativas de Android/iOS. Corre esto UNA VEZ dentro de la carpeta:

```bash
flutter create . --org com.tuempresa --project-name ecocenote
```

Esto genera `android/`, `ios/`, etc. **sin tocar tu carpeta `lib/`** (Flutter
detecta que ya existe y no la sobreescribe).

## 1. Conectar el proyecto a Firebase (FlutterFire CLI)

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Te va a pedir:
- Elegir tu proyecto de Firebase (el mismo `ecocenote-bb6b4` que ya usas en el backend)
- Elegir las plataformas (Android / iOS / Web, las que necesites)

Esto **sobreescribe automáticamente** `lib/firebase_options.dart` con tus
valores reales, y genera `android/app/google-services.json` (y el
equivalente de iOS). El archivo que te dejé en el zip es solo un placeholder
para que el proyecto compile antes de correr este paso.

## 2. Habilitar los métodos de inicio de sesión en Firebase

En https://console.firebase.google.com → tu proyecto → **Authentication** →
**Sign-in method**, habilita:
- **Correo electrónico/contraseña**
- **Anónimo**

(Ver también el README de `ecocenote_api/`, sección 1 — es el mismo paso.)

## 3. Instalar dependencias y correr

```bash
flutter pub get
flutter run
```

## 4. Conectar con tu backend Python

En `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'https://TU-URL-DESPLEGADA.com/api';
```

## Qué cambió con Firebase Auth real

- **Login / Registrarme / Invitado** ahora usan `firebase_auth` de verdad:
  `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`,
  `signInAnonymously`. Los errores (correo ya usado, contraseña débil,
  credenciales incorrectas, etc.) se muestran traducidos al español.
- Cada request a `/favorites` y `/users/*` manda el **ID Token** del usuario
  logueado (`Authorization: Bearer <token>`) — el backend verifica ese token
  y ya no confía en un `userId` que mande el cliente.
- **Perfil**: los Eco-Puntos y el contador de visitas ahora vienen del
  backend (`/api/users/me`) y persisten entre sesiones. Si el backend no
  responde, la app sigue funcionando con un conteo local como respaldo.
- Se agregó un botón de **"Cerrar sesión"** en el Perfil.

## Estructura del proyecto

```
lib/
├── main.dart                  # Inicializa Firebase + tema de la app
├── firebase_options.dart       # Placeholder — flutterfire configure lo reemplaza
├── ecocenote_app.dart          # Estado global + navegación
├── models/cenote.dart
├── services/api_service.dart   # Capa de servicios (con auth de Firebase)
├── utils/ipo_algorithm.dart
├── widgets/
└── screens/
    ├── login_screen.dart       # Firebase Auth real
    ├── home_screen.dart
    ├── explore_screen.dart
    ├── routes_screen.dart
    ├── profile_screen.dart     # Eco-Puntos del backend + cerrar sesión
    └── gps_screen.dart
```
