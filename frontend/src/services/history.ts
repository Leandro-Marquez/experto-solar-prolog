// Persistencia del historial en localStorage; los registros permanecen en este navegador.

import type { DiagnosisHistoryEntry } from '../types'

// Clave unica con la que se identifica el historial dentro de localStorage.
const STORAGE_KEY = 'experto-solar:diagnosis-history'

// Lee el historial guardado; si el contenido no es valido, devuelve una lista vacia.
export function getDiagnosisHistory(): DiagnosisHistoryEntry[] {
  try {
    const stored = window.localStorage.getItem(STORAGE_KEY)
    if (!stored) return []
    const parsed: unknown = JSON.parse(stored)
    return Array.isArray(parsed) ? parsed as DiagnosisHistoryEntry[] : []
  } catch {
    return []
  }
}

// Guarda el diagnostico mas reciente al principio de la lista.
export function saveDiagnosisHistoryEntry(entry: DiagnosisHistoryEntry): DiagnosisHistoryEntry[] {
  const updated = [entry, ...getDiagnosisHistory()]
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(updated))
  return updated
}

// Elimina del almacenamiento el registro cuyo identificador coincide.
export function deleteDiagnosisHistoryEntry(id: string): DiagnosisHistoryEntry[] {
  const updated = getDiagnosisHistory().filter(entry => entry.id !== id)
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(updated))
  return updated
}

// Borra por completo la clave del historial del navegador.
export function clearDiagnosisHistory(): void {
  window.localStorage.removeItem(STORAGE_KEY)
}
