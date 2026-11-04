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

La CI prueba `pg_dump`/ `pg_restore` lógico y snapshots de estado cada 50 comandos. Este bundle todavía **no configura** backup remoto cifrado, archivado WAL/PITR, rotación off-site, RPO/RTO, restauración de región ni HA. Antes de tráfico real, conectar un destino de backup independiente, programar backups y pruebas de restauración, definir RPO/RTO y monitorizar la expiración de certificados.

## Alcance y limitaciones

- El workflow `Phase 5 deployment configuration validation` valida `docker compose config` y construye las imágenes API/web; no crea el VPS, DNS, firewall, secretos ni certificado real.
- No se ha ejecutado un despliegue público ni una prueba de penetración.
- Los datos de contenido históricos continúan marcados según su confianza; la importación no garantiza paridad de versión.
- La configuración de un solo host con PostgreSQL local no ofrece alta disponibilidad.
