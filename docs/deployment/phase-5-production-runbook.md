# Runbook de despliegue — Etapa 5.7

El repositorio incluye un despliegue de referencia con PostgreSQL 16, API Node.js, Caddy y HTTPS automático. Está preparado para un host Linux con Docker Engine y Docker Compose; no está desplegado en infraestructura real.

## Requisitos externos

- VPS/host Linux con Docker Engine y Docker Compose.
- Dominio público con registros DNS A/AAAA apuntando al host.
- Puertos TCP 80/443 y UDP 443 accesibles desde Internet para Caddy/ACME.
- Secretos fuertes y únicos.
- Volumen persistente y almacenamiento externo independiente para backups.

## Preparación

1. Clonar el repositorio en el host.
2. Copiar `.env.example` a `.env` y restringir permisos (`chmod 600 .env`).
3. Configurar `DOMAIN` con el FQDN real.
4. Generar valores aleatorios largos y URL-safe para `POSTGRES_PASSWORD` y `RC_API_TOKEN`. No reutilizar contraseñas ni subir `.env` a Git.
5. Verificar que el subnet Docker `172.30.0.0/24` no colisione con la red local. Si se modifica, actualizar `RC_TRUSTED_PROXY_IPS` con la IP exacta del servicio Caddy y la IP fija de Caddy en Compose.

## Arranque

```bash
docker compose config --quiet
docker compose up --build -d
docker compose ps
docker compose logs --tail=100 migrate api web
```

El servicio `migrate` aplica los esquemas de Etapas 2, 4 y 5 sobre PostgreSQL antes de iniciar la API. La API no publica un puerto del host; Caddy es el único servicio expuesto. Caddy termina TLS, sirve el cliente estático y reenvía `/auth/*`, `/v1/*`, `/health` y `/ready` a la API.

Observabilidad:
- La API expone `GET /metrics` en formato Prometheus, protegido por `Authorization: Bearer RC_API_TOKEN`.
- El endpoint no está publicado por Caddy; el scraper debe ejecutarse dentro de la red privada Docker y usar el secreto desde un gestor de secretos, nunca desde el navegador.
- Incluye contadores HTTP, histogramas de latencia, solicitudes en curso y uptime. Las etiquetas usan rutas normalizadas (sin IDs); las métricas viven en memoria y se reinician al reiniciar la API.
- Este endpoint no sustituye logs centralizados, alertas, trazas distribuidas ni almacenamiento histórico de métricas.

Comprobaciones:
- `https://DOMAIN/ready` debe devolver HTTP 200 y `database=ready`.
- `https://DOMAIN/beta.html` debe servir el cliente Beta.
- Revisar `docker compose logs api web` ante errores.
- No abrir el puerto 5432 ni el puerto 3000 a Internet.

## Seguridad

- `RC_COOKIE_SECURE=true` es obligatorio detrás de HTTPS.
- `RC_ALLOWED_ORIGINS` debe contener solo el origen HTTPS público.
- `RC_TRUSTED_PROXY_IPS` confía únicamente en la IP interna fija de Caddy; el proxy sobrescribe `X-Real-IP`.
- `RC_API_TOKEN` permanece solo en el entorno de servidor; nunca se incluye en JS, HTML ni variables públicas.
- No usar el ejemplo de secretos de `.env.example` en producción.
- El subnet fijo puede requerir ajuste en hosts con rangos privados existentes.

## Persistencia y recuperación

El volumen `postgres_data` persiste la base; `caddy_data` y `caddy_config` conservan certificados y configuración. Los volúmenes locales no son backups.

La CI prueba `pg_dump`/`pg_restore` lógico y snapshots de estado cada 50 comandos. Se agregó `database/ops/backup-encrypted-remote.sh`: genera un dump custom, lo cifra con age (clave pública `AGE_RECIPIENT`) y lo sube con rclone a `BACKUP_REMOTE`. No almacena la clave privada en el servidor ni en el repositorio. La CI verifica el roundtrip de cifrado/descifrado, pero no simula un proveedor remoto ni confirma credenciales, retención o restauración desde ese proveedor.

