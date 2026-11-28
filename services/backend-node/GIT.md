# GIT.md — Flujo de trabajo y control de versiones

Este documento define las reglas de Git para el agente de IA. Mi responsabilidad en este proyecto es exclusivamente el **backend** (`services/backend-node/`).

## 1. Alcance y carpetas
- **Mi área de trabajo:** `services/backend-node/` (ruta local: `C:\Competencia\cepal-ai\services\backend-node`).
- **Prohibido tocar:** carpetas o archivos fuera de `services/backend-node/` (frontend, servicio de IA/escáner, móvil, etc.), salvo instrucción explícita mía.
- **Archivos sensibles o locales:** nunca subas secretos, `.env` con credenciales reales, claves, tokens, bases de datos locales ni archivos temporales.

## 2. Ramas (jerarquía `production` -> `backend` -> `feat/backend-<épica>`)
- La jerarquía oficial de ramas es: **`production` -> `backend` -> `feat/backend-<épica>`** (y `fix/backend-<detalle>`).
- Mi rama principal de trabajo es **`backend`** (creada a partir de **`production`**).
- **Para cada épica o funcionalidad nueva:** crea una rama nueva **a partir de `backend`**, usando un nombre claro y descriptivo:
  - `feat/backend-ep01-auth-zonas`
  - `feat/backend-ep02-zonas-cultivo`
  - `feat/backend-ep03-riegos`
  - `feat/backend-ep04-historial-fitosanitario`
  - `feat/backend-ep05-sync-offline`
  - `fix/backend-<detalle>`
- **No trabajes directamente sobre `main`, `production` ni `develop`** ni sobre ramas de otros compañeros.
- Cuando una épica o funcionalidad esté lista y probada, sube los cambios a su rama correspondiente (o haz merge hacia `backend` según te indique) y **detente para que yo revise antes de integrar hacia `production` o ramas compartidas**.

## 3. Regla obligatoria antes de subir cambios (`git pull`)
- **Siempre**, antes de hacer `git push` o integrar cambios, ejecuta `git pull` de la rama correspondiente para traer novedades y evitar sobrescribir trabajo.
- Si hay conflictos o dudas sobre qué conservar, **no los resuelvas a ciegas**: avísame e indica qué archivos tienen conflicto.

## 4. Commits y buenas prácticas
- Haz commits pequeños, claros y enfocados (ej. `feat(auth): agregar endpoint de login con JWT`).
- Revisa `git status` y `git diff` antes de confirmar cambios.
- **Pregunta antes de** ejecutar acciones destructivas o que reescriban historial (`git reset --hard`, `git push --force`, borrar ramas o hacer merge hacia ramas compartidas).