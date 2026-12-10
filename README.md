# Infraestructura local

Requisito: los repos `b2b-auth`, `b2b-cct`, `b2b-pim`, `b2b-bff`, `b2b-oms` y `app-web` junto a `infra/`.

    cp .env.example .env      # completar las contraseñas
    ../b2b-auth/dev-keys.sh   # clave de firma, una sola vez

## Modo desarrollo: solo la base en Docker

    docker compose up -d

Cada servicio se arranca desde su carpeta (`./mvnw spring-boot:run`, `pnpm dev`).
La web queda en http://localhost:5173.

## Modo completo: todo en Docker

    docker compose --profile app up -d --build --wait
    docker compose --profile app logs -f
    docker compose --profile app down

Cada contenedor tiene un límite de memoria (`mem_limit`) y las JVM usan poco heap, para que todo quepa en un
servidor de 4 GB. Si un servicio se reinicia por falta de memoria, sube su límite en `docker-compose.yml`.

La web queda en http://localhost:8088. Solo ella publica un puerto; `bff`, `auth`, `pim`, `oms` y `cct` quedan en la red interna.
Si tu usuario no es el 1000, define `APP_UID` y `APP_GID` en `.env`.

Base `colima`, con un usuario y un esquema por servicio: `bff`, `pim`, `oms`, `auth` y `cct`.
En una base creada antes de `b2b-auth` o `b2b-cct`, `make infra-up` o `make run-all` (desde la raíz) crean
sus usuarios y esquemas sin borrar datos.

En modo desarrollo, `b2b-auth` debe estar corriendo (`make run` en su carpeta): sin él no hay login
ni llamadas entre servicios.

`b2b-storage` (SeaweedFS, API S3 en el puerto 8333) arranca junto con la base y crea el bucket
`colima-public`. En `.env` completa `PIM_STORAGE_SECRET_KEY` (por ejemplo, con `openssl rand -hex 24`).
En modo desarrollo, para cargar las imágenes demo arranca `pim` con `PIM_STORAGE_SEED_DEMO=true`.
`docker compose down -v` también borra los archivos.

`b2b-kafka` (Kafka 4.2.2 en modo KRaft, `localhost:9092`; entre contenedores `b2b-kafka:19092`) crea los topics
`oms.order-commands`, `oms.order-replies`, `oms.order-events` y los `.dlt` de comandos y eventos. Si agregas un
topic, recrea el contenedor (`make stop-all` y `make run-all`). Para ver mensajes: `make kafka-ui` desde la raíz,
en http://localhost:8090.

El script `db/init.sh` solo corre con el volumen vacío. Para recrear la base,
`docker compose down -v` (**borra todos los datos**).

## Servidor (VPS)

1. Clona los repos `infra`, `b2b-auth`, `b2b-cct`, `b2b-pim`, `b2b-bff`, `b2b-oms` y `app-web` en la misma carpeta.
2. En `infra/`: `cp .env.example .env` y completa todo con valores aleatorios (`openssl rand -hex 24`).
   Define `DOMAIN` con tu dominio (su registro DNS debe apuntar a la IP del servidor) y, si tu usuario no es el 1000,
   `APP_UID` y `APP_GID` con `id -u` e `id -g`.
3. `../b2b-auth/dev-keys.sh` crea la clave de firma, una sola vez. Respáldala: sin ella los tokens dejan de ser válidos.
4. `docker compose --profile app --profile edge up -d --build --wait`. Caddy pide el certificado solo; abre los puertos 80 y 443.
   Con 4 GB de RAM, agrega 2 GB de swap antes de compilar.
5. Respaldo de la base: `scripts/backup-db.sh` (guarda 14 copias en `backups/`); prográmalo con cron.
6. Para actualizar un servicio: `git pull` en su repo y `docker compose --profile app up -d --build <servicio>`.
   Si recreas `b2b-bff`, reinicia también la web: `docker compose restart app-web`.

Antes de abrirlo al público: cambia o elimina las cuentas demo (clave conocida) y quita `PIM_STORAGE_SEED_DEMO`
del servicio `b2b-pim` si no quieres las imágenes demo.