PITR / recuperación a un instante:
- `database/ops/pitr-smoke.sh` levanta dos contenedores PostgreSQL 16 aislados, habilita `wal_level=replica` y `archive_mode=on`, genera un base backup, archiva WAL y restaura con `recovery.signal` + `recovery_target_time`.
- La prueba inserta un registro antes del instante objetivo y otro después; exige que el restaurado contenga el primero y excluya el segundo. La CI ejecuta este smoke test usando Docker.
- Es una validación local del mecanismo de recuperación, no una política de backup de producción. El despliegue Compose aún no configura `archive_mode`, `archive_command`, destino WAL remoto ni `restore_command` de producción.
- Para PITR real se necesita un base backup periódico consistente y todos los segmentos WAL posteriores, almacenados fuera del host y protegidos/cifrados; la restauración debe ensayarse en un entorno aislado. Sin esos WAL no existe recuperación temporal garantizada.
- RPO/RTO no están medidos ni garantizados. La prueba no cubre pérdida del host, credenciales de proveedor, retención, corrupción del repositorio remoto ni recuperación regional.

Configuración operativa requerida antes de usarlo:
- Instalar `postgresql-client`, `age` y `rclone` en el host de backup.
- Guardar `AGE_RECIPIENT` como configuración no secreta y configurar las credenciales de rclone mediante un gestor de secretos o identidad de workload con permisos mínimos de escritura/lectura.
- Definir `DATABASE_URL` y `BACKUP_REMOTE` en el entorno protegido del job. Ejecutar `bash database/ops/backup-encrypted-remote.sh` mediante un scheduler externo. El script ahora ejecuta `rclone check` para comparar los dos objetos subidos antes de informar éxito.
- Conservar la identidad privada age fuera del servidor y probar periódicamente la restauración en una base aislada.
- Verificación de último backup remoto: configurar `AGE_IDENTITY_FILE` (ruta protegida a la identidad privada) y ejecutar `bash database/ops/verify-encrypted-remote.sh`. El script descarga el backup y manifiesto, valida SHA-256, descifra con age y comprueba que `pg_restore --list` puede leer el catálogo. Puede fijarse `BACKUP_TIMESTAMP`; si se omite, selecciona el backup timestamped más reciente. Esto no sustituye una restauración completa en una base de prueba.
- Retención remota: ejecutar primero `BACKUP_REMOTE=... RETENTION_DAYS=30 bash database/ops/backup-retention.sh` (modo dry-run). Revisar los candidatos. Para borrar, repetir con `RETENTION_APPLY=true`. Solo considera backups con manifiesto correspondiente; omite huérfanos. Los borrados son permanentes según el comportamiento del proveedor/rclone: confirmar versionado o política de recuperación del proveedor antes de habilitarlo en producción.
- Programar la verificación remota después de cada backup y la retención en una tarea separada. Enviar stdout/stderr y el código de salida a la monitorización externa; el repositorio aún no incluye un servicio de alertas.

Restauración manual: descargar el archivo `.dump.age` y su manifiesto con `rclone copyto`; validar el archivo con `sha256sum -c <archivo>.sha256`; descifrar con `age --decrypt --identity <identidad-privada> --output restore.dump <archivo>.dump.age`; restaurar con `pg_restore --exit-on-error --clean --if-exists --no-owner --no-acl --dbname "$RESTORE_DATABASE_URL" restore.dump`.

Esto no implementa todavía archivado WAL/PITR, rotación/retención remota, alertas por fallos, RPO/RTO verificados, restauración de región ni HA. No considerar los backups remotos operativos hasta configurar el destino real y ejecutar una restauración de extremo a extremo.

## Alcance y limitaciones

- El workflow `Phase 5 deployment configuration validation` valida `docker compose config` y construye las imágenes API/web; no crea el VPS, DNS, firewall, secretos ni certificado real.
- No se ha ejecutado un despliegue público ni una prueba de penetración.
- Los datos de contenido históricos continúan marcados según su confianza; la importación no garantiza paridad de versión.
- La configuración de un solo host con PostgreSQL local no ofrece alta disponibilidad.
