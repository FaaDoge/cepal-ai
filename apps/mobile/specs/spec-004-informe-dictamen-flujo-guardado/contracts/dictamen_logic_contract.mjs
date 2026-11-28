// Contrato Puro Ejecutable — SPEC-004 (HU-04: Informe de Dictamen Integrado al Flujo de Historial y Guardado)

export const SAMPLE_MILDIU_DICTAMEN = Object.freeze({
  dictamenId: 'DIC-2026-0042',
  isSavedLocally: false,
  imagePath: 'assets/mocks/leaf_mildiu_sample.jpg',
  riskLevel: 'critico',
  riskBadgeLabel: 'Riesgo Alto',
  confidencePercent: 94,
  severityLevel: 'Crítica',
  AffectedFoliarAreaPercent: 35,
  blockName: 'Parcela Norte',
  lotName: 'Lote 4',
  analyzedAtIso: '2026-11-28T09:42:00-04:00',
  pathogenCommonName: 'Mildiu de la Vid',
  pathogenScientificName: 'Plasmopara viticola',
  causalAgentDescription:
    'Oomiceto endoparásito obligado que prolifera con lluvias o rocío persistente y temperaturas entre 18°C y 25°C.',
  observedSymptoms: Object.freeze([
    Object.freeze({
      title: 'Manchas aceitosas en el haz',
      detail: 'Lesiones translúcidas amarillo-verdosas delimitadas por las nervaduras foliares.'
    }),
    Object.freeze({
      title: 'Eflorescencia blanquecina en el envés',
      detail: 'Esporulación algodonosa activa bajo condiciones de alta humedad relativa.'
    })
  ]),
  agronomicManagementPlan: Object.freeze([
    Object.freeze({
      stepId: 'STEP-01',
      title: 'Aplicación de fungicida cúprico',
      instruction: 'Pulverización dirigida al envés foliar respetando dosis de etiqueta y plazo de seguridad.',
      isCompleted: false
    }),
    Object.freeze({
      stepId: 'STEP-02',
      title: 'Mejora de ventilación en parral',
      instruction: 'Deshoje selectivo en la zona de racimos para acelerar el secado del follaje.',
      isCompleted: false
    })
  ])
});

export function formatDictamenTimestampForField(analyzedAtIso, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const dayHoy = String(hoy).slice(0, 10);
  const dayAnalyzed = String(analyzedAtIso ?? hoy).slice(0, 10);
  const timePart = String(analyzedAtIso ?? hoy).slice(11, 16) || '09:42';
  const isFromToday = dayHoy === dayAnalyzed;

  return Object.freeze({
    isFromToday,
    formattedDateLabel: isFromToday ? `Hoy, ${timePart}` : `${dayAnalyzed}, ${timePart}`
  });
}

export function toggleManagementPlanStep(reportDto, stepId, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const nextSteps = (reportDto.agronomicManagementPlan ?? []).map((step) =>
    step.stepId === stepId
      ? Object.freeze({ ...step, isCompleted: !step.isCompleted })
      : step
  );

  return Object.freeze({
    ...reportDto,
    agronomicManagementPlan: Object.freeze(nextSteps),
    lastModifiedAtIso: hoy
  });
}

export function markDictamenAsSavedLocally(reportDto, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  return Object.freeze({
    ...reportDto,
    isSavedLocally: true,
    savedAtIso: hoy,
    saveStatusBadgeLabel: 'Dictamen guardado en historial local'
  });
}

export function buildBrixyContextFromDictamen(reportDto, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const location = `${reportDto.blockName} · ${reportDto.lotName}`;
  return Object.freeze({
    dictamenId: reportDto.dictamenId,
    pathogenCommonName: reportDto.pathogenCommonName,
    pathogenScientificName: reportDto.pathogenScientificName,
    riskLevel: reportDto.riskLevel,
    confidencePercent: reportDto.confidencePercent,
    severityLevel: reportDto.severityLevel,
    blockAndLotLabel: location,
    injectedAtIso: hoy,
    initialPromptText: `Analicé una hoja en ${location} con diagnóstico de ${reportDto.pathogenCommonName} (${reportDto.pathogenScientificName}, ${reportDto.confidencePercent}% de confianza, severidad ${reportDto.severityLevel}). ¿Qué tratamiento recomiendas?`
  });
}

