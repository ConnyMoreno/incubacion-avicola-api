# Incubación Avícola

Aplicación Android y API PHP para Render conectada a PostgreSQL en Neon.

## Despliegue de la API

Render debe usar el runtime **Docker**, con `Dockerfile` en la raíz del repositorio. El servicio incluye el endpoint de salud `/health.php`.
Para revisar la conexión con PostgreSQL y confirmar que existen las tablas que usa la API, abre `/diagnostico.php` en el dominio de Render.

La API usa PDO con el controlador `pdo_pgsql`; no se conecta a MySQL. Usa el esquema PostgreSQL existente de Neon: `incubadoras`, `sensores`, `historial_incubaciones`, `parametros_por_dia`, `configuracion_alertas`, `lecturas` y `alertas`; no necesita crear tablas adicionales.

Configura en Render una de estas opciones:

- `DATABASE_URL`: cadena de conexión completa de Neon (`postgresql://usuario:contraseña@host/base?sslmode=require`).
- O las variables separadas de Neon: `NEON_HOST`, `NEON_DATABASE`, `NEON_USER`, `NEON_PASSWORD` y `NEON_PORT` (normalmente `5432`). Si defines ambas opciones, se usa `DATABASE_URL` solo cuando comienza con `postgres://` o `postgresql://`.
- `API_TOKEN`: token privado generado en Render.
- `APP_TIMEZONE`: `America/Guayaquil`.

No guardes credenciales en el código ni en GitHub. `database.sql` es un script para MySQL/phpMyAdmin; no lo ejecutes en Neon.
## Aplicación Android

El módulo Android está en `app/`. Abre el repositorio desde Android Studio con JDK 17.

Para conectar la app, copia `app/src/main/assets/api-config.json.example` como `app/src/main/assets/api-config.json` y coloca en `api_token` el mismo valor configurado en Render como `API_TOKEN`. El archivo real está excluido por `.gitignore`; no lo subas a GitHub.

## Actualizar las etapas en Neon

Para configurar los siete intervalos consecutivos de días 1–21 y la banda de temperatura 36,2–38,2 °C, ejecuta `database/neon_etapas_1_21.sql` desde Neon Console. El script ajusta las filas existentes, inserta las etapas faltantes y activa `alertas_activas` y `notificacion_app` para la incubadora 1. La pantalla de etapas de Android muestra el calendario y la humedad que entrega la API.

La aplicación consulta el estado de la API cada 30 segundos mientras está abierta. Si la lectura sale de 36,2–38,2 °C, presenta una notificación del teléfono y un aviso dentro de la app cuando esos permisos y controles están habilitados. El botón **Reiniciar incubación** cierra el ciclo activo y crea otro desde el día 1.
