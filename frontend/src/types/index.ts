
export type Page = 'diagnosis' | 'history' | 'components' | 'rules'


export interface ApiHealth {
  estado: string
  sistema: string
  motor: string
}

export interface Symptom {
  id: string
  descripcion: string
}


export interface ComponentDiagnosis {
  id: string
  gravedad: 'critico' | 'advertencia' | 'informativo' | string
  recomendacion: string
}

export interface SolarComponent {
  id: string
  nombre: string
  sintomas: Symptom[]
  diagnosticos: ComponentDiagnosis[]
  conexiones: string[]
}

export interface ProofNode {
  tipo: 'hecho' | 'regla'
  sintoma?: string
  id?: string
  conclusion?: string
  condiciones?: ProofNode[]
}

export interface DiagnosisResponse {
  resultados: DiagnosisResult[]
  componentes_afectados: string[]
  sintomas_confirmados: string[]
}

export interface InterviewQuestion {
  id: string
  descripcion: string
}

export interface InterviewResponse {
  estado: 'pregunta' | 'completado'
  pregunta?: InterviewQuestion
  resultados?: DiagnosisResult[]
  componentes_afectados?: string[]
  sintomas_confirmados?: string[]
}

export interface DiagnosisResult {
  id: string
  gravedad: 'critico' | 'advertencia' | 'informativo' | string
  recomendacion: string
  prueba: ProofNode
  explicacion_como: string
}

export interface DiagnosisHistoryEntry {
  id: string
  createdAt: string
  symptoms: Symptom[]
  results: DiagnosisResult[]
}

export interface KnowledgeRuleCondition {
  id: string
  descripcion: string
  tipo: 'sintoma' | 'diagnostico' | 'inferencia' | string
}

export interface KnowledgeRule {
  id: string
  conclusion: string
  tipo_conclusion: 'diagnostico' | 'inferencia'
  condiciones: KnowledgeRuleCondition[]
}
