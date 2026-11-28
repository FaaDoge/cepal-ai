# PLAN-007: Plan Técnico de Implementación — Registro y Control de Turnos de Riego por Parcelas (HU-07)

- **Especificación Base:** `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-007`

| Código RF | Descripción del Requisito Funcional (derivado de HU-07 / SPEC-007) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-07.1** | Panel superior de estado general con **contador de zonas activas**, **indicador gráfico de humedad promedio del suelo**, **horario del próximo turno** (calculado respecto a `hoy`) y botón destacado **`Nuevo Turno`**. | `CA-01` |
| **RF-07.2** | Tarjetas por zona y parcela mostrando **nombre del cuartel y variedad**, **sector y tipo de riego**, **estado actual** (`Activo`, `Programado`, `En pausa`) y las 3 métricas: **Humedad**, **Lámina** y **Próxima ejecución**. | `CA-02` |
| **RF-07.3** | Controles por lote en cada tarjeta con iconos vectoriales lineales para **`Iniciar / Pausar`** el turno de riego y **`Configurar`** los parámetros de la parcela. | `CA-03`, `CA-04` |
| **RF-07.4** | Flujo interactivo para registrar un **`Nuevo Turno`** y para **`Configurar`** lámina/horario de un lote existente, recalculando de forma reactiva las métricas generales del panel superior y guardando localmente (Offline-First). | `CA-01`, `CA-04`, `CA-05` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/irrigation/parcel_irrigation_unit.dart` | Crear | Dominio | Entidades inmutables `ParcelIrrigationUnit`, `IrrigationOverview`, enum `IrrigationShiftStatus` (`activo`, `programado`, `en_pausa`) y `IrrigationMethod`. | `RF-07.1`, `RF-07.2` |
| `apps/mobile/lib/domain/irrigation/irrigation_pure_logic.dart` | Crear | Dominio | Funciones puras para recalcular zonas activas, humedad promedio del suelo, alternar `Iniciar/Pausar`, registrar un `Nuevo Turno` y resolver el próximo turno respecto a `"hoy"` como parámetro. | `RF-07.1` a `RF-07.4` |
| `apps/mobile/lib/domain/irrigation/irrigation_repository.dart` | Crear | Dominio | Interfaz abstracta `IrrigationRepository` (`getParcels()`, `toggleParcelShift()`, `createNewShift()`, `updateParcelParameters()`). | `RF-07.1` a `RF-07.4` |
| `apps/mobile/lib/data/irrigation/mock_irrigation_repository.dart` | Crear | Datos | Implementación `MockIrrigationRepository` con cuarteles vitícolas precargados en estados `Activo`, `Programado` y `En pausa` para operación 100% offline. | `RF-07.1` a `RF-07.4` |
| `apps/mobile/lib/controllers/irrigation/irrigation_control_controller.dart` | Crear | Controlador | Gestiona `IrrigationControlState`, ejecuta cambios de turno por lote, abre modales de `Nuevo Turno` / `Configurar` y libera controladores de formulario en `dispose()`. | `RF-07.1` a `RF-07.4` |
| `apps/mobile/lib/ui/irrigation/irrigation_overview_panel_widget.dart` | Crear | Presentación | Pinta el panel superior: contador de zonas activas, medidor gráfico vectorial de humedad promedio del suelo, horario del próximo turno y botón `Nuevo Turno`. | `RF-07.1` |
| `apps/mobile/lib/ui/irrigation/parcel_irrigation_card_widget.dart` | Crear | Presentación | Pinta cada tarjeta de parcela: cuartel y variedad, sector y tipo de riego, badge (`Activo`/`Programado`/`En pausa`), métricas (`Humedad`, `Lámina`, `Próxima ejecución`) y botones `Iniciar/Pausar` y `Configurar`. | `RF-07.2`, `RF-07.3` |
| `apps/mobile/lib/ui/irrigation/irrigation_shift_modals.dart` | Crear | Presentación | Hojas inferiores opacas (`NewIrrigationShiftBottomSheet` y `ParcelConfigBottomSheet`) para crear un nuevo turno o configurar lámina y horario de una parcela. | `RF-07.3`, `RF-07.4` |
| `apps/mobile/lib/ui/irrigation/irrigation_control_screen.dart` | Crear | Presentación | Pantalla principal de la pestaña `Riego` (`index: 3`). | `RF-07.1` a `RF-07.4` |
| `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/contracts/irrigation_logic_contract.mjs` | Crear | Verificación Contract-First | Módulo puro de cálculo hídrico y control de turnos por parcela ejecutable con `node --test`. | `RF-07.1` a `RF-07.4` |
| `apps/mobile/test/ui/irrigation/irrigation_control_screen_test.dart` | Crear | Testing | Pruebas unitarias y de widgets en Flutter verificando `CA-01` a `CA-05`. | `RF-07.1` a `RF-07.4` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

1. **`computeIrrigationOverviewMetrics(parcelsList, hoy)`** — *(Cubre `RF-07.1`, `RF-07.2`)*
   - **Entrada:** `parcelsList` (lista de parcelas del viñedo), `hoy` (timestamp ISO actual).
   - **Salida:** `{ activeZonesCount: int, totalZonesCount: int, activeZonesLabel: String, averageSoilMoisturePercent: int, moistureStatusLevel: 'deficit' | 'optimal' | 'excess', nextScheduledShiftLabel: String, evaluatedAtIso: hoy }`.
   - **Regla:** Cuenta cuántas parcelas tienen `status == 'activo'`, calcula el promedio entero de `soilMoisturePercent` y determina cuál es el turno programado más próximo posterior a `hoy`.

2. **`toggleParcelIrrigationStatus(parcelDto, hoy)`** — *(Cubre `RF-07.3`, `RF-07.4`)*
   - **Entrada:** `parcelDto` (`ParcelIrrigationUnit`), `hoy`.
   - **Salida:** Nueva `ParcelIrrigationUnit` inmutable con:
     - Si `status == 'activo'` -> pasa a `'en_pausa'`, `toggleButtonLabel: 'Iniciar Turno'`, `toggleIconKey: 'play_vector'`, `lastActionAtIso: hoy`.
     - Si `status == 'en_pausa'` o `'programado'` -> pasa a `'activo'`, `toggleButtonLabel: 'Pausar Riego'`, `toggleIconKey: 'pause_vector'`, `lastActionAtIso: hoy`.

3. **`updateParcelIrrigationConfig(parcelDto, newWaterDepthMm, newNextExecutionLabel, newIrrigationType, hoy)`** — *(Cubre `RF-07.3`, `RF-07.4`)*
   - **Entrada:** `parcelDto`, `newWaterDepthMm`, `newNextExecutionLabel`, `newIrrigationType`, `hoy`.
   - **Salida:** Nueva `ParcelIrrigationUnit` validada (rechaza `newWaterDepthMm <= 0` o `> 100 mm`) con marca temporal `updatedAtIso: hoy`.

4. **`registerNewIrrigationShift(existingParcels, newShiftPayload, hoy)`** — *(Cubre `RF-07.1`, `RF-07.4`)*
   - **Entrada:** `existingParcels`, `newShiftPayload` (`blockName`, `grapeVariety`, `lotSector`, `irrigationType`, `waterDepthMm`, `scheduledStartIso`), `hoy`.
   - **Salida:** Nueva lista inmutable de parcelas con el turno registrado (en estado `'programado'` si `scheduledStartIso > hoy`, o `'activo'` si inicia en `hoy`) y métricas generales recalculadas.

---

## 3. Algoritmo del Mapa en Pseudocódigo

Construye el **Mapa de Control Hídrico y Turnos por Parcela (`IrrigationDashboardStateMap`)** *(Cubre `RF-07.1`, `RF-07.2`, `RF-07.3`, `RF-07.4`)*:

```text
ALGORITMO ConstruirMapaControlRiego(parcelsList, activeModalType, selectedParcelId, hoy)
  ENTRADA:
    parcelsList: Lista de objetos ParcelIrrigationUnit
    activeModalType: "NONE" | "NEW_SHIFT_MODAL" | "CONFIG_PARCEL_MODAL"
    selectedParcelId: String opcional (parcela que se está configurando)
    hoy: Timestamp ISO-8601 del instante actual

  SALIDA:
    mapaRiego: Mapa inmutable con el panel general superior, tarjetas indexadas por lote y estado de controles

  INICIO
    // 1. Calcular métricas del Panel Superior de Estado General [RF-07.1]
    zonasActivas <- 0
    sumaHumedad <- 0
    totalZonas <- Longitud(parcelsList)
    proximoTurnoTexto <- "Sin turnos pendientes hoy"
    menorDiferenciaMinutos <- INFINITO

    mapaParcelasPorId <- MAPA_VACIO()
    listaTarjetasParcelas <- LISTA_VACIA()

    PARA CADA p EN parcelsList HACER
      SI p.status == "activo" ENTONCES
        zonasActivas <- zonasActivas + 1
      FIN SI
      sumaHumedad <- sumaHumedad + p.soilMoisturePercent

      // Detectar el próximo turno programado respecto a "hoy"
      SI p.status == "programado" Y p.nextExecutionIso != NULO ENTONCES
        diffMin <- DiferenciaEnMinutos(p.nextExecutionIso, hoy)
        SI diffMin >= 0 Y diffMin < menorDiferenciaMinutos ENTONCES
          menorDiferenciaMinutos <- diffMin
          proximoTurnoTexto <- p.nextExecutionLabel + " · " + p.blockName + " (" + p.lotSector + ")"
        FIN SI
      FIN SI

      // 2. Resolver Semáforo y Botón Iniciar/Pausar de cada Lote [RF-07.2, RF-07.3]
      SEGUN p.status HACER
        "activo":
          badgeEstado <- { "label": "Activo",     "bg": "#E8F5EE", "fg": "#16603B", "iconKey": "water_flow_active_vector" }
          botonTurno  <- { "label": "Pausar",     "action": "PAUSE", "iconKey": "pause_circle_vector" }
        "programado":
          badgeEstado <- { "label": "Programado", "bg": "#EAF2FB", "fg": "#184B85", "iconKey": "clock_scheduled_vector" }
          botonTurno  <- { "label": "Iniciar",    "action": "START", "iconKey": "play_circle_vector" }
        "en_pausa":
          badgeEstado <- { "label": "En pausa",   "bg": "#FEF4E2", "fg": "#7A4800", "iconKey": "pause_warning_vector" }
          botonTurno  <- { "label": "Iniciar",    "action": "START", "iconKey": "play_circle_vector" }
      FIN SEGUN

      tarjetaLote <- CREAR_MAPA(
        "parcelId": p.parcelId,
        "headerTitle": p.blockName + " · " + p.grapeVariety,
        "sectorAndMethodSubtitle": p.lotSector + " · Riego por " + FormatearMetodoRiego(p.irrigationType),
        "statusBadge": badgeEstado,
        "metrics": {
          "moistureLabel": p.soilMoisturePercent + "%",
          "waterDepthLabel": p.waterDepthMm + " mm",
          "nextExecutionLabel": p.nextExecutionLabel
        },
        "controls": {
          "toggleShiftButton": {
            "label": botonTurno.label,
            "actionType": botonTurno.action,
            "vectorIconKey": botonTurno.iconKey,
            "minTouchDp": 48
          },
          "configureButton": {
            "label": "Configurar",
            "vectorIconKey": "sliders_config_vector",
            "minTouchDp": 48
          }
        }
      )

      mapaParcelasPorId[p.parcelId] <- tarjetaLote
      AGREGAR tarjetaLote A listaTarjetasParcelas
    FIN PARA

    humedadPromedio <- (totalZonas > 0) ? RedondearEntero(sumaHumedad / totalZonas) : 0

    // 3. Construir Panel Superior de Estado General [RF-07.1]
    panelSuperior <- CREAR_MAPA(
      "activeZonesCounterLabel": zonasActivas + " / " + totalZonas + " Zonas Activas",
      "activeZonesCount": zonasActivas,
      "soilMoistureGauge": {
        "averagePercent": humedadPromedio,
        "normalizedValue": humedadPromedio / 100.0,
        "label": humedadPromedio + "% Humedad Promedio",
        "vectorIconKey": "soil_moisture_gauge_vector"
      },
      "nextShiftScheduleLabel": proximoTurnoTexto,
      "newShiftButton": {
        "label": "Nuevo Turno",
        "vectorIconKey": "plus_water_shift_vector",
        "minTouchDp": 48
      }
    )

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "overviewPanel": panelSuperior,
      "parcelCards": listaTarjetasParcelas,
      "parcelsById": mapaParcelasPorId,
      "activeModal": {
        "type": activeModalType,
        "targetParcel": (selectedParcelId != NULO) ? mapaParcelasPorId[selectedParcelId] : NULO
      }
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Panel Superior de Estado General (`IrrigationOverviewPanelWidget`) — *(Cubre `RF-07.1`)*:**
   - Tarjeta destacada en la parte superior de la pantalla (`padding: 16 dp`, radio `16 dp`, borde sólido `1px`).
   - **Fila Superior:**
     - Izquierda: Contador grande **`2 / 4 Zonas Activas`** con icono vectorial de válvula activa.
     - Derecha: Botón primario destacado **`Nuevo Turno`** (`minHeight: 48 dp`, icono vectorial `+` lineal).
   - **Bloque Central (Indicador Gráfico de Humedad Promedio del Suelo):**
     - Medidor vectorial horizontal o semicircular dibujado con `CustomPainter` (`SoilMoistureVectorGaugePainter`, sin animaciones infinitas ni paquetes externos) mostrando **`64% Humedad Promedio del Suelo`** con marcas de referencia (`Déficit < 45%`, `Óptimo 50-75%`, `Exceso > 80%`).
   - **Fila Inferior:** Icono vectorial de reloj + **`Próximo turno: Hoy 18:30 · Cuartel Sur (Lote 02)`**.
