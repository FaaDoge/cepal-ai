# Plan Técnico 001-auth-y-zonas — Autenticación, Seguridad y Gestión de Zonas de Cultivo

- **Especificación asociada:** `specs/001-auth-y-zonas/spec.md`
- **Cobertura:** Épica 1 (PB-01, PB-02, PB-03, PB-05 / HU-01 a HU-04) y Épica 2 (PB-06, PB-07, PB-10 / HU-05 a HU-07)
- **Rama Git sugerida:** `feat/backend-ep01-auth` (y `feat/backend-ep02-zonas-cultivo` o unificada según hito)

---

## 1. Arquitectura, Archivos y Responsabilidades

Siguiendo el principio de separación de responsabilidades (`docs/constitution.md`), se divide la implementación en capas desacopladas dentro de `services/backend-node/`:

| Archivo / Ruta | Responsabilidad |
|---|---|
| `prisma/schema.prisma` | Definición declarativa de modelos `User`, `Zone` (Cuartel) y `Lot` (Lote), claves únicas e índices compuestos (`[userId, clientId]`, `[userId, name]`). |
| `src/config/env.ts` | Validación con Zod de variables de entorno (`DATABASE_URL`, `JWT_SECRET`, `JWT_EXPIRES_IN` default `"14d"`, `PORT`). |
| `src/config/logger.ts` | Configuración de Pino con redacción automática de campos sensibles (`password`, `authorization`, `token`). |
| `src/config/swagger.ts` | Configuración base de OpenAPI 3.0 para documentar rutas `/api/v1/auth` y `/api/v1/zones`. |
| `src/domain/auth.rules.ts` | **Funciones puras** de dominio: normalización de email, validación de políticas de credenciales y construcción de claims de sesión. |
| `src/domain/zone.rules.ts` | **Funciones puras** de dominio: normalización de nombres de cuartel/lote, generación de lote por defecto si no se proveen lotes, y detección de colisiones de nombres. |
| `src/schemas/auth.schema.ts` | Esquemas Zod (`registerSchema`, `loginSchema`) con mensajes de error en español. |
| `src/schemas/zone.schema.ts` | Esquemas Zod (`createZoneSchema`, `createLotSchema`, `zoneIdParamSchema`) con validación de UUID en `clientId`. |
| `src/middlewares/auth.middleware.ts` | Extracción y verificación del Bearer JWT; inyección de `req.user = { id, email }`; respuesta `401` en español si falla. |
| `src/middlewares/error.middleware.ts` | Manejador centralizado de errores (ZodError -> `400`, DomainError -> `400/404/409`, Unauthorized -> `401`). |
| `src/services/auth.service.ts` | Orquestación de registro (hash con bcrypt + auto-login JWT), login y logout stateless. |
| `src/services/zone.service.ts` | Creación idempotente por `clientId`, creación automática de lote por defecto, listado y detalle filtrado estrictamente por `userId`. |
| `src/controllers/auth.controller.ts` | Adaptador HTTP para `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `POST /api/v1/auth/logout`. |
| `src/controllers/zone.controller.ts` | Adaptador HTTP para `POST /api/v1/zones`, `GET /api/v1/zones`, `GET /api/v1/zones/:id`, `POST /api/v1/zones/:id/lots`. |
| `src/routes/auth.routes.ts` y `zone.routes.ts` | Declaración de endpoints, middlewares de validación Zod y anotaciones OpenAPI. |
| `tests/unit/auth.rules.test.ts` | Pruebas unitarias rápidas de funciones puras de autenticación. |
| `tests/unit/zone.rules.test.ts` | Pruebas unitarias rápidas de funciones puras de zonas y lotes. |
| `tests/integration/auth.test.ts` | Pruebas Supertest de registro, login, logout y rechazos `400/401/409`. |
| `tests/integration/zones.test.ts` | Pruebas Supertest de alta de zonas, lote por defecto, idempotencia `clientId` y aislamiento multi-agricultor (`404` ante acceso cruzado). |

---

## 2. Modelo de Datos (Prisma) y Contratos HTTP

### Entidades en `schema.prisma`
- **`User`**: `id` (UUID PK), `email` (String Unique), `name` (String?), `passwordHash` (String), `createdAt`, `updatedAt`.
- **`Zone`**: `id` (UUID PK), `clientId` (UUID), `userId` (UUID FK -> User), `name` (String), `variety` (String?), `sector` (String?), `surfaceHa` (Float?), `isActive` (Boolean default true), `createdAt`, `updatedAt`.
  - Restricciones únicas: `@@unique([userId, clientId])`, `@@unique([userId, name])`.
- **`Lot`**: `id` (UUID PK), `clientId` (UUID), `zoneId` (UUID FK -> Zone), `userId` (UUID FK -> User), `name` (String), `isActive` (Boolean default true), `createdAt`, `updatedAt`.
  - Restricciones únicas: `@@unique([userId, clientId])`, `@@unique([zoneId, name])`.

### Endpoints REST (`/api/v1`)
1. `POST /api/v1/auth/register` -> `201 Created` `{ token, user: { id, email, name } }` | `400` | `409`.
2. `POST /api/v1/auth/login` -> `200 OK` `{ token, user: { id, email, name } }` | `400` | `401`.
3. `POST /api/v1/auth/logout` (Auth) -> `200 OK` `{ message: "Sesión finalizada correctamente" }`.
4. `POST /api/v1/zones` (Auth) -> `201 Created` (o `200 OK` si fue hit idempotente por `clientId`) retornando la zona con su array `lots`.
5. `GET /api/v1/zones` (Auth) -> `200 OK` lista de zonas del agricultor autenticado con sus `lots`.
6. `GET /api/v1/zones/:id` (Auth) -> `200 OK` detalle de zona y lotes | `404` si no existe o pertenece a otro agricultor.
7. `POST /api/v1/zones/:id/lots` (Auth) -> `201 Created` / `200 OK` alta idempotente de lote adicional en una zona propia | `404` si la zona es ajena.

---

## 3. Funciones Puras y Lógica de Dominio

Para garantizar testabilidad unitaria sin base de datos:
1. `normalizeEmail(rawEmail: string): string` — Recorta espacios y convierte a minúsculas (`RF-01`).
2. `normalizeZoneName(rawName: string): string` — Recorta espacios laterales y colapsa espacios múltiples internos (`"  Cuartel   Norte "` -> `"Cuartel Norte"`).
3. `ensureDefaultLots(zoneInput: CreateZoneDTO): LotDraft[]` — Si `zoneInput.lots` viene vacío o indefinido, genera automáticamente un lote por defecto `{ name: "Lote 1", clientId: deriveDeterministicUuid(zoneInput.clientId, "default-lot-1") }` para garantizar que todo cuartel tenga al menos un lote operativo asociable (`RF-11`, `RF-16`).
4. `isSameNameConflict(existingNames: string[], candidateName: string): boolean` — Compara nombres normalizados insensibles a mayúsculas/minúsculas dentro del mismo agricultor (`RF-13`).

---

## 4. Algoritmos en Pseudocódigo

### Algoritmo 1: Registro y Auto-Login (`RF-01`, `RF-02`, `RF-03`)
```text
FUNCIÓN registerFarmer(input):
  emailNorm = normalizeEmail(input.email)
  existente = UserRepository.findByEmail(emailNorm)
  SI existente != NULO ENTONCES
    LANZAR ConflictError("El correo electrónico ya se encuentra registrado")
  FIN SI

  passwordHash = Bcrypt.hash(input.password, saltRounds = 10)
  user = UserRepository.create({
    email: emailNorm,
    name: input.name?.trim(),
    passwordHash: passwordHash
  })

  token = Jwt.sign({ sub: user.id, email: user.email }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN })
  RETORNAR { token, user: { id: user.id, email: user.email, name: user.name } }
