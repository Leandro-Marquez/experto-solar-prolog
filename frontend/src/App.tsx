import { useState } from 'react'
import Sidebar from './components/Sidebar'
import Topbar from './components/Topbar'
import Overview from './pages/Overview'
import Placeholder from './pages/Placeholder'
import type { Page } from './types'

const pageInfo: Record<Page, { title: string; subtitle: string; description: string }> = {
  overview: { title: 'Resumen', subtitle: 'Una visión clara del estado de tu sistema solar.', description: '' },
  diagnosis: { title: 'Diagnóstico', subtitle: 'Identifica incidencias y encuentra posibles soluciones.', description: 'Aquí construiremos el asistente de diagnóstico paso a paso, conectado al motor de inferencia Prolog.' },
  installations: { title: 'Instalaciones', subtitle: 'Administra los sistemas solares que deseas analizar.', description: 'En este módulo podrás registrar instalaciones, inversores, paneles, baterías y conexiones.' },
  history: { title: 'Historial', subtitle: 'Consulta los análisis y eventos de tus instalaciones.', description: 'Aquí se mostrarán los diagnósticos anteriores, sus resultados y las recomendaciones emitidas.' },
}

export default function App() {
  const [activePage, setActivePage] = useState<Page>('overview')
  const current = pageInfo[activePage]

  return (
    <div className="app-shell">
      <Sidebar activePage={activePage} onNavigate={setActivePage} />
      <main className="main-area">
        <Topbar title={current.title} subtitle={current.subtitle} />
        <div className="page-content">
          {activePage === 'overview'
            ? <Overview onStartDiagnosis={() => setActivePage('diagnosis')} />
            : <Placeholder title={current.title} description={current.description} onBack={() => setActivePage('overview')} />}
        </div>
      </main>
    </div>
  )
}