2. **Tarjetas por Zona y Parcela (`ParcelIrrigationCardWidget` en `ListView.builder`) — *(Cubre `RF-07.2`, `RF-07.3`)*:**
   - Cada tarjeta representa un lote del viñedo:
     - **Cabecera de tarjeta:** Columna izquierda con **Nombre del cuartel y variedad** (`Cuartel Norte · Cabernet Sauvignon`, `16 sp`, `FontWeight.w700`) y subtítulo de **Sector y tipo de riego** (`Lote 04 · Sector Alto · Riego por Goteo`). A la derecha, etiqueta semafórica de estado actual: **`Activo`** (Verde), **`Programado`** (Azul) o **`En pausa`** (Ámbar).
     - **Fila de 3 Métricas Hídricas (`Container` interno con fondo sutil):**
       1. **Humedad:** `68%` (`tabular-nums`)
       2. **Lámina:** `14.5 mm` (`tabular-nums`)
       3. **Próxima ejecución:** `En curso (45 min)` o `Hoy 18:30`
     - **Fila Inferior de Controles por Lote (`Row` con separación de `12 dp`):**
       1. **Botón `Iniciar` / `Pausar` (`Expanded`, `minHeight: 48 dp`):** Icono vectorial lineal de Play o Pausa. Al tocarlo ejecuta `controller.toggleParcelStatus(parcelId, hoy)`.
       2. **Botón `Configurar` (`Expanded`, `minHeight: 48 dp`):** Icono vectorial lineal de ajustes. Al tocarlo abre `ParcelConfigBottomSheet`.
