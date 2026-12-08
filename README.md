<p align="center">
  <img src="assets/EventixLogo.png" alt="EvenTix" width="360" />
</p>

# EvenTix

**Sistema de gestión de eventos, ticketing y billetera cashless.** Proyecto de Sistemas II, Univalle (II-2026).

EvenTix cubre el ciclo completo de un evento de uno o varios días:
- solicitud y publicación por parte de los organizadores;
- venta de entradas por fecha y categoría, con verificación del comprobante de pago QR;
- entrega de QR digital o manilla física;
- control de acceso con foto en el primer ingreso;
- recarga de saldo, cobro sin efectivo en los puntos de venta del evento y devolución del saldo sobrante;
- reportes por rol.

| | |
|---|---|
| **Aplicación (demo)** | https://eventix-app-beta.vercel.app |
| **API** | https://eventix-api-o3z4.onrender.com/api |
| **Manuales** | [Manual técnico](manuales/Manual_Tecnico_EvenTix.pdf) · [Manual de usuario](manuales/Manual_Usuario_EvenTix.pdf) · [Manual técnico (plantilla Univalle)](manuales/Manual_Tecnico_Plantilla_Univalle.pdf) |

> La API está en el plan gratuito de Render, que la suspende tras unos 15 minutos sin uso. La primera visita puede tardar cerca de 1 minuto.

---