FIN FUNCIÓN
```

### Algoritmo 2: Creación Idempotente de Zona con Lote por Defecto (`RF-10` a `RF-13`)
```text
FUNCIÓN createZoneIdempotent(userId, payload):
  // 1. Verificar idempotencia por clientId dentro del tenant (userId)
  existingByClient = ZoneRepository.findByUserAndClientId(userId, payload.clientId)
  SI existingByClient != NULO ENTONCES
    RETORNAR { zone: existingByClient, isIdempotentHit: VERDADERO }
  FIN SI

  // 2. Normalizar nombre y verificar unicidad por agricultor
  cleanName = normalizeZoneName(payload.name)
  existingByName = ZoneRepository.findByUserAndNameCaseInsensitive(userId, cleanName)
  SI existingByName != NULO ENTONCES
    LANZAR ConflictError("Ya tienes una zona o cuartel registrado con ese nombre")
  FIN SI

  // 3. Preparar lotes (si no envía lotes, generar Lote 1 por defecto con UUID determinístico o provisto)
  lotsToCreate = ensureDefaultLots(payload)

  // 4. Persistir transaccionalmente Zona + Lotes asociados al userId
  createdZone = DB.transaction(() => {
    zone = ZoneRepository.create({
      userId,
      clientId: payload.clientId,
      name: cleanName,
      variety: payload.variety,
      sector: payload.sector,
      surfaceHa: payload.surfaceHa,
      lots: lotsToCreate
    })
    RETORNAR zone
  })

  RETORNAR { zone: createdZone, isIdempotentHit: FALSO }
