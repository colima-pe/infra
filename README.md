# Infraestructura local

Requisito: los repos `b2b-auth`, `b2b-pim`, `b2b-bff`, `b2b-oms` y `app-web` junto a `infra/`.

    cp .env.example .env      # completar las contraseñas
    ../b2b-bff/dev-keys.sh    # claves de desarrollo, una sola vez
    ../b2b-oms/dev-keys.sh
    ../b2b-auth/dev-keys.sh

## Modo desarrollo: solo la base en Docker

    docker compose up -d

Cada servicio se arranca desde su carpeta (`./mvnw spring-boot:run`, `pnpm dev`).
La web queda en http://localhost:5173.

## Modo completo: todo en Docker

    docker compose --profile app up -d --build --wait
    docker compose --profile app logs -f
    docker compose --profile app down

La web queda en http://localhost:8088. Solo ella publica un puerto; `bff`, `auth`, `pim` y `oms` quedan en la red interna.
Si tu usuario no es el 1000, define `APP_UID` y `APP_GID` en `.env`.

Base `colima`, con un usuario y un esquema por servicio: `bff`, `pim`, `oms` y `auth`.
En una base creada antes de `b2b-auth`, `make infra-up` o `make run-all` (desde la raíz) crean su usuario
y esquema sin borrar datos.

Para el login en modo desarrollo, `b2b-auth` debe estar corriendo (`make run` en su carpeta).

`b2b-storage` (SeaweedFS, API S3 en el puerto 8333) arranca junto con la base y crea el bucket
`colima-public`. En `.env` completa `PIM_STORAGE_SECRET_KEY` (por ejemplo, con `openssl rand -hex 24`).
En modo desarrollo, para cargar las imágenes demo arranca `pim` con `PIM_STORAGE_SEED_DEMO=true`.
`docker compose down -v` también borra los archivos.

`b2b-kafka` (Kafka 4.2.2 en modo KRaft, `localhost:9092`; entre contenedores `b2b-kafka:19092`) crea los topics
`oms.order-commands`, `oms.order-replies` y `oms.order-commands.dlt`. Para ver mensajes: `make kafka-ui` desde la raíz,
en http://localhost:8090.

El script `db/init.sh` solo corre con el volumen vacío. Para recrear la base,
`docker compose down -v` (**borra todos los datos**).
