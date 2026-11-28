import { z } from 'zod';
import { env } from '../config/env';
import { BadRequestError } from '../utils/errors';
import { PhytosanitaryService } from './phytosanitary.service';

export const aiAnalyzeRequestSchema = z.object({
  clientId: z.string().uuid('El clientId debe ser un UUID válido'),
  zoneId: z.string().uuid('El zoneId debe ser un UUID válido'),
  lotId: z.string().uuid('El lotId debe ser un UUID válido'),
  image_base64: z
    .string({ required_error: 'La imagen en base64 es obligatoria' })
    .min(10, 'La imagen en base64 no puede estar vacía'),
  evaluatedAt: z.string().datetime({ offset: true }).optional(),
  timezoneOffset: z.string().default('-04:00')
});

export const aiChatRequestSchema = z.object({
  question: z
    .string({ required_error: 'La pregunta agronómica es obligatoria' })
    .trim()
    .min(1, 'La pregunta no puede estar vacía'),
  history: z.array(z.record(z.unknown())).optional().default([])
});

export class AiIntegrationService {
  private static mapAiSeverityToRiskLevel(severity?: string): string {
    const s = (severity ?? '').toLowerCase();
    if (s.includes('crít') || s.includes('crit') || s.includes('sever')) return 'Crítico';
    if (s.includes('alt')) return 'Alto';
    if (s.includes('mod') || s.includes('medi')) return 'Medio';
    return 'Bajo';
  }

  /**
   * Invoca el endpoint POST /api/v1/analyze del motor IA en Cloud Run y persiste el dictamen en PostgreSQL.
   */
  public static async analyzeAndPersist(
    userId: string,
    input: z.infer<typeof aiAnalyzeRequestSchema>
  ) {
    const response = await fetch(env.AI_ENGINE_ANALYZE_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ image_base64: input.image_base64 })
    });

    const aiPayload = (await response.json()) as Record<string, any>;

    if (!response.ok || aiPayload.status === 'rejected') {
      throw new BadRequestError(
        aiPayload.reason || 'La imagen fue rechazada por las compuertas de control del motor IA',
        aiPayload
      );
    }

    const dictamen = aiPayload.clinical_dictamen ?? {};
    const foliar = aiPayload.foliar_analysis ?? {};
    const diseaseName =
      dictamen.pathogen_common_name ||
      dictamen.pathogen_scientific_name ||
      'Diagnóstico Foliar';
    const damagePct =
      typeof foliar.foliar_damage_percentage === 'number'
        ? foliar.foliar_damage_percentage
        : 0;
    const confidencePct = Math.min(100, Math.max(0, Math.round((100 - damagePct * 0.15) * 10) / 10));
    const riskLevel = this.mapAiSeverityToRiskLevel(dictamen.severity_level);
    const recipe = dictamen.treatment_recipe_20l
      ? ` Tratamiento 20L: ${dictamen.treatment_recipe_20l.commercial_product} (${dictamen.treatment_recipe_20l.dose_per_20l_backpack}).`
      : '';
    const verdict = `${dictamen.morphological_observations || diseaseName}.${recipe}`.trim();

    const { evaluation, isIdempotentHit } =
      await PhytosanitaryService.recordEvaluationIdempotent(userId, {
        clientId: input.clientId,
        zoneId: input.zoneId,
        lotId: input.lotId,
        diseaseName,
        confidencePct,
        riskLevel,
        verdict,
        evaluatedAt: input.evaluatedAt,
        timezoneOffset: input.timezoneOffset
      });

    return {
      aiResult: aiPayload,
      evaluation,
      idempotent: isIdempotentHit
    };
  }

  /**
   * Reenvía una consulta conversacional al asistente Brixy en Cloud Run (POST /api/v1/chat).
   */
  public static async askBrixyChat(input: z.infer<typeof aiChatRequestSchema>) {
    const response = await fetch(env.AI_ENGINE_CHAT_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        question: input.question,
        history: input.history ?? []
      })
    });

    const data = await response.json();
    if (!response.ok) {
      throw new BadRequestError('Error al consultar el motor conversacional IA', data);
    }
    return data;
  }
}
