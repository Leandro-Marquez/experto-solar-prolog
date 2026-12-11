// Cliente HTTP del frontend. Centraliza las rutas de la API y sus tipos de respuesta.

import type { ApiHealth, DiagnosisResponse, InterviewResponse, KnowledgeRule, SolarComponent, Symptom } from '../types'

// request<T>: ejecuta una peticion JSON y convierte las respuestas HTTP fallidas en errores.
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

// Consulta el estado del servidor y del motor Prolog.
export function getHealth() {
  return request<ApiHealth>('/api/health')
}

// Obtiene el catalogo de sintomas que se puede seleccionar en el diagnostico manual.
export async function getSymptoms() {
  const data = await request<{ sintomas: Symptom[] }>('/api/sintomas')
  return data.sintomas
}

// Obtiene los componentes y sus relaciones desde la base de conocimientos.
export async function getComponents() {
  const data = await request<{ componentes: SolarComponent[] }>('/api/componentes')
  return data.componentes
}

// Envia los sintomas seleccionados y solicita un diagnostico con arbol de prueba.
export function runDiagnosis(symptoms: string[]) {
  return request<DiagnosisResponse>('/api/diagnostico', {
    method: 'POST',
    body: JSON.stringify({ sintomas: symptoms }),
  })
}

// Obtiene las reglas para el explorador de conocimiento.
export async function getRules() {
  const data = await request<{ reglas: KnowledgeRule[] }>('/api/reglas')
  return data.reglas
}


// Inicia una entrevista guiada; Prolog devuelve la primera pregunta necesaria.
export function startInterview() {
  return request<InterviewResponse>('/api/entrevista/iniciar', {
    method: 'POST',
    body: JSON.stringify({}),
  })
}

// Envia una respuesta y recibe la siguiente pregunta o los resultados finales.
export function answerInterview(answer: 'si' | 'no' | 'no_se') {
  return request<InterviewResponse>('/api/entrevista/responder', {
    method: 'POST',
    body: JSON.stringify({ respuesta: answer }),
  })
}

// Solicita la explicacion de por que el motor necesita el sintoma actual.
export async function explainInterviewQuestion() {
  const data = await request<{ explicacion: string }>('/api/entrevista/por_que')
  return data.explicacion
}
