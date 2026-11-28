// Contrato Puro Ejecutable — SPEC-002 (HU-02: Panel Lateral de Referencia, Diagnóstico Offline y Soporte)

export const DEFAULT_DISEASE_CATALOG = Object.freeze([
  Object.freeze({
    id: 'mildiu',
    commonName: 'Mildiu',
    scientificName: 'Plasmopara viticola',
    riskLevel: 'alert',
    severityLabel: 'Alto',
    keyVisualSymptoms: Object.freeze([
      'Manchas aceitosas translúcidas en el haz foliar.',
      'Vello blanquecino algodonoso en el envés en periodos húmedos.'
    ]),
    leafSideFocus: 'Haz y envés foliar'
  }),
  Object.freeze({
    id: 'oidio',
    commonName: 'Oídio',
    scientificName: 'Uncinula necator',
    riskLevel: 'alert',
    severityLabel: 'Medio',
    keyVisualSymptoms: Object.freeze([
      'Polvillo gris ceniciento sobre hojas tiernas y racimos.',
      'Enrollamiento en bordes y detención del crecimiento.'
    ]),
    leafSideFocus: 'Haz, brotes y racimos'
  }),
  Object.freeze({
    id: 'botrytis',
    commonName: 'Podredumbre Gris / Botrytis',
    scientificName: 'Botrytis cinerea',
    riskLevel: 'critical',
    severityLabel: 'Crítico',
    keyVisualSymptoms: Object.freeze([
      'Necrosis marginal pardo-rojiza con deshidratación.',
      'Pelusa aterciopelada gris en alta humedad.'
    ]),
    leafSideFocus: 'Bordes foliares y racimos'
  }),
  Object.freeze({
    id: 'healthy',
    commonName: 'Hoja Sana',
    scientificName: 'Vitis vinifera',
    riskLevel: 'healthy',
    severityLabel: 'Óptimo',
    keyVisualSymptoms: Object.freeze([
      'Limbo verde uniforme y turgencia equilibrada.',
      'Nervaduras sanas y ausencia de micelio o clorosis.'
    ]),
    leafSideFocus: 'Superficie foliar completa'
  })
]);

export const DEFAULT_CAPTURE_GUIDELINES = Object.freeze([
  Object.freeze({
    id: 'guide-light',
    title: 'Iluminación óptima y sin sombras duras',
    description: 'Evita sombras marcadas interponiendo tu cuerpo contra el sol rasante.',
    vectorIconKey: 'sun_optimal_light'
  }),
  Object.freeze({
    id: 'guide-frame',
    title: 'Encuadre foliar centrado a 15-20 cm',
    description: 'Sitúa la cámara a 15-20 cm en paralelo a la superficie del haz foliar.',
    vectorIconKey: 'frame_15_20_cm'
  }),
  Object.freeze({
    id: 'guide-focus',
    title: 'Enfoque nítido y revisión del reverso de la hoja',
    description: 'Sujeta el peciolo sin tapar la lámina y revisa el envés ante sospecha de Mildiu.',
    vectorIconKey: 'leaf_underside_focus'
  })
]);

export function computeCacheClearTransition(currentStatusDto, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const bytes = Math.max(0, Number(currentStatusDto?.tempCacheSizeBytes ?? 0));
  const mb = (bytes / 1048576).toFixed(1);

  return Object.freeze({
    nextTempCacheSizeBytes: 0,
    freedMegabytesLabel: `${mb} MB liberados`,
    savedReportsCountPreserved: Number(currentStatusDto?.savedReportsCount ?? 0),
    clearedAtIso: hoy
  });
}

export function evaluateOfflineReadinessStatus(diagnosticsDto, hasNetworkSignal, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const isModelReady = Boolean(diagnosticsDto?.foliarModelStatus?.isReadyOffline);
  const hasApiKey = Boolean(diagnosticsDto?.brixyConnectionStatus?.hasApiKeyConfigured);

  let brixyStatusLabel = 'Offline (Aislado)';
  if (hasNetworkSignal && hasApiKey) {
    brixyStatusLabel = 'Online / Sync listo';
  } else if (!hasNetworkSignal && hasApiKey) {
    brixyStatusLabel = 'Offline (Aislado)';
  }

  return Object.freeze({
    foliarModelBadge: isModelReady ? 'Activo offline' : 'No cargado',
    brixyStatusLabel,
    canDiagnoseInField: isModelReady,
    lastCheckedAtIso: hoy
  });
}

