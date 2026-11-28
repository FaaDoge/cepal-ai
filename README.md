# 🍇 CEPAL VidSana — Inteligencia Artificial y Gestión para la Viticultura

Plataforma inteligente integral para el diagnóstico fitosanitario temprano de la vid, prescripción agronómica y control de riegos tecnificados en el Valle Central de Tarija (Bolivia), diseñada con arquitectura **Offline-First**, visión computacional en el borde y modelos multimodales **Gemini 2.5 Flash**.

---

## 📌 Tabla de Contenidos
- [1. Descripción del Proyecto](#1-descripción-del-proyecto)
- [2. Arquitectura del Sistema](#2-arquitectura-del-sistema)
- [3. Módulos y Características](#3-módulos-y-características)
- [4. Stack Tecnológico](#4-stack-tecnológico)
- [5. Estado de Despliegue en la Nube](#5-estado-de-despliegue-en-la-nube)
- [6. Instalación y Ejecución Rápida](#6-instalación-y-ejecución-rápida)
- [7. Documentación y Respaldo Técnico](#7-documentación-y-respaldo-técnico)

---

## 1. Descripción del Proyecto

En las zonas vitivinícolas de Tarija, las patologías foliares fúngicas (como el **Mildiú**, **Oídio/Ceniza** y **Botrytis**) provocan pérdidas severas si no se detectan a tiempo. Además, la baja cobertura de internet en las parcelas dificulta el acceso a asesoría técnica especializada.

**CEPAL VidSana** resuelve esta problemática permitiendo al viticultor:
1. **Escanear hojas de vid con la cámara del celular o galería** y recibir un diagnóstico clínico en segundos con cálculo de porcentaje de daño foliar.
2. **Recibir recetas agronómicas prácticas** calibradas exactamente para **mochila fumigadora de 20 litros** y con nombres comerciales reales disponibles en tiendas de Tarija (Mercado Campesino, Av. Panamericana, Uriondo).
3. **Conversar con Brixy IA**, un asistente de campo especializado en viticultura.
4. **Gestionar turnos de riego y humedad** en sus cuarteles y parcelas.
5. **Operar sin conexión (Offline-First):** Toda la información se guarda localmente en el dispositivo y se sincroniza automáticamente con la nube cuando detecta señal.

---

## 2. Arquitectura del Sistema

```
                  ┌────────────────────────────────────────┐
                  │    App Móvil Android (Flutter)         │
                  │  - Cámara Nativa Camera2 (9:16)        │
                  │  - Carga de fotos desde Galería        │
                  │  - Base de Datos y Caché Offline-First │
                  └──────┬──────────────────────┬──────────┘
                         │                      │
             (Análisis de Hoja y Chat)    (Sync de Riegos y Cuentas)
                         │                      │
                         ▼                      ▼
        ┌─────────────────────────────┐  ┌─────────────────────────────┐
        │   Motor IA (Cloud Run)      │  │   Backend Central (Node.js) │
        │  - FastAPI + Python 3.12    │  │  - Express + TypeScript     │
        │  - Compuertas Matemáticas   │  │  - Prisma ORM               │
        │    (Laplaciano & ExG en RAM)│  │  - Autenticación JWT        │
        │  - Vertex AI Gemini 2.5     │  │  - Lotes Idempotentes       │
        │  - Webhook Meta WhatsApp    │  └──────────────┬──────────────┘
        └─────────────────────────────┘                 │
                                                        ▼
                                         ┌─────────────────────────────┐
                                         │  PostgreSQL (Prisma Cloud)  │
                                         │  Base de datos centralizada │
                                         └─────────────────────────────┘
```

---

## 3. Módulos y Características

### 📷 Escáner Foliar y Visión Computacional
- **Cámara Nativa `Camera2`:** Proporción vertical 9:16 completa, control de zoom digital (1.0x a 2.0x) y linterna/antorcha.
- **Selector de Galería:** Permite subir fotos existentes tomadas previamente en el viñedo.
- **Compuertas Matemáticas de Control:**
  - *Compuerta Óptica (Laplaciano &ge; 100):* Detecta imágenes borrosas o fuera de foco en &lt; 40 ms.
  - *Compuerta Botánica (ExG &ge; 12.0):* Asegura que la muestra sea tejido vegetal de hoja de vid.
- **Segmentación de Daño:** Cuantifica el porcentaje exacto de clorosis y necrosis en la hoja.

### 🤖 Asesor Agrícola Brixy IA & WhatsApp
- Respuestas instantáneas contextualizadas para el Valle Central de Tarija.
- **Doble Canal:** Disponible directamente en la app y mediante **bot oficial de WhatsApp** (`/webhook/whatsapp`) para productores que trabajan sin señal y envían sus fotos al recuperar cobertura.
- Dosis calibradas para mochila de 20 litros (evitando tecnicismos incomprensibles de laboratorio).

### 💧 Control de Riegos Tecnificados
- Monitoreo de humedad de suelo promedio por cuartel.
- Formulario interactivo para registrar nuevos turnos de riego (lámina neta en mm, cepa/variedad y programación).
- Alternancia de estado en un solo toque (*Activo / En pausa*).

### 📋 Historial Clínico y Cuenta de Productor
- Resumen sanitario con distribución porcentual de salud del viñedo (*Sana, Alerta, Crítico*).
- Diálogo de cuenta de productor con respaldo en PostgreSQL y disponibilidad fuera de línea.

---

## 4. Stack Tecnológico

| Capa / Componente | Tecnologías Utilizadas |
|---|---|
| **App Móvil** | Flutter 3.x, Dart, Kotlin, Android Camera2 API, TextureRegistry. |
| **Backend REST API** | Node.js 20, Express, TypeScript, Prisma ORM, PostgreSQL (`db.prisma.io:5432`), Zod, JWT. |
| **Motor de Inteligencia Artificial** | Python 3.12, FastAPI, Google Cloud Run, Google GenAI SDK, Vertex AI (Gemini 2.5 Flash), OpenCV Headless, Pillow. |
| **Mensajería Omnicanal** | Meta WhatsApp Cloud API (Webhooks bidireccionales). |
| **Testing & CI** | Vitest, Supertest (40 tests backend), Flutter Test (7 tests de widgets). |

---

## 5. Estado de Despliegue en la Nube

- **Motor IA (Cloud Run 24/7):**  
  `https://cepal-ai-engine-643488404993.us-central1.run.app`
- **Documentación Interactiva Swagger UI:**  
  `https://cepal-ai-engine-643488404993.us-central1.run.app/docs`
- **Webhook de WhatsApp en vivo:**  
  `https://cepal-ai-engine-643488404993.us-central1.run.app/webhook/whatsapp`
- **Base de Datos Remota:**  
  PostgreSQL administrado en la nube con Prisma Data Platform.

---

## 6. Instalación y Ejecución Rápida

### Probar la App en Android (APK precompilado)
1. Descarga el instalador APK generado:  
   `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`
2. Instálalo en cualquier teléfono Android habilitando "Instalar aplicaciones de fuentes desconocidas".

### Ejecutar el Backend localmente
```bash
cd services/backend-node
npm install
npm run build
npm test        # Ejecuta las 40 pruebas unitarias y de integración
npm run dev     # Inicia el servidor en http://localhost:3001
```

### Ejecutar la App Móvil con Flutter
```bash
cd apps/mobile
flutter pub get
flutter test    # Ejecuta las 7 pruebas de interfaz
flutter run     # Lanza la app en dispositivo físico o emulador
```

---

## 7. Documentación y Respaldo Técnico

- 📄 **Documento PDF Oficial de Respaldo Técnico:**  
  Consulta el archivo [`DOCUMENTO_RESPALDO_TECNICO_CEPAL_VIDSANA.pdf`](./DOCUMENTO_RESPALDO_TECNICO_CEPAL_VIDSANA.pdf) para revisar la memoria técnica completa, diagramas de arquitectura, métricas de calidad y contratos de API.

---

*Desarrollado para la Competencia de Innovación Vitivinícola — CEPAL VidSana 2026.*