## Contenido
1. [Funcionalidades por rol](#funcionalidades-por-rol)
2. [Arquitectura](#arquitectura)
3. [Tecnologías](#tecnologías)
4. [Estructura del repositorio](#estructura-del-repositorio)
5. [Credenciales de prueba](#credenciales-de-prueba)
6. [Ejecución con Docker (recomendado)](#ejecución-con-docker-recomendado)
7. [Ejecución local sin Docker](#ejecución-local-sin-docker)
8. [Variables de entorno](#variables-de-entorno)
9. [Base de datos](#base-de-datos)
10. [Despliegue en la nube](#despliegue-en-la-nube)
11. [Pruebas](#pruebas)
12. [Equipo](#equipo)

---

## Funcionalidades por rol

| Rol | Qué puede hacer |
|---|---|
| **Administrador** | Usuarios e invitaciones de personal, revisión de solicitudes, creación y publicación de eventos, categorías de entrada, aprobación de compras, personal por evento, reembolsos, retiros de ganancias, finalización de eventos y reportes globales |
| **Organizador** | Solicita eventos y ve el dashboard, las ventas y las incidencias de sus eventos |
| **Cliente** | Compra entradas (máx. 6 por compra, por día en eventos multidía), sube el comprobante, ve su QR, asigna o transfiere entradas, pide reembolsos y consulta su saldo y movimientos |
| **Encargado de acceso** | Escanea QR o manillas en la puerta, toma la foto del primer ingreso, registra salidas y reingresos y entrega manillas |
| **Recargador** | Recarga saldo en efectivo al cliente (por su QR o manilla) |
| **Jefe de negocio** | Gestiona su negocio, productos y ayudantes, pide participar en eventos, ve ventas y solicita el retiro de sus ganancias |
| **Ayudante** | Cobra en el punto de venta (POS) con el QR o la manilla del cliente |
| **Devoluciones** | Devuelve el saldo sobrante verificando la foto del primer ingreso y paga los retiros de ganancias |

Reglas clave:
- Login obligatorio para comprar.
- Una billetera por usuario, con saldo y trazabilidad por evento.
- Tipos de acceso: QR digital, manilla o ambos.
- Foto obligatoria en el primer ingreso; se muestra en cada reingreso y en la devolución de saldo.

## Arquitectura

<p align="center">
  <img src="assets/arquitectura.png" alt="Diagrama de arquitectura de EvenTix" width="900" />
</p>

- **Cliente-servidor en tres niveles:** una SPA en React consume una API REST en NestJS sobre MySQL. Se comunican por HTTPS con JSON y token JWT (`Authorization: Bearer`).
- **Backend como monolito modular:** 20 módulos de NestJS, uno por dominio, cada uno con controlador, servicio y acceso a datos mediante `PrismaService`.
- **Flujo de cada petición:** helmet y CORS → límite de peticiones (Throttler) → `JwtAuthGuard` → `RolesGuard` (`@Roles`) → `ValidationPipe` (DTO) → controlador → servicio → Prisma.
- **Servicios externos:** Cloudinary (comprobantes, fotos, mapas) y Gmail SMTP (correos con cola de reintentos).

## Tecnologías

| Capa | Tecnología |
|---|---|
| Frontend | React 19, React Router 7, Vite 8, Tailwind CSS 4, Axios, lector QR (`@yudiel/react-qr-scanner`, jsQR) |
| Backend | NestJS 11 (TypeScript), Passport JWT, class-validator, helmet, @nestjs/throttler, ExcelJS, qrcode |
| Base de datos | MySQL 8 (Aiven Cloud, TLS) con Prisma ORM 6 |
| Servicios | Cloudinary, Gmail SMTP (Nodemailer) |
| Infraestructura | Docker y Docker Compose, Vercel (frontend), Render (API), GitHub Actions (CI) |

## Estructura del repositorio

```
├── assets/              Logo, imágenes de marca y diagrama de arquitectura
├── backend/             API REST (NestJS + Prisma)
│   ├── prisma/          schema.prisma (fuente de verdad del modelo de datos)
│   ├── src/common/      guards, validación, almacenamiento (Cloudinary), correo, seguridad (HMAC)
│   ├── src/modules/     un módulo por dominio: auth, events, compras, acceso, recargas, pos, …
│   └── Dockerfile
├── frontend/            SPA (React + Vite + Tailwind)
│   ├── src/modules/     public, auth, compras, entradas, billetera, supervisor, recargas, pos, …
│   ├── vercel.json      reescritura de rutas para la SPA en Vercel
│   ├── nginx.conf       servidor de la imagen Docker
│   └── Dockerfile
├── database/            schema.sql, seed.sql y diagrama entidad-relación (der.png / der.svg)
├── tests/               pruebas unitarias, de frontend, de integración y E2E
├── manuales/            Manual técnico, manual de usuario (DOCX y PDF) y copia de este README
├── docker-compose.yml   base de datos + API + frontend + Adminer
└── render.yaml          configuración del backend en Render
```

## Credenciales de prueba

Son cuentas de demostración con datos de ejemplo. Existen en la demo en línea y en `database/seed.sql`. **Contraseña de todas: `Eventix2026`**.

| Rol | Correo |
|---|---|
| Administrador | `admin@demo.eventix.test` |
| Organizador | `andrea.rojas@demo.eventix.test` · `luis.mendoza@demo.eventix.test` |
| Cliente | `ana.quispe@demo.eventix.test` · `carla.fernandez@demo.eventix.test` · `gabriela.torres@demo.eventix.test` (sin compras) |
| Encargado de acceso | `carlos.vargas@demo.eventix.test` |
| Recargador | `monica.salazar@demo.eventix.test` |
| Jefe de negocio | `rosa.flores@demo.eventix.test` |
| Ayudante (POS) | `kevin.rios@demo.eventix.test` |
| Devoluciones | `jorge.medina@demo.eventix.test` |

Los datos de ejemplo incluyen:
- **Festival Andino de Música 2026**, multidía, con QR y manilla.
- **Feria Gastronómica**, solo QR.
- **Noche de Rock**, con manilla.
- **Concierto Sinfónico de Navidad**.
- **Encuentro de Emprendedores**, ya finalizado.
- Compras pendientes, accesos con foto, saldos, ventas, un reembolso solicitado y una solicitud de evento pendiente.

> Los correos `@demo.eventix.test` no reciben mensajes. Para probar la recuperación de contraseña, registra una cuenta con un correo real.

## Ejecución con Docker (recomendado)

Requisitos: Docker Desktop (en Windows, con WSL 2) o Docker Engine con Docker Compose v2.

```bash
# 1. Variables del backend (JWT, Cloudinary, correo y claves HMAC)
cp backend/.env.example backend/.env

# 2. Construir y levantar los 4 contenedores
docker compose up --build -d

# 3. Estado: db y backend deben aparecer como "healthy"
docker compose ps
```

| Servicio | URL | Acceso |
|---|---|---|
| Aplicación | http://localhost:8080 | cuentas de la tabla anterior |
| API | http://localhost:3000/api (estado: `/api/health`) | token JWT |
| MySQL | `localhost:3308` | `root` / `eventix_root` |
| Adminer | http://localhost:8081 | servidor `db`, usuario `root`, contraseña `eventix_root` |

- La primera vez, MySQL crea la base `eventix` y carga `database/schema.sql` y `database/seed.sql`.
- Los contenedores se detienen con `docker compose down`.
- Para borrar los datos y volver a cargarlos desde cero: `docker compose down -v` y luego `docker compose up -d`.
- La contraseña de MySQL se cambia con la variable `DB_ROOT_PASSWORD`.

## Ejecución local sin Docker

Requisitos: Node.js 22 LTS y Git.

```bash
# Backend: API en http://localhost:3000/api
cd backend
cp .env.example .env        # completar los valores (ver la sección siguiente)
npm install                 # también ejecuta prisma generate
npm run start:dev

# Frontend: http://localhost:5173
cd frontend
cp .env.example .env
npm install
npm run dev                 # npm run dev:movil sirve por HTTPS para usar la cámara desde un celular en la misma red
```

Para la base compartida en Aiven, copia el certificado CA de Aiven en `backend/prisma/ca.pem`. Para usar una base propia, crea una base MySQL 8 llamada `eventix`, ejecuta `database/schema.sql` y luego `database/seed.sql`, y cambia `DATABASE_URL`. Más detalles en [`backend/README.md`](backend/README.md).

## Variables de entorno

| Variable | Uso |
|---|---|
| `DATABASE_URL` | Conexión MySQL. En Aiven: `...?sslaccept=strict&sslcert=./ca.pem` |
| `JWT_SECRET`, `JWT_EXPIRES_IN` | Firma de los tokens (mínimo 32 caracteres) y su duración (`1d`) |
| `PORT`, `APP_TIMEZONE` | Puerto de la API y zona horaria (`America/La_Paz`) |
| `FRONTEND_URL`, `CORS_ORIGINS` | URL del frontend (enlaces de los correos) y orígenes permitidos por CORS |
| `TRUST_PROXY` | `true` detrás de un proxy (Render), para limitar peticiones por la IP real |
| `CLOUDINARY_*` | Almacenamiento de imágenes y PDF |
| `MAIL_*` | Correo saliente (Gmail con contraseña de aplicación) |
| `IDENTITY_HMAC_*`, `SUFFIX_HMAC_*` | Claves de las huellas del documento de identidad (nunca en el frontend) |
| `VITE_API_URL` (frontend) | URL base de la API; se fija al compilar |

Las plantillas completas están en `backend/.env.example` y `frontend/.env.example`. Los archivos `.env` y `ca.pem` **nunca** se suben al repositorio.

## Base de datos

- **Modelo:** `backend/prisma/schema.prisma`, con 47 tablas y 92 llaves foráneas.
- **Diagrama entidad-relación:** [`database/der.svg`](database/der.svg) / [`database/der.png`](database/der.png).
- **Estructura:** [`database/schema.sql`](database/schema.sql), generado con `prisma migrate diff --from-empty`.
- **Datos de ejemplo:** [`database/seed.sql`](database/seed.sql), con el catálogo de temáticas y la demo descrita arriba. Las fechas de los eventos son fijas, del 28/11 al 20/12/2026.

## Despliegue en la nube

| Componente | Proveedor | Configuración |
|---|---|---|
| Frontend | Vercel | Carpeta `frontend`; `VITE_API_URL` apunta a la API; `vercel.json` redirige las rutas de la SPA a `index.html` |
| API | Render (Web Service, Node 22) | Carpeta `backend`; build `npm ci && npm run build`; start `node dist/main.js`; `ca.pem` como Secret File (`sslcert=/etc/secrets/ca.pem`); ver `render.yaml` |
| Base de datos | Aiven for MySQL 8 | Conexión TLS con certificado CA |
| Archivos y correo | Cloudinary · Gmail SMTP | Mismas credenciales que en local |

El paso a paso está en la sección 12 del [manual técnico](manuales/Manual_Tecnico_EvenTix.pdf).

## Pruebas

```bash
cd tests
npm ci
npm run test:unit          # unitarias (Jest)
npm run test:frontend      # componentes del frontend (Vitest)
npm run test:integracion   # API contra una base de prueba
```

- **Integración continua:** [GitHub Actions](https://github.com/CB-PROYECTO-SISTEMAS-2026/PR2A-GESTION-INGRESOS-BBUITRAGO/actions/workflows/ci-cd.yml) compila la API y la web, ejecuta las pruebas unitarias, de integración y de navegador en los cambios de las ramas del equipo y en los PR a `main`. Cada ejecución crea su propia base MySQL y adjunta el informe de Playwright al terminar.

### Despliegue continuo desde GitHub

Una vez habilitado, un push a `main` despliega el commit validado por CI. El workflow compila la web con la configuración de producción de Vercel, publica la API en Render y comprueba `/api/health` antes de publicar y verificar la web. También se puede ejecutar manualmente desde **Actions → CI/CD Eventix → Run workflow**, seleccionando `main`.

1. En **Settings → Environments**, creá el entorno `production` y restringilo a `main`. Añadí los secretos `RENDER_API_KEY` con permiso para ejecutar y consultar despliegues, y `VERCEL_TOKEN` con acceso al proyecto web.
2. En ese entorno, añadí las variables `RENDER_SERVICE_ID`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, `EVENTIX_API_URL` (incluye `/api`) y `EVENTIX_WEB_URL`. El proyecto en Vercel usa `frontend` como directorio raíz y necesita `VITE_API_URL` configurada en producción. La API conserva las variables y el certificado de Aiven en Render.
3. Desactivá **Auto-Deploy** en Render y los despliegues de Git para `main` en Vercel para que el workflow controle la publicación. Si Render está gestionado por un Blueprint, configurá `autoDeployTrigger: 'off'` en el Blueprint del servicio.
4. En **Settings → Secrets and variables → Actions → Variables** del repositorio, creá `EVENTIX_DEPLOY_ENABLED` con valor `true`. Ejecutá el workflow una vez en `main` y revisá el resultado de **Despliegue a producción**.
- **QA final (29/11/2026):** 381 casos ejecutados en 8 fases, que cubren los 8 roles y una matriz de permisos de 123 endpoints. Se encontraron 10 hallazgos y se corrigieron 9.

## Equipo

| Integrante | Rol | Rama |
|---|---|---|
| Espinoza Angulo, Gabriel Marcelo | Desarrollador | `Espinoza` |
| Prudencio Miranda, Julio Cesar | Encargado de QA | `Prudencio` |
| Rocabado Pena, Jhosep Dilan | Desarrollador | `Rocabado` |
| Torquato Salazar, Diego | Desarrollador | `Torquato` |

Docente: Benjamín H. Buitrago Conde.