export function buildDictamenReportStateMap(reportDto, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  let semaphore;
  if (reportDto.riskLevel === 'sana') {
    semaphore = { label: reportDto.riskBadgeLabel ?? 'Óptimo', bg: '#D4E990', fg: '#2F3B12', border: '#BDD86A' };
  } else if (reportDto.riskLevel === 'alerta') {
    semaphore = { label: reportDto.riskBadgeLabel ?? 'Alerta', bg: '#FEF4E2', fg: '#7A4800', border: '#F5CF8A' };
  } else {
    semaphore = { label: reportDto.riskBadgeLabel ?? 'Riesgo Alto', bg: '#FDECEA', fg: '#B42318', border: '#F4B4AE' };
  }

  const dateInfo = formatDictamenTimestampForField(reportDto.analyzedAtIso, hoy);
  const locationBadge = `${reportDto.blockName} · ${reportDto.lotName}`;

  const stepsById = {};
  const orderedStepIds = [];
  let completedCount = 0;

  for (const step of reportDto.agronomicManagementPlan ?? []) {
    if (step.isCompleted) completedCount++;
    orderedStepIds.push(step.stepId);
    stepsById[step.stepId] = Object.freeze({
      stepId: step.stepId,
      title: step.title ?? step.instruction,
      instruction: step.instruction,
      isCompleted: Boolean(step.isCompleted),
      minTouchDp: 48
    });
  }

  const totalSteps = orderedStepIds.length;
  const brixyContext = buildBrixyContextFromDictamen(reportDto, hoy);

  return Object.freeze({
    evaluatedAtIso: hoy,
    dictamenId: reportDto.dictamenId,
    navigationHeader: Object.freeze({
      backButtonLabel: 'Volver',
      backTargetSubView: 'HISTORY_LIST',
      persistenceBadge: reportDto.isSavedLocally ? 'Guardado en historial' : 'Vista previa · Sin guardar'
    }),
    imageHeaderCard: Object.freeze({
      imagePath: reportDto.imagePath,
      cacheWidthPx: 480,
      riskSemaphore: Object.freeze(semaphore),
      confidenceBadge: `${reportDto.confidencePercent}% de confianza`,
      locationBadge,
      dateTimeBadge: dateInfo.formattedDateLabel
    }),
    clinicalResults: Object.freeze({
      overline: 'DICTAMEN FITOSANITARIO',
      commonName: reportDto.pathogenCommonName,
      scientificName: reportDto.pathogenScientificName,
      confidenceMetric: Object.freeze({
        valuePercent: reportDto.confidencePercent,
        label: 'Confianza IA'
      }),
      severityMetric: Object.freeze({
        levelLabel: reportDto.severityLevel,
        label: 'Severidad'
      }),
      causalAgentDescription: reportDto.causalAgentDescription,
      observedSymptoms: reportDto.observedSymptoms
    }),
    managementPlan: Object.freeze({
      title: 'Plan de Manejo Agronómico',
      actionsCountBadge: `${totalSteps} acciones`,
      progressLabel: `${completedCount}/${totalSteps} verificados`,
      orderedStepIds: Object.freeze(orderedStepIds),
      stepsById: Object.freeze(stepsById)
    }),
    footerActions: Object.freeze({
      primaryBrixyButton: Object.freeze({
        label: 'Consultar a Brixy IA',
        bgColorHex: '#902C4E',
        fgColorHex: '#FFFFFF',
        targetTabIndex: 2,
        contextPayload: brixyContext
      }),
      saveLocalButton: Object.freeze({
        label: reportDto.isSavedLocally ? 'Guardado en Historial' : 'Guardar Dictamen',
        bgColorHex: '#D4E990',
        fgColorHex: '#2F3B12',
        isAlreadySaved: Boolean(reportDto.isSavedLocally)
      })
    })
  });
}
