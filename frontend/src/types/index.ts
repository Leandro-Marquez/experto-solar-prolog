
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
}

export interface DiagnosisResult {
  id: string
  gravedad: 'critico' | 'advertencia' | 'informativo' | string
  recomendacion: string
  prueba: ProofNode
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
