// Contratos TypeScript compartidos por las vistas, los servicios y las respuestas de Prolog.


// Identificador de las secciones que controla la navegacion principal.
export type Page = 'diagnosis' | 'history' | 'components' | 'rules'


// Datos basicos que confirma que la API y el motor Prolog estan activos.
export interface ApiHealth {
  estado: string
  sistema: string
  motor: string
}

// Identificador interno y descripcion legible de un sintoma de la base de conocimientos.
export interface Symptom {
  id: string
  descripcion: string
}


// Diagnostico asociado a un componente, con su nivel de gravedad y recomendacion.
export interface ComponentDiagnosis {
  id: string
  gravedad: 'critico' | 'advertencia' | 'informativo' | string
  recomendacion: string
}

// Componente fisico o funcional de la instalacion y sus relaciones conocidas.
export interface SolarComponent {
  id: string
  nombre: string
  sintomas: Symptom[]
  diagnosticos: ComponentDiagnosis[]
  conexiones: string[]
}

// Nodo recursivo del arbol de prueba: hecho confirmado o regla con sus condiciones.
export interface ProofNode {
  tipo: 'hecho' | 'regla'
  sintoma?: string
  id?: string
  conclusion?: string
  condiciones?: ProofNode[]
}

// Respuesta completa del endpoint de diagnostico manual.
export interface DiagnosisResponse {
  resultados: DiagnosisResult[]
  componentes_afectados: string[]
  sintomas_confirmados: string[]
}

// Pregunta de la entrevista guiada, vinculada a un sintoma concreto.
export interface InterviewQuestion {
  id: string
  descripcion: string
}

// Estado devuelto por la entrevista: pregunta pendiente o diagnostico completado.
export interface InterviewResponse {
  estado: 'pregunta' | 'completado'
  pregunta?: InterviewQuestion
  resultados?: DiagnosisResult[]
  componentes_afectados?: string[]
  sintomas_confirmados?: string[]
}

// Diagnostico individual con gravedad, recomendacion y explicacion del razonamiento.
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

// Condicion de una regla, clasificada como sintoma, diagnostico o inferencia.
// Regla del motor con su conclusion, tipo y lista ordenada de condiciones.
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
