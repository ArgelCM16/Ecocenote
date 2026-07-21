# EcoCenote — Panel de Administración

Panel web estático (HTML + Bootstrap 5 + JS puro) para administrar los
cenotes y usuarios de la app, hablando directo con tu backend en
`ecocenote_api/`.

## Cómo usarlo

1. Corre tu API (local o desplegado) — ver README de `ecocenote_api/`.
2. Abre `index.html` con un servidor estático simple, por ejemplo:
   ```bash
   cd ecocenote_admin
   python -m http.server 5500
   ```
   y entra a http://localhost:5500 en tu navegador. (Abrirlo como archivo
   `file://` directamente también funciona en la mayoría de navegadores,
   pero un servidor local evita problemas de CORS en algunos casos.)
3. Haz clic en **"Configuración"** (arriba a la derecha) y pon:
   - **URL del API**: por ejemplo `http://localhost:8000/api` o tu URL desplegada
   - **Admin Key**: el mismo valor que pusiste en `ADMIN_API_KEY` en el `.env` del backend
4. Guarda — el panel carga automáticamente los cenotes y usuarios.

## Qué puedes hacer

### Pestaña Cenotes
- Ver todos los cenotes en una tabla (imagen, nombre, tipo, distancia, visitas
  históricas, apto para niños, restaurante, actividad, recomendado).
- **Nuevo cenote**: formulario completo con todos los campos del modelo.
- **Editar**: mismo formulario, precargado.
- **Borrar**: con confirmación.

### Pestaña Usuarios
- Ver todos los usuarios registrados (correo, Eco-Puntos, cenotes visitados,
  favoritos, fecha de registro).
- **Borrar usuario**: elimina su perfil de Firestore, sus favoritos, y su
  cuenta de Firebase Authentication.

## Seguridad

- La configuración (URL + Admin Key) se guarda solo en el `localStorage` de
  tu navegador — no se sube a ningún lado.
- El Admin Key viaja en el header `X-Admin-Key` en cada request. Por eso es
  importante que:
  - Uses una clave larga y aleatoria en producción (no dejes `changeme`).
  - Sirvas este panel y tu API por **HTTPS** una vez desplegados, para que
    esa clave no viaje en texto plano por la red.
- Este panel está pensado para que lo uses tú (el administrador), no para
  exponerlo públicamente sin protección adicional (ej. ponerlo detrás de un
  login del hosting, una VPN, o restringir el acceso por IP).
