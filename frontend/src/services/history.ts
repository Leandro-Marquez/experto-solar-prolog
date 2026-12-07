import type { DiagnosisHistoryEntry } from '../types'

const STORAGE_KEY = 'experto-solar:diagnosis-history'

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

export function saveDiagnosisHistoryEntry(entry: DiagnosisHistoryEntry): DiagnosisHistoryEntry[] {
  const updated = [entry, ...getDiagnosisHistory()]
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(updated))
  return updated
}

export function deleteDiagnosisHistoryEntry(id: string): DiagnosisHistoryEntry[] {
  const updated = getDiagnosisHistory().filter(entry => entry.id !== id)
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(updated))
  return updated
}

export function clearDiagnosisHistory(): void {
  window.localStorage.removeItem(STORAGE_KEY)
}
