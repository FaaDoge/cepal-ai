export const openApiSpec = {
  openapi: '3.0.3',
  info: {
    title: 'CEPAL MVP — API Backend Offline-First (Viticultura)',
    version: '1.0.0',
    description:
      'API REST para gestión de viticultores, zonas/cuarteles, lotes, turnos de riego, historial fitosanitario y sincronización offline por lotes.'
  },
  components: {
    securitySchemes: {
      bearerAuth: {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'JWT'
      }
    }
  },
  security: [{ bearerAuth: [] }],
  paths: {
    '/api/v1/health': {
      get: {
        summary: 'Verificación de estado del servicio',
        responses: { '200': { description: 'Servicio operativo' } }
      }
    },
    '/api/v1/auth/register': {
      post: {
        summary: 'Registro de agricultor con inicio de sesión inmediato (PB-01)',
        responses: {
          '201': { description: 'Cuenta creada y token emitido' },
          '400': { description: 'Datos inválidos' },
          '409': { description: 'Correo ya registrado' }
        }
      }
    },
    '/api/v1/auth/login': {
      post: {
        summary: 'Inicio de sesión seguro de agricultor (PB-02)',
        responses: {
          '200': { description: 'Sesión iniciada' },
          '401': { description: 'Credenciales inválidas' }
        }
      }
    },
    '/api/v1/auth/logout': {
      post: {
        summary: 'Cierre de sesión activa (PB-03)',
        responses: { '200': { description: 'Sesión finalizada' } }
      }
    },
    '/api/v1/zones': {
      post: {
        summary: 'Registrar zona/cuartel con creación idempotente por clientId (PB-06)',
        responses: {
          '201': { description: 'Zona creada con sus lotes' },
          '200': { description: 'Retorno idempotente de zona ya existente' }
        }
      },
      get: {
        summary: 'Listar zonas/cuarteles y lotes del agricultor autenticado (PB-07)',
        responses: { '200': { description: 'Listado de zonas' } }
      }
    },
    '/api/v1/zones/{id}': {
      get: {
        summary: 'Consultar detalle de una zona propia y sus lotes (PB-05, PB-07)',
        responses: {
          '200': { description: 'Detalle de zona' },
          '404': { description: 'No encontrada o pertenece a otro agricultor' }
        }
      }
    },
    '/api/v1/zones/{id}/lots': {
      post: {
        summary: 'Registrar lote adicional en una zona propia (PB-10)',
        responses: {
          '201': { description: 'Lote creado' },
          '404': { description: 'Zona no encontrada' }
        }
      }
    },
    '/api/v1/irrigations': {
      post: {
        summary: 'Crear turno de riego con soporte idempotente por clientId (PB-11, PB-16)',
        responses: {
          '201': { description: 'Turno de riego creado' },
          '200': { description: 'Turno existente retornado de forma idempotente' }
        }
      }
    },
    '/api/v1/irrigations/current': {
      get: {
        summary: 'Consultar estado actual de riegos (Activo, Programado, En pausa) (PB-18)',
        responses: { '200': { description: 'Listado de turnos vigentes' } }
      }
    },
    '/api/v1/irrigations/history': {
      get: {
        summary: 'Consultar historial inmutable de turnos de riego (PB-19)',
        responses: { '200': { description: 'Historial cronológico de turnos' } }
      }
    },
    '/api/v1/irrigations/{id}/start': {
      patch: {
        summary: 'Iniciar o reanudar turno de riego (PB-13)',
        responses: { '200': { description: 'Turno en estado Activo' } }
      }
    },
    '/api/v1/irrigations/{id}/pause': {
      patch: {
        summary: 'Pausar turno de riego activo (PB-14)',
        responses: { '200': { description: 'Turno en estado En pausa' } }
      }
    },
    '/api/v1/irrigations/{id}/complete': {
      patch: {
        summary: 'Finalizar turno de riego registrando lámina en mm (PB-15, PB-16)',
        responses: { '200': { description: 'Turno en estado Finalizado (inmutable)' } }
      }
    },
    '/api/v1/phytosanitary': {
      post: {
        summary: 'Almacenar evaluación fitosanitaria generada por el módulo diagnosticador IA (PB-20 a PB-25)',
        responses: {
          '201': { description: 'Evaluación almacenada' },
          '200': { description: 'Evaluación existente retornada de forma idempotente' }
        }
      },
      get: {
        summary: 'Consultar historial de evaluaciones fitosanitarias con filtros (PB-28)',
        responses: { '200': { description: 'Listado de evaluaciones y dictámenes' } }
      }
    },
    '/api/v1/phytosanitary/{id}': {
      get: {
        summary: 'Consultar detalle y dictamen de una evaluación fitosanitaria propia (PB-28)',
        responses: {
          '200': { description: 'Detalle de evaluación' },
          '404': { description: 'No encontrada o pertenece a otro agricultor' }
        }
      }
    },
    '/api/v1/sync/check': {
      post: {
        summary: 'Identificar qué clientIds ya fueron sincronizados y cuáles siguen pendientes (PB-29)',
        responses: { '200': { description: 'Clasificación synced vs pendingClientIds' } }
      }
    },
    '/api/v1/sync/batch': {
      post: {
        summary: 'Sincronización por lotes offline-first con idempotencia y aislamiento de fallos por ítem (PB-30 a PB-35)',
        responses: { '200': { description: 'Resumen de lote y resultados por clientId' } }
      }
    },
    '/api/v1/sync/pull': {
      get: {
        summary: 'Descarga consolidada o incremental (?since=) del estado del agricultor (PB-36)',
        responses: { '200': { description: 'Estado consolidado de zonas, riegos y evaluaciones' } }
      }
    }
  }
};
