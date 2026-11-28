// Contrato Puro Ejecutable — SPEC-006 (HU-06: Chat Agronómico con Brixy, Sugerencias Rápidas y Modo Sin Conexión)

export const QUICK_SUGGESTION_CHIPS = Object.freeze([
  Object.freeze({
    id: 'sug_oidio',
    label: 'Dosis azufre Oídio',
    vectorIconKey: 'lucide_flask_vector'
  }),
  Object.freeze({
    id: 'sug_envero',
    label: 'Riego en envero',
    vectorIconKey: 'lucide_droplet_vector'
  }),
  Object.freeze({
    id: 'sug_botrytis',
    label: 'Control Botrytis',
    vectorIconKey: 'lucide_shield_vector'
  })
]);

export function resolveBrixyHeaderStatus(isNetworkAvailable, engineVersion, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  return Object.freeze({
    assistantName: 'Brixy IA',
    availabilityLabel: isNetworkAvailable
      ? 'En línea · Asistente Vitivinícola'
      : 'Sin conexión · Protocolos Locales Activos',
    availabilityMode: isNetworkAvailable ? 'online' : 'offline_local',
    engineVersion: engineVersion || 'Agro v2.4',
    evaluatedAtIso: hoy
  });
}

export function matchAgronomicProtocolResponse(
  queryText,
  attachedDictamenContext,
  isOffline,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const q = String(queryText ?? '').toLowerCase();

  let responseText =
    'Tras precipitaciones primaverales superiores a 10 mm, el riesgo de infección primaria por Plasmopara viticola aumenta. Te recomiendo este protocolo preventivo:';
  let cards = [
    Object.freeze({
      category: 'preventive_application',
      title: 'Aplicación preventiva cúprica',
      recommendation:
        'Aplica hidróxido de cobre o caldo bordelés en cuanto el terreno permita el paso, cubriendo el envés foliar tras el lavado por lluvia.',
      vectorIconKey: 'spray_shield_vector'
    }),
    Object.freeze({
      category: 'canopy_management',
      title: 'Manejo de vegetación',
      recommendation:
        'Realiza un deshojado ligero en la zona basal y evita exceso de vigor para acelerar el secado de los pámpanos.',
      vectorIconKey: 'vine_canopy_scissors_vector'
    }),
    Object.freeze({
      category: 'field_monitoring',
      title: 'Monitoreo de humedad',
      recommendation:
        'Vigila horas de humectación foliar (> 4 h) y temperaturas nocturnas superiores a 12 °C en las próximas 48 horas.',
      vectorIconKey: 'magnifying_leaf_vector'
    })
  ];

  if (q.includes('oídio') || q.includes('oidio') || q.includes('azufre')) {
    responseText =
      'Para Oídio (Uncinula necator), aplica azufre micronizado mojable al 80% en dosis de 2 a 3 kg/ha con temperaturas entre 18 °C y 28 °C, evitando horas de máxima insolación.';
    cards = [
      Object.freeze({
        category: 'preventive_application',
        title: 'Aplicación preventiva de azufre',
        recommendation:
          'Azufre mojable 80% WG (200-300 g/hL) temprano en la mañana con temperatura menor a 28 °C para evitar fitotoxicidad.',
        vectorIconKey: 'spray_shield_vector'
      }),
      Object.freeze({
        category: 'canopy_management',
        title: 'Manejo de vegetación',
        recommendation:
          'Abrir ventanas de luz y aireación hacia los racimos mediante desbrotado interior.',
        vectorIconKey: 'vine_canopy_scissors_vector'
      }),
      Object.freeze({
        category: 'field_monitoring',
        title: 'Monitoreo en pre-envero',
        recommendation:
          'Inspeccionar haz y envés en 20 hojas por cuartel cada 7 días hasta el envero.',
        vectorIconKey: 'magnifying_leaf_vector'
      })
    ];
  } else if (q.includes('envero') || q.includes('riego')) {
    responseText =
      'Durante el envero conviene aplicar un déficit hídrico controlado (30-40% de ETo) para frenar el crecimiento vegetativo y favorecer la concentración de azúcares y polifenoles.';
    cards = [
      Object.freeze({
        category: 'preventive_application',
        title: 'Ajuste de lámina hídrica',
        recommendation:
          'Reducir lámina a 10-12 mm por turno manteniendo humedad del suelo entre 50% y 60%.',
        vectorIconKey: 'spray_shield_vector'
      }),
      Object.freeze({
        category: 'canopy_management',
        title: 'Manejo de vegetación',
        recommendation:
          'Despunte ligero de brotes vigorosos para redirigir asimilados hacia el racimo.',
        vectorIconKey: 'vine_canopy_scissors_vector'
      }),
      Object.freeze({
        category: 'field_monitoring',
        title: 'Monitoreo de humedad',
        recommendation:
          'Controlar tensiómetros por lote antes de programar el siguiente turno de riego.',
        vectorIconKey: 'magnifying_leaf_vector'
      })
    ];
  } else if (q.includes('botrytis')) {
    responseText =
      'Para prevenir Botrytis cinerea, prioriza el deshojado en la cara menos expuesta al sol directo, evita heridas en bayas y aplica un antibotrítico específico al cierre de racimo.';
  }

  return Object.freeze({
    messageId: `MSG-${Date.parse(hoy)}`,
    sender: 'brixy_assistant',
    text: responseText,
    timestampIso: hoy,
    isOfflineGenerated: Boolean(isOffline),
    attachedDictamenContext: attachedDictamenContext ?? null,
    actionCards: Object.freeze(cards)
  });
}

export function buildBrixyChatStateMap(
  messagesList,
  savedSessions,
  isOnline,
  engineVersion,
  draftInputText,
  injectedContext,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const header = resolveBrixyHeaderStatus(isOnline, engineVersion, hoy);

  const structuredMessages = (messagesList ?? []).map((msg) => {
    const isUser = msg.sender === 'viticultor_user';
    return Object.freeze({
      messageId: msg.messageId,
      isUserBubble: isUser,
      alignment: isUser ? 'RIGHT' : 'LEFT',
      text: msg.text,
      timeLabel: String(msg.timestampIso ?? hoy).slice(11, 16) || '09:42',
      isOfflineBadgeVisible: !isUser && Boolean(msg.isOfflineGenerated),
      attachedDictamenContext: msg.attachedDictamenContext ?? null,
      actionCards: isUser ? Object.freeze([]) : Object.freeze(msg.actionCards ?? [])
    });
  });

  const canSend = String(draftInputText ?? '').trim().length > 0;

  return Object.freeze({
    evaluatedAtIso: hoy,
    header: Object.freeze({
      ...header,
      previousSessionsCount: Array.isArray(savedSessions) ? savedSessions.length : 0
    }),
    activeDictamenBanner: injectedContext ?? null,
    messages: Object.freeze(structuredMessages),
    savedOfflineSessions: Object.freeze(savedSessions ?? []),
    quickSuggestions: QUICK_SUGGESTION_CHIPS,
    inputBar: Object.freeze({
      draftText: draftInputText ?? '',
      placeholder: 'Escribe tu consulta vitivinícola...',
      sendButtonVectorIconKey: 'lucide_arrow_up_vector',
      sendButtonMinTouchDp: 48,
      isSendEnabled: canSend
    })
  });
}
