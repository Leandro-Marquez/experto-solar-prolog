import { useEffect, useState } from 'react'
import Sidebar from './components/Sidebar'
import Topbar from './components/Topbar'
import Overview from './pages/Overview'
import Diagnosis from './pages/Diagnosis'
import Placeholder from './pages/Placeholder'
import History from './pages/History'
import { clearDiagnosisHistory, deleteDiagnosisHistoryEntry, getDiagnosisHistory, saveDiagnosisHistoryEntry } from './services/history'
import { getHealth } from './services/api'
import type { DiagnosisHistoryEntry, Page } from './types'

const pageInfo: Record<Page, { title: string; subtitle: string; description: string }> = {
  overview: { title: 'Resumen', subtitle: 'Una visión clara del estado de tu sistema solar.', description: '' },
  diagnosis: { title: 'Diagnóstico', subtitle: 'Identifica incidencias y encuentra posibles soluciones.', description: '' },
  installations: { title: 'Instalaciones', subtitle: 'Administra los sistemas solares que deseas analizar.', description: 'En este módulo podrás registrar instalaciones, inversores, paneles, baterías y conexiones.' },
  history: { title: 'Historial', subtitle: 'Consulta los diagnósticos que has ejecutado.', description: 'Consulta los análisis realizados y sus resultados.' },
}

export default function App() {
  const [activePage, setActivePage] = useState<Page>('overview')
  const [apiStatus, setApiStatus] = useState<'checking' | 'connected' | 'disconnected'>('checking')
  const [history, setHistory] = useState<DiagnosisHistoryEntry[]>(() => getDiagnosisHistory())
  const current = pageInfo[activePage]

  const handleDiagnosisCompleted = (entry: DiagnosisHistoryEntry) => {
    try {
      setHistory(saveDiagnosisHistoryEntry(entry))
      return true
    } catch {
      return false
    }
  }

  const handleDeleteHistoryEntry = (id: string) => {
    try {
      setHistory(deleteDiagnosisHistoryEntry(id))
    } catch {
      window.alert('No se pudo eliminar este registro del almacenamiento del navegador.')
    }
  }

  const handleClearHistory = () => {
    try {
      clearDiagnosisHistory()
      setHistory([])
    } catch {
      window.alert('No se pudo borrar el historial del almacenamiento del navegador.')
    }
  }

  useEffect(() => {
    let active = true

    const checkConnection = async () => {
      try {
        await getHealth()
        if (active) setApiStatus('connected')
      } catch {
        if (active) setApiStatus('disconnected')
      }
    }

    checkConnection()
    const timer = window.setInterval(checkConnection, 5000)

    return () => {
      active = false
      window.clearInterval(timer)
    }
  }, [])

  return (
    <div className="app-shell">
      <Sidebar activePage={activePage} onNavigate={setActivePage} apiStatus={apiStatus} />
      <main className="main-area">
        <Topbar title={current.title} subtitle={current.subtitle} />
        <div className="page-content">
          {activePage === 'overview'
            ? <Overview apiStatus={apiStatus} onStartDiagnosis={() => setActivePage('diagnosis')} />
            : activePage === 'diagnosis'
              ? <Diagnosis apiStatus={apiStatus} onDiagnosisCompleted={handleDiagnosisCompleted} />
              : activePage === 'history'
                ? <History entries={history} onDelete={handleDeleteHistoryEntry} onClear={handleClearHistory} />
                : <Placeholder title={current.title} description={current.description} onBack={() => setActivePage('overview')} />}
        </div>
      </main>
    </div>
  )
}
