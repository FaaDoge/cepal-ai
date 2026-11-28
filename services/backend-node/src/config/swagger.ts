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
    }
  }
};