3. **Modales Ligeros (`NewIrrigationShiftBottomSheet` y `ParcelConfigBottomSheet`) — *(Cubre `RF-07.4`)*:**
   - Hojas inferiores opacas con controles de `48 dp` de altura para registrar un turno nuevo o modificar lámina (`mm`) y horario de ejecución de un lote.

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-07.1** | **Indicador gráfico de humedad promedio con `CustomPainter` estático y números tabulares (`tabular-nums`)** | Se dibuja en un único paso de GPU sin sobrecargar teléfonos antiguos y ofrece lectura instantánea a pleno sol (Art. IV.1 y Art. V.2). | **Alternativa descartada:** Gráficos animados con ondas de agua (*liquid wave shaders*) o librerías externas de gauges 3D. Descartada por prohibición constitucional de shaders pesados (Art. IV.1). | `RF-07.1` |
| **DT-07.2** | **Actualización optimista local (Offline-First) al pulsar `Iniciar / Pausar` o `Nuevo Turno`** | En los cabezales de riego y cuarteles alejados rara vez hay buena señal; el encargado necesita que el cambio quede registrado al instante en el dispositivo y se enole para sincronización (Art. V.1). | **Alternativa descartada:** Bloquear el botón con un spinner esperando respuesta HTTP del servidor antes de cambiar el estado del lote en pantalla. Descartada por latencia e inutilidad sin red. | `RF-07.3`, `RF-07.4` |
| **DT-07.3** | **Botones de lote explícitos con icono vectorial + etiqueta de texto (`Iniciar`/`Pausar` y `Configurar`) de `48 dp` de alto** | Evita errores de pulsación al caminar por el parral (Art. V.2). | **Alternativa descartada:** Gestos ocultos de deslizar la tarjeta (*swipe actions*) o iconos diminutos sin texto de `24 dp`. Descartada por baja descubribilidad y mala ergonomía en campo. | `RF-07.3` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/contracts/irrigation_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-007-control-turnos-riego-parcelas\contracts\irrigation_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-07.1`]** `computeIrrigationOverviewMetrics` con `hoy = "2026-11-28T12:00:00-04:00"` calcula exactamente el número de zonas activas, la humedad promedio del suelo y el horario del próximo turno programado posterior a `hoy`.
  2. **[Test `RF-07.2`, `RF-07.3`]** `toggleParcelIrrigationStatus` alterna una parcela de `activo` a `en_pausa` (y de `programado`/`en_pausa` a `activo`), actualizando dinámicamente el contador de zonas activas en `ConstruirMapaControlRiego`.
  3. **[Test `RF-07.4`]** `registerNewIrrigationShift` agrega un nuevo turno por cuartel/lote y `updateParcelIrrigationConfig` actualiza la lámina (`mm`) y próxima ejecución validando rangos agronómicos.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/irrigation/irrigation_control_screen_test.dart`
- Verifica el panel superior general, las tarjetas con sus 3 estados (`Activo`, `Programado`, `En pausa`) y 3 métricas (`Humedad`, `Lámina`, `Próxima ejecución`), la acción del botón `Iniciar / Pausar` y los formularios de `Nuevo Turno` y `Configurar`.
