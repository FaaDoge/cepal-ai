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
        tags: ['Salud'],
        summary: 'Verificación de estado del servicio',
        security: [],
        responses: { '200': { description: 'Servicio operativo' } }
      }
    },
    '/api/v1/auth/register': {
      post: {
        tags: ['1. Autenticación'],
        summary: 'Registro de agricultor con inicio de sesión inmediato (PB-01)',
        security: [],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', example: 'agricultor@parral.cl' },
                  password: { type: 'string', example: 'password1234' },
                  name: { type: 'string', example: 'Juan Viticultor' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Cuenta creada y token emitido' },
          '400': { description: 'Datos inválidos' },
          '409': { description: 'Correo ya registrado' }
        }
      }
    },
    '/api/v1/auth/login': {
      post: {
        tags: ['1. Autenticación'],
        summary: 'Inicio de sesión seguro de agricultor (PB-02)',
        security: [],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', example: 'agricultor@parral.cl' },
                  password: { type: 'string', example: 'password1234' }
                }
              }
            }
          }
        },
        responses: {
          '200': { description: 'Sesión iniciada' },
          '401': { description: 'Credenciales inválidas' }
        }
      }
    },
    '/api/v1/auth/logout': {
      post: {
        tags: ['1. Autenticación'],
        summary: 'Cierre de sesión activa (PB-03)',
        responses: { '200': { description: 'Sesión finalizada' } }
      }
    },
    '/api/v1/zones': {
      post: {
        tags: ['2. Zonas y Lotes'],
        summary: 'Registrar zona/cuartel con creación idempotente por clientId (PB-06)',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['clientId', 'name'],
                properties: {
                  clientId: {
                    type: 'string',
                    format: 'uuid',
                    example: '10000000-0000-4000-8000-000000000001'
                  },
                  name: { type: 'string', example: 'Cuartel Norte' },
                  variety: { type: 'string', example: 'Cabernet Sauvignon' },
                  sector: { type: 'string', example: 'Sector A' },
                  surfaceHa: { type: 'number', example: 4.5 }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Zona creada con sus lotes' },
          '200': { description: 'Retorno idempotente de zona ya existente' }
        }
      },
      get: {
        tags: ['2. Zonas y Lotes'],
        summary: 'Listar zonas/cuarteles y lotes del agricultor autenticado (PB-07)',
        responses: { '200': { description: 'Listado de zonas' } }
      }
    },
    '/api/v1/zones/{id}': {
      get: {
        tags: ['2. Zonas y Lotes'],
        summary: 'Consultar detalle de una zona propia y sus lotes (PB-05, PB-07)',
        parameters: [
          {
            name: 'id',
            in: 'path',
            required: true,
            schema: { type: 'string', format: 'uuid' }
          }
        ],
        responses: {
          '200': { description: 'Detalle de zona' },
          '404': { description: 'No encontrada o pertenece a otro agricultor' }
        }
      }
    },
    '/api/v1/zones/{id}/lots': {
      post: {
        tags: ['2. Zonas y Lotes'],
        summary: 'Registrar lote adicional en una zona propia (PB-10)',
        parameters: [
          {
            name: 'id',
            in: 'path',
            required: true,
            schema: { type: 'string', format: 'uuid' },
            description: 'ID de la zona/cuartel'
          }
        ],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['clientId', 'name'],
                properties: {
                  clientId: {
                    type: 'string',
                    format: 'uuid',
                    example: '10000000-0000-4000-8000-000000000002'
                  },
                  name: { type: 'string', example: 'Lote 2' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Lote creado' },
          '404': { description: 'Zona no encontrada' }
        }
      }
    },
    '/api/v1/irrigations': {
      post: {
        tags: ['3. Riegos'],
        summary: 'Crear turno de riego con soporte idempotente por clientId (PB-11, PB-16)',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['clientId', 'zoneId', 'lotId'],
                properties: {
                  clientId: {
                    type: 'string',
                    format: 'uuid',
                    example: '20000000-0000-4000-8000-000000000001'
                  },
                  zoneId: {
                    type: 'string',
                    format: 'uuid',
                    example: 'PEGA-AQUI-EL-ZONE-ID'
                  },
                  lotId: {
                    type: 'string',
                    format: 'uuid',
                    example: 'PEGA-AQUI-EL-LOT-ID'
                  },
                  status: {
                    type: 'string',
                    example: 'Programado',
                    description: 'Programado | Activo | En pausa | Finalizado'
                  },
                  waterDepthMm: { type: 'number', example: 25.5 },
                  notes: { type: 'string', example: 'Riego por goteo Sector A' }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Turno de riego creado' },
          '200': { description: 'Turno existente retornado de forma idempotente' }
        }
      }
    },
    '/api/v1/irrigations/current': {
      get: {
        tags: ['3. Riegos'],
        summary: 'Consultar estado actual de riegos (Activo, Programado, En pausa) (PB-18)',
        responses: { '200': { description: 'Listado de turnos vigentes' } }
      }
    },
    '/api/v1/irrigations/history': {
      get: {
        tags: ['3. Riegos'],
        summary: 'Consultar historial inmutable de turnos de riego (PB-19)',
        parameters: [
          { name: 'zoneId', in: 'query', schema: { type: 'string', format: 'uuid' } },
          { name: 'lotId', in: 'query', schema: { type: 'string', format: 'uuid' } }
        ],
        responses: { '200': { description: 'Historial cronológico de turnos' } }
      }
    },
    '/api/v1/irrigations/{id}/start': {
      patch: {
        tags: ['3. Riegos'],
        summary: 'Iniciar o reanudar turno de riego (PB-13)',
        parameters: [
          {
            name: 'id',
            in: 'path',
            required: true,
            schema: { type: 'string', format: 'uuid' }
          }
        ],
        requestBody: {
          required: false,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  notes: { type: 'string', example: 'Iniciando turno en campo' }
                }
              }
            }
          }
        },
        responses: { '200': { description: 'Turno en estado Activo' } }
      }
    },
    '/api/v1/irrigations/{id}/pause': {
      patch: {
        tags: ['3. Riegos'],
        summary: 'Pausar turno de riego activo (PB-14)',
        parameters: [
          {
            name: 'id',
            in: 'path',
            required: true,
            schema: { type: 'string', format: 'uuid' }
          }
        ],
        requestBody: {
          required: false,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  notes: { type: 'string', example: 'Pausa por corte eléctrico' }
                }
              }
            }
          }
        },
        responses: { '200': { description: 'Turno en estado En pausa' } }
      }
    },
    '/api/v1/irrigations/{id}/complete': {
      patch: {
        tags: ['3. Riegos'],
        summary: 'Finalizar turno de riego registrando lámina en mm (PB-15, PB-16)',
        parameters: [
          {
            name: 'id',
            in: 'path',
            required: true,
            schema: { type: 'string', format: 'uuid' }
          }
        ],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['waterDepthMm'],
                properties: {
                  waterDepthMm: { type: 'number', example: 35.5 },
                  notes: { type: 'string', example: 'Riego finalizado sin novedades' }
                }
              }
            }
          }
        },
        responses: { '200': { description: 'Turno en estado Finalizado (inmutable)' } }
      }
    },
    '/api/v1/phytosanitary': {
      post: {
        tags: ['4. Historial Fitosanitario'],
        summary: 'Almacenar evaluación fitosanitaria generada por el módulo diagnosticador IA (PB-20 a PB-25)',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: [
                  'clientId',
                  'zoneId',
                  'lotId',
                  'diseaseName',
                  'confidencePct',
                  'riskLevel'
                ],
                properties: {
                  clientId: {
                    type: 'string',
                    format: 'uuid',
                    example: '30000000-0000-4000-8000-000000000001'
                  },
                  zoneId: {
                    type: 'string',
                    format: 'uuid',
                    example: 'PEGA-AQUI-EL-ZONE-ID'
                  },
                  lotId: {
                    type: 'string',
                    format: 'uuid',
                    example: 'PEGA-AQUI-EL-LOT-ID'
                  },
                  diseaseName: { type: 'string', example: 'Oídio' },
                  confidencePct: { type: 'number', example: 94.5 },
                  riskLevel: {
                    type: 'string',
                    example: 'Alto',
                    description: 'Bajo | Medio | Alto | Crítico'
                  },
                  verdict: {
                    type: 'string',
                    example: 'Presencia de micelio en envés foliar. Aplicar azufre.'
                  }
                }
              }
            }
          }
        },
        responses: {
          '201': { description: 'Evaluación almacenada' },
          '200': { description: 'Evaluación existente retornada de forma idempotente' }
        }
      },
      get: {
        tags: ['4. Historial Fitosanitario'],
        summary: 'Consultar historial de evaluaciones fitosanitarias con filtros (PB-28)',
        parameters: [
          { name: 'zoneId', in: 'query', schema: { type: 'string', format: 'uuid' } },
          { name: 'lotId', in: 'query', schema: { type: 'string', format: 'uuid' } },
          { name: 'riskLevel', in: 'query', schema: { type: 'string', example: 'Alto' } }
        ],
        responses: { '200': { description: 'Listado de evaluaciones y dictámenes' } }
      }
    },
    '/api/v1/phytosanitary/{id}': {
      get: {
        tags: ['4. Historial Fitosanitario'],
        summary: 'Consultar detalle y dictamen de una evaluación fitosanitaria propia (PB-28)',
        parameters: [
          {
            name: 'id',
            in: 'path',
            required: true,
            schema: { type: 'string', format: 'uuid' }
          }
        ],
        responses: {
          '200': { description: 'Detalle de evaluación' },
          '404': { description: 'No encontrada o pertenece a otro agricultor' }
        }
      }
    },
    '/api/v1/sync/check': {
      post: {
        tags: ['5. Sincronización Offline'],
        summary: 'Identificar qué clientIds ya fueron sincronizados y cuáles siguen pendientes (PB-29)',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['clientIds'],
                properties: {
                  clientIds: {
                    type: 'array',
                    items: { type: 'string', format: 'uuid' },
                    example: [
                      '10000000-0000-4000-8000-000000000001',
                      '99999999-0000-4000-8000-000000000099'
                    ]
                  }
                }
              }
            }
          }
        },
        responses: { '200': { description: 'Clasificación synced vs pendingClientIds' } }
      }
    },
    '/api/v1/sync/batch': {
      post: {
        tags: ['5. Sincronización Offline'],
        summary: 'Sincronización por lotes offline-first con idempotencia y aislamiento de fallos por ítem (PB-30 a PB-35)',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  zones: {
                    type: 'array',
                    example: [
                      {
                        clientId: '70000000-0000-4000-8000-000000000001',
                        name: 'Cuartel Sur Offline',
                        variety: 'Merlot',
                        sector: 'Sector B'
                      }
                    ]
                  },
                  irrigations: {
                    type: 'array',
                    example: [
                      {
                        clientId: '70000000-0000-4000-8000-000000000002',
                        zoneClientId: '70000000-0000-4000-8000-000000000001',
                        status: 'COMPLETED',
                        waterDepthMm: 30
                      }
                    ]
                  },
                  phytosanitary: {
                    type: 'array',
                    example: [
                      {
                        clientId: '70000000-0000-4000-8000-000000000003',
                        zoneClientId: '70000000-0000-4000-8000-000000000001',
                        diseaseName: 'Mildiu',
                        confidencePct: 89.4,
                        riskLevel: 'Medio'
                      }
                    ]
                  }
                }
              }
            }
          }
        },
        responses: { '200': { description: 'Resumen de lote y resultados por clientId' } }
      }
    },
    '/api/v1/sync/pull': {
      get: {
        tags: ['5. Sincronización Offline'],
        summary: 'Descarga consolidada o incremental (?since=) del estado del agricultor (PB-36)',
        parameters: [
          {
            name: 'since',
            in: 'query',
            required: false,
            schema: { type: 'string', format: 'date-time' }
          }
        ],
        responses: { '200': { description: 'Estado consolidado de zonas, riegos y evaluaciones' } }
      }
    }
  }
};
