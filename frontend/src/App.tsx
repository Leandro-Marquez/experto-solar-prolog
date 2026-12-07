import { useEffect, useState } from 'react'
import Sidebar from './components/Sidebar'
import Topbar from './components/Topbar'
import Overview from './pages/Overview'
import Diagnosis from './pages/Diagnosis'
import Placeholder from './pages/Placeholder'
import { getHealth } from './services/api'
import type { Page } from './types'

const pageInfo: Record<Page, { title: string; subtitle: string; description: string }> = {
  overview: { title: 'Resumen', subtitle: 'Una visión clara del estado de tu sistema solar.', description: '' },
  diagnosis: { title: 'Diagnóstico', subtitle: 'Identifica incidencias y encuentra posibles soluciones.', description: '' },
  installations: { title: 'Instalaciones', subtitle: 'Administra los sistemas solares que deseas analizar.', description: 'En este módulo podrás registrar instalaciones, inversores, paneles, baterías y conexiones.' },
  history: { title: 'Historial', subtitle: 'Consulta los análisis y eventos de tus instalaciones.', description: 'Aquí se mostrarán los diagnósticos anteriores, sus resultados y las recomendaciones emitidas.' },
}

export default function App() {
  const [activePage, setActivePage] = useState<Page>('overview')
  const [apiStatus, setApiStatus] = useState<'checking' | 'connected' | 'disconnected'>('checking')
  const current = pageInfo[activePage]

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
              ? <Diagnosis apiStatus={apiStatus} />
              : <Placeholder title={current.title} description={current.description} onBack={() => setActivePage('overview')} />}
        </div>
      </main>
    </div>
  )
}
