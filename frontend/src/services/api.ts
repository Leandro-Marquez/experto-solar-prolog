import type { ApiHealth, DiagnosisResult, SolarComponent, Symptom } from '../types'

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

export async function runDiagnosis(symptoms: string[]) {
  const data = await request<{ resultados: DiagnosisResult[] }>('/api/diagnostico', {
    method: 'POST',
    body: JSON.stringify({ sintomas: symptoms }),
  })
  return data.resultados
}
