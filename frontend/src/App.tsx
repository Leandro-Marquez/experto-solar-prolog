// Componente raiz: coordina la navegacion, el estado de conexion con Prolog y el historial.


import { useEffect, useState } from 'react'
import { Sun } from 'lucide-react'
import Sidebar from './components/Sidebar'
import Topbar from './components/Topbar'
import Diagnosis from './pages/Diagnosis'
import History from './pages/History'
import Components from './pages/Components'
import Rules from './pages/Rules'
import {
  clearDiagnosisHistory,
  deleteDiagnosisHistoryEntry,
  getDiagnosisHistory,
  saveDiagnosisHistoryEntry,
} from './services/history'
import { getHealth } from './services/api'
import type { DiagnosisHistoryEntry, Page } from './types'

// Metadatos de encabezado para cada seccion de la aplicacion.
const pageInfo: Record<Page, { title: string; subtitle: string }> = {
  diagnosis: {
    title: 'Diagnóstico',
    subtitle: 'Identifica incidencias y encuentra posibles soluciones.',
  },
  history: {
    title: 'Historial',
    subtitle: 'Consulta los diagnósticos que has ejecutado.',
  },
  components: {
    title: 'Instalación solar',
    subtitle: 'Explora los componentes y sus relaciones dentro del sistema.',
  },
  rules: {
    title: 'Reglas de conocimiento',
    subtitle: 'Consulta las condiciones y conclusiones utilizadas por el motor Prolog.',
  },
}

// App: mantiene la navegacion, la conexion con la API y las operaciones del historial.
export default function App() {
  const [activePage, setActivePage] = useState<Page>('diagnosis')
  const [apiStatus, setApiStatus] = useState<'checking' | 'connected' | 'disconnected'>('checking')
  const [history, setHistory] = useState<DiagnosisHistoryEntry[]>(() => getDiagnosisHistory())
  const current = pageInfo[activePage]

  // Actualiza el estado de la aplicacion cuando una vista termina un diagnostico.
  const handleDiagnosisCompleted = (entry: DiagnosisHistoryEntry) => {
    try {
      setHistory(saveDiagnosisHistoryEntry(entry))
      return true
    } catch {
      return false
    }
  }

  // Elimina un registro y mantiene sincronizada la vista del historial.
  const handleDeleteHistoryEntry = (id: string) => {
    try {
      setHistory(deleteDiagnosisHistoryEntry(id))
    } catch {
      window.alert('No se pudo eliminar este registro del almacenamiento del navegador.')
    }
  }

  // Vacía el historial local y actualiza inmediatamente la interfaz.
  const handleClearHistory = () => {
    try {
      clearDiagnosisHistory()
      setHistory([])
    } catch {
      window.alert('No se pudo borrar el historial del almacenamiento del navegador.')
    }
  }

  // Comprueba periodicamente la disponibilidad de la API mientras la aplicacion esta abierta.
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
      <Sidebar
        activePage={activePage}
        onNavigate={setActivePage}
        apiStatus={apiStatus}
      />

      <main className="main-area">
        <Topbar title={current.title} subtitle={current.subtitle} />

        <div className="page-content">
          <div
            className={`page-transition ${activePage === 'history' ? 'history-transition' : 'diagnosis-transition'}`}
            key={activePage}
          >
            <div className="navigation-sun" aria-hidden="true">
              <Sun size={42} strokeWidth={1.3} />
            </div>

            {activePage === 'diagnosis' ? (
              <Diagnosis
                apiStatus={apiStatus}
                onDiagnosisCompleted={handleDiagnosisCompleted}
              />
            ) : activePage === 'history' ? (
              <History
                entries={history}
                onDelete={handleDeleteHistoryEntry}
                onClear={handleClearHistory}
              />
            ) : activePage === 'components' ? (
              <Components apiStatus={apiStatus} />
            ) : (
              <Rules apiStatus={apiStatus} />
            )}
          </div>
        </div>
      </main>
    </div>
  )
}
