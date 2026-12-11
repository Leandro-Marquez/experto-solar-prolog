import type { ApiHealth, DiagnosisResponse, InterviewResponse, KnowledgeRule, SolarComponent, Symptom } from '../types'

async function request<T>(path: string, options?: RequestInit): Promise<T> {
  const response = await fetch(path, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...options?.headers,
    },
  })

  const data = await response.json()

  if (!response.ok) {
    throw new Error(data.error || `Error HTTP ${response.status}`)
  }

  return data as T
}

export function getHealth() {
  return request<ApiHealth>('/api/health')
}

export async function getSymptoms() {
  const data = await request<{ sintomas: Symptom[] }>('/api/sintomas')
  return data.sintomas
}

export async function getComponents() {
  const data = await request<{ componentes: SolarComponent[] }>('/api/componentes')
  return data.componentes
}

export function runDiagnosis(symptoms: string[]) {
  return request<DiagnosisResponse>('/api/diagnostico', {
    method: 'POST',
    body: JSON.stringify({ sintomas: symptoms }),
  })
}

export async function getRules() {
  const data = await request<{ reglas: KnowledgeRule[] }>('/api/reglas')
  return data.reglas
}


export function startInterview() {
  return request<InterviewResponse>('/api/entrevista/iniciar', {
    method: 'POST',
    body: JSON.stringify({}),
  })
}

export function answerInterview(answer: 'si' | 'no' | 'no_se') {
  return request<InterviewResponse>('/api/entrevista/responder', {
    method: 'POST',
    body: JSON.stringify({ respuesta: answer }),
  })
}

export async function explainInterviewQuestion() {
  const data = await request<{ explicacion: string }>('/api/entrevista/por_que')
  return data.explicacion
}