FIN FUNCIÓN
```

### Algoritmo 3: Consulta Aislada por Propietario (`RF-09`, `RF-15`)
```text
FUNCIÓN getZoneByIdForFarmer(userId, zoneId):
  zone = ZoneRepository.findFirst({ where: { id: zoneId, userId: userId }, include: { lots: true } })
  SI zone == NULO ENTONCES
    // Responde 404 tanto si no existe como si pertenece a otro agricultor
    LANZAR NotFoundError("La zona o cuartel solicitado no fue encontrado")
  FIN SI
  RETORNAR zone
FIN FUNCIÓN
```

---

## 5. Decisiones Técnicas y Alternativas Descartadas

1. **JWT Stateless de vigencia prolongada (14 días por defecto, configurable 7-30d) vs. Sesiones en BD con Refresh Token rotativo:**
   - *Decisión:* JWT Stateless firmado con expiración configurable (`JWT_EXPIRES_IN=14d`).
   - *Alternativa descartada:* Refresh tokens de corta vida con rotación en servidor y lista negra en Redis/Postgres.
   - *Justificación:* En zonas rurales sin señal durante varios días, un token de 15 minutos que requiere rotación online bloquearía la app en campo. El token prolongado cumple el MVP sin infraestructura adicional.
2. **Idempotencia por índice compuesto `(userId, clientId)` vs. Verificación solo por nombre:**
   - *Decisión:* Exigir `clientId` (UUID v4 generado por cliente) y clave única `(userId, clientId)`.
   - *Alternativa descartada:* Usar solo el nombre del cuartel como clave de idempotencia.
   - *Justificación:* Permite distinguir entre un reintento de red del mismo registro offline (mismo `clientId` -> devuelve `200 OK` idempotente) y un error humano donde el usuario intenta crear dos cuarteles distintos con igual nombre (distinto `clientId`, mismo `name` -> devuelve `409 Conflict`).
3. **Generación automática de Lote por defecto ("Lote 1") con UUID determinístico vs. Permitir zonas sin lotes:**
   - *Decisión:* Si el alta de zona no incluye lotes, crear automáticamente un lote por defecto vinculado a la zona.
   - *Alternativa descartada:* Dejar `lotId` nullable en riegos y evaluaciones fitosanitarias.
   - *Justificación:* Simplifica el modelo relacional de las Épicas 3 y 4 (todo riego o diagnóstico apunta siempre a un `zoneId` y `lotId` válidos) sin obligar al agricultor a configurar lotes manualmente en el alta rápida.

---

## 6. Estrategia de Tests (Vitest + Supertest)

- **Tests Unitarios (`tests/unit/`):**
  - `auth.rules.test.ts`: Normalización de correos con mayúsculas/espacios, validación de longitud mínima de contraseña (8 caracteres).
  - `zone.rules.test.ts`: Normalización de nombres de cuartel, creación automática de lote por defecto con UUID determinístico a partir del `clientId` de la zona, detección de nombres duplicados.
- **Tests de Integración (`tests/integration/`):**
  - `auth.test.ts`:
    - Registro exitoso (`201`) devuelve JWT y datos del usuario sin `passwordHash`.
    - Registro con correo duplicado (`409`) y contraseña corta (`400`) devuelve errores en español.
    - Login exitoso (`200`), login con contraseña errónea (`401`), logout (`200`).
  - `zones.test.ts`:
    - Creación de zona sin lotes crea automáticamente `"Lote 1"` (`201`).
    - Reenvío del mismo `clientId` devuelve el mismo registro sin duplicar en BD (`200`).
    - Creación de otra zona con distinto `clientId` pero mismo nombre para el mismo agricultor devuelve `409`.
    -Dos agricultores distintos pueden crear `"Cuartel Norte"` cada uno en su cuenta (`201`).
    - Agricultor A intentando consultar `GET /api/v1/zones/:idDeAgricultorB` recibe `404` (`RF-09`).