export function validateAndMaskApiKey(rawInput, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const trimmed = String(rawInput ?? '').trim();
  if (trimmed.length < 12) {
    return Object.freeze({
      isValid: false,
      maskedPreview: '',
      updatedAtIso: hoy,
      errorMessage: 'La clave de API debe tener al menos 12 caracteres.'
    });
  }
  const suffix = trimmed.slice(-4);
  return Object.freeze({
    isValid: true,
    maskedPreview: `••••••••••••${suffix}`,
    updatedAtIso: hoy,
    errorMessage: null
  });
}

export function buildReferenceDrawerStateMap(
  dto,
  isCatalogExpanded,
  isApiSectionExpanded,
  hasNetwork,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const catalogById = {};
  const catalogOrderedIds = ['mildiu', 'oidio', 'botrytis', 'healthy'];

  for (const item of dto.diseaseCatalog ?? DEFAULT_DISEASE_CATALOG) {
    let semaphore;
    if (item.riskLevel === 'healthy') {
      semaphore = { bg: '#D4E990', fg: '#2F3B12', border: '#BDD86A', badge: item.severityLabel ?? 'Óptimo' };
    } else if (item.riskLevel === 'critical') {
      semaphore = { bg: '#FDECEA', fg: '#912018', border: '#F4B4AE', badge: item.severityLabel ?? 'Crítico' };
    } else {
      semaphore = { bg: '#FEF4E2', fg: '#7A4800', border: '#F5CF8A', badge: item.severityLabel ?? 'Alto' };
    }

    catalogById[item.id] = Object.freeze({
      id: item.id,
      commonName: item.commonName,
      scientificName: item.scientificName,
      symptoms: item.keyVisualSymptoms,
      leafSideFocus: item.leafSideFocus,
      semaphore: Object.freeze(semaphore),
      vectorIconKey: `leaf_pathology_${item.id}_vector`
    });
  }

  const tempMb = (Math.max(0, Number(dto.tempCacheSizeBytes ?? 0)) / 1048576).toFixed(1);
  const canClear = Number(dto.tempCacheSizeBytes ?? 0) > 0;
  const readiness = evaluateOfflineReadinessStatus(dto, hasNetwork, hoy);

  return Object.freeze({
    evaluatedAtIso: hoy,
    header: Object.freeze({
      brandTitle: 'Catálogo Cepal',
      returnButtonA11y: 'Cerrar menú',
      minTouchDp: 48
    }),
    isCatalogExpanded: Boolean(isCatalogExpanded),
    catalogById: Object.freeze(catalogById),
    catalogOrderedIds: Object.freeze(catalogOrderedIds),
    offlineDiagnostics: Object.freeze({
      foliarModel: Object.freeze({
        statusLabel: readiness.foliarModelBadge,
        version: dto.foliarModelStatus?.modelVersion ?? 'v2.4',
        isHealthy: readiness.canDiagnoseInField,
        checkedAtIso: hoy
      }),
      brixyConnection: Object.freeze({
        label: readiness.brixyStatusLabel,
        isOnline: Boolean(hasNetwork)
      }),
      storage: Object.freeze({
        savedReportsCount: dto.savedReportsCount ?? 4,
        savedReportsLabel: `${dto.savedReportsCount ?? 4} informes`,
        tempCacheSizeLabel: `${tempMb} MB`,
        canClearTempCache: canClear,
        clearButtonLabel: canClear ? 'Liberar caché temporal' : 'Caché liberada'
      })
    }),
    captureGuideSteps: Object.freeze(
      (dto.captureGuidelines ?? DEFAULT_CAPTURE_GUIDELINES).map((g, idx) =>
        Object.freeze({
          stepNumber: idx + 1,
          title: g.title,
          description: g.description,
          vectorIconKey: g.vectorIconKey
        })
      )
    ),
    supportAndApi: Object.freeze({
      supportActionLabel: 'Contactar soporte agronómico',
      supportVectorIconKey: 'lucide_headphones_vector',
      isApiExpanded: Boolean(isApiSectionExpanded),
      hasApiKeyConfigured: Boolean(dto.brixyConnectionStatus?.hasApiKeyConfigured)
    })
  });
}
