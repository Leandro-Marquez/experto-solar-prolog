export type Page = 'overview' | 'diagnosis' | 'installations' | 'history'

export interface ApiHealth {
  estado: string
  sistema: string
  motor: string
}

export interface Symptom {
  id: string
  descripcion: string
}

export interface ProofNode {
  tipo: 'hecho' | 'regla'
  sintoma?: string
  id?: string
  conclusion?: string
  condiciones?: ProofNode[]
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
