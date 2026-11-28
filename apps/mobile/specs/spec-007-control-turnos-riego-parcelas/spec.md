# SPEC-007: Registro y Control de Turnos de Riego por Parcelas (HU-07)

- **ID de Historia de Usuario:** `HU-07`
- **Módulo:** `apps/mobile` (`ui/irrigation/`, `domain/irrigation/`, `controllers/irrigation_control_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-07):**
> **Como** encargado de parrales, **quiero** supervisar el estado general de riego, registrar nuevos turnos y controlar el inicio, pausa o configuración de riego por cuartel y lote, **para** llevar un control hídrico ordenado de mis parcelas.

### Contexto Operativo (Viticultura / Terreno)
El manejo hídrico en el parral está estrechamente ligado a la sanidad foliar (el exceso de humedad favorece *Mildiu* y *Botrytis*, mientras que el déficit hídrico en etapas fenológicas críticas afecta la producción). El encargado de parrales necesita en la cuarta pestaña (**Riego**) un panel de control claro, operable bajo el sol y sin conexión, donde pueda ver cuántas zonas están activas, la humedad promedio del suelo, cuándo inicia el próximo turno, registrar un **Nuevo Turno** y **Iniciar / Pausar** o **Configurar** el riego de cada cuartel y lote.

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Panel Superior de Estado General (`IrrigationOverviewHeader`)
Tarjeta superior destacada de alto contraste que resume el estado hídrico del viñedo:
1. **Contador de Zonas Activas:** Indicador numérico claro (ej. `2 / 5 Zonas Activas`).
2. **Indicador Gráfico de Humedad Promedio del Suelo:**
   - Medidor visual ligero (`CustomPainter` vectorial lineal o barra segmentada de alto contraste, cero gráficos pesados) mostrando el porcentaje promedio (ej. `64% Humedad Promedio · Nivel Óptimo`).
3. **Horario del Próximo Turno:**
   - Información clara del siguiente riego programado (ej. `Próximo turno: Hoy 18:30 · Cuartel Sur Lote 02`).
4. **Botón Destacado — *Nuevo Turno*:**
   - Botón de acción primaria (`minHeight: 48 dp`) con icono vectorial lineal (`+` / gota hídrica) que abre el formulario modal ligero para registrar un nuevo turno de riego por cuartel y lote.

### 2.2. Tarjetas por Zona y Parcela (`ParcelIrrigationCard`)
Listado estructurado (`ListView.builder`) de las parcelas/lotes del viñedo. Cada tarjeta muestra:
1. **Encabezado de Identificación:**
   - **Nombre del Cuartel y Variedad de Vid:** Ej. `Cuartel Norte · Cabernet Sauvignon` o `Parral Central · Moscatel de Alejandría`.
   - **Sector y Tipo de Riego:** Ej. `Lote 04 · Sector A · Riego por Goteo` (o `Surco / Microaspersión`).
2. **Etiqueta de Estado Actual (Semafórico de Alto Contraste):**
   - `Activo` (Verde intenso + icono vectorial de flujo activo).
   - `Programado` (Azul/Verde pizarra informativo + icono vectorial de reloj).
   - `En pausa` (Ámbar de advertencia + icono vectorial de pausa).
3. **Bloque de 3 Métricas Hídricas Clave:**
   - **Humedad:** Porcentaje actual del suelo en el lote (ej. `68%`).
   - **Lámina:** Milímetros o caudal aplicado/objetivo (ej. `14.5 mm`).
   - **Próxima ejecución:** Fecha/hora o tiempo restante del turno (ej. `En curso (resta 1h 20m)` o `Mañana 06:00`).

### 2.3. Controles por Lote (Acciones Directas en Cada Tarjeta)
En la parte inferior de cada tarjeta de parcela se ubican dos botones táctiles amplios (`minHeight: 48 dp`) con **iconos vectoriales lineales** (sin emojis):
1. **Botón *Iniciar / Pausar* el Turno:**
   - Si la parcela está `Activo`, muestra icono vectorial de **Pausa** y texto `"Pausar Riego"` (cambia el estado a `En pausa`).
   - Si la parcela está `En pausa` o `Programado`, muestra icono vectorial de **Play/Inicio** y texto `"Iniciar Turno"` (cambia el estado a `Activo` y actualiza instantáneamente el contador superior de zonas activas).
2. **Botón *Configurar* Parámetros de Riego:**
   - Icono vectorial lineal de ajustes/válvula y texto `"Configurar"`.
   - Abre un panel inferior ligero (*Bottom Sheet* sin blur) para ajustar la **Lámina objetivo (mm)**, **Duración del turno (min/horas)**, **Horario de próxima ejecución** y **Tipo de riego** de esa parcela específica.

---

## 3. Máquina de Estados de UI (`IrrigationControlState`)

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `IrrigationLoading` | Cargando estado local de parcelas y turnos programados. | Indicador lineal ligero. |
| `IrrigationDashboardReady` | Panel general y tarjetas de parcelas listos. | Muestra contador de zonas activas, gráfico de humedad promedio, horario del próximo turno, botón `Nuevo Turno` y listado de tarjetas con sus estados (`Activo`, `Programado`, `En pausa`). |
| `ParcelStateToggling` | El usuario pulsó `Iniciar` o `Pausar` en un lote. | Actualiza inmediatamente el estado del lote (`Activo` <-> `En pausa`), recalcula el contador de zonas activas en el panel superior y guarda el cambio en la cola local offline. |
| `NewShiftModalOpen` | El usuario pulsó el botón `Nuevo Turno`. | Despliega formulario ligero para elegir Cuartel/Lote, Variedad, Lámina (mm), Hora de inicio y Duración. |
| `ParcelConfigModalOpen` | El usuario pulsó `Configurar` en una tarjeta de lote. | Despliega formulario con los parámetros actuales de esa parcela para editar Lámina, Umbral de humedad y Próxima ejecución. |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Estado General y Parcelas de Riego (`IrrigationDashboardDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "IrrigationDashboardDto",
  "type": "object",
  "required": [
    "activeZonesCount",
    "totalZonesCount",
    "averageSoilMoisturePercent",
    "nextScheduledShiftLabel",
    "parcels"
  ],
  "properties": {
    "activeZonesCount": { "type": "integer", "minimum": 0, "example": 2 },
    "totalZonesCount": { "type": "integer", "minimum": 1, "example": 4 },
    "averageSoilMoisturePercent": { "type": "integer", "minimum": 0, "maximum": 100, "example": 64 },
    "nextScheduledShiftLabel": { "type": "string", "example": "Hoy 18:30 · Cuartel Sur (Lote 02)" },
    "parcels": {
      "type": "array",
      "items": {
        "type": "object",
        "required": [
          "parcelId",
          "blockName",
          "grapeVariety",
          "lotSector",
          "irrigationType",
          "status",
          "soilMoisturePercent",
          "waterDepthMm",
          "nextExecutionLabel"
        ],
        "properties": {
          "parcelId": { "type": "string", "example": "PAR-01" },
          "blockName": { "type": "string", "example": "Cuartel Norte" },
          "grapeVariety": { "type": "string", "example": "Cabernet Sauvignon" },
          "lotSector": { "type": "string", "example": "Lote 04 · Sector Alto" },
          "irrigationType": {
            "type": "string",
            "enum": ["goteo", "microaspersion", "surco_controlado"],
            "example": "goteo"
          },
          "status": {
            "type": "string",
            "enum": ["activo", "programado", "en_pausa"],
            "description": "Estado actual del turno en la parcela."
          },
          "soilMoisturePercent": { "type": "integer", "minimum": 0, "maximum": 100, "example": 68 },
          "waterDepthMm": { "type": "number", "minimum": 0, "example": 14.5 },
          "nextExecutionLabel": { "type": "string", "example": "En curso (resta 45 min)" }
        }
      }
    }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/irrigation/`:**
   - Entidades: `IrrigationOverview`, `ParcelIrrigationUnit`, `IrrigationShiftStatus` (`activo`, `programado`, `enPausa`), `IrrigationMethod`, `NewIrrigationShiftRequest`.
   - Interfaz: `IrrigationRepository` (`getDashboard()`, `toggleParcelStatus(String parcelId)`, `registerNewShift(NewIrrigationShiftRequest request)`, `updateParcelConfig(String parcelId, double waterDepthMm, String nextExecution)`).
2. **`data/irrigation/`:**
   - `MockIrrigationRepository`: Provee parcelas representativas de parrales y viñedos en estados `Activo`, `Programado` y `En pausa`, permitiendo probar en vivo el inicio/pausa de turnos, el registro de nuevos turnos y la reconfiguración de lámina hídrica 100% offline.
3. **`controllers/irrigation/`:**
   - `IrrigationControlController`: Orquesta la lista de parcelas, recalcula dinámicamente `activeZonesCount` y `averageSoilMoisturePercent` ante cada cambio y valida los formularios de `Nuevo Turno` y `Configurar`.
4. **`ui/irrigation/`:**
   - `IrrigationControlScreen`:
     - `IrrigationOverviewPanelWidget` (Contador de zonas activas, indicador gráfico vectorial de humedad promedio, próximo turno y botón `Nuevo Turno`).
     - `ParcelIrrigationCardWidget` (Cuartel/variedad, sector/tipo de riego, badge `Activo/Programado/En pausa`, métricas `Humedad`, `Lámina`, `Próxima ejecución`, y botones `Iniciar/Pausar` + `Configurar`).
     - `NewIrrigationShiftBottomSheet` & `ParcelConfigBottomSheet`.

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Gráfico de Humedad Ultraligero:** El indicador gráfico de humedad promedio del suelo se dibuja con un `CustomPainter` vectorial plano o barra de progreso de alto contraste sin animaciones continuas ni dependencias externas de charts.
- **Prevención de Toques Accidentales en Campo:** Los botones `Iniciar / Pausar` y `Configurar` de cada lote cuentan con separación clara (`>= 12 dp` entre botones) y área táctil mínima de `48 dp` de alto para evitar activar el lote equivocado al caminar por el parral.
- **Persistencia Offline-First:** Todo nuevo turno registrado o cambio de estado (`Activo` / `En pausa`) se guarda inmediatamente en el repositorio local con marca de sincronización pendiente cuando se opere sin señal.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Panel Superior General):** Muestra el contador de zonas activas, el indicador gráfico de humedad promedio del suelo, el horario del próximo turno y el botón destacado `Nuevo Turno`.
- [ ] **CA-02 (Tarjetas por Zona y Parcela):** Cada tarjeta visualiza el nombre del cuartel y variedad, sector y tipo de riego, estado actual (`Activo`, `Programado`, `En pausa`) y las tres métricas: `Humedad`, `Lámina` y `Próxima ejecución`.
- [ ] **CA-03 (Controles por Lote):** Cada tarjeta incluye botones con iconos vectoriales lineales para `Iniciar / Pausar` el turno y `Configurar` los parámetros de riego de la parcela.
- [ ] **CA-04 (Interactividad de Turnos):** Al pulsar `Iniciar / Pausar`, el estado de la tarjeta cambia entre `Activo` y `En pausa` actualizando el contador de zonas activas; el botón `Nuevo Turno` permite agregar un turno a la lista.
- [ ] **CA-05 (Widget & Unit Tests):** Pruebas en `test/ui/irrigation/irrigation_control_screen_test.dart` validando el cambio de estado `Activo <-> En pausa`, la actualización de parámetros en `Configurar` y la creación de un `Nuevo Turno`.
