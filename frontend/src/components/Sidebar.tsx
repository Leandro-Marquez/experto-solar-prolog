// Navegacion principal y estado visual de la conexion con el servidor Prolog.


import {
  SearchCheck,
  Sun,
  History,
  Zap,
  Network,
  BookOpen,
} from 'lucide-react'
import type { Page } from '../types'

interface SidebarProps {
  activePage: Page
  onNavigate: (page: Page) => void
  apiStatus: 'checking' | 'connected' | 'disconnected'
}

// Elementos disponibles en la navegacion lateral.
const items: { id: Page; label: string; icon: typeof SearchCheck }[] = [
  { id: 'diagnosis', label: 'Diagnóstico', icon: SearchCheck },
  { id: 'history', label: 'Historial', icon: History },
  { id: 'components', label: 'Instalación solar', icon: Network },
  { id: 'rules', label: 'Reglas de conocimiento', icon: BookOpen },
]

const statusText = {
  checking: 'Comprobando conexión',
  connected: 'Motor conectado',
  disconnected: 'Motor desconectado',
}

export default function Sidebar({
  activePage,
  onNavigate,
  apiStatus,
}: SidebarProps) {
  return (
    <aside className="sidebar">
      <div className="brand">
        <div className="brand-mark solar-brand-mark">
          <Sun size={22} />
        </div>

        <div className="brand-copy">
          <strong>Experto Solar</strong>
          <span>SISTEMA INTELIGENTE</span>
        </div>
      </div>

      <div className="workspace-label">ESPACIO DE TRABAJO</div>

      <nav className="navigation" aria-label="Navegación principal">
        {items.map(({ id, label, icon: Icon }) => (
          <button
            key={id}
            className={`nav-item ${activePage === id ? 'active' : ''}`}
            onClick={() => onNavigate(id)}
            aria-current={activePage === id ? 'page' : undefined}
          >
            <Icon size={18} />
            <span>{label}</span>
            {activePage === id && <span className="nav-active-indicator" />}
          </button>
        ))}
      </nav>

      <div className="sidebar-bottom">
        <div
          className={`motor-status ${apiStatus}`}
          title={statusText[apiStatus]}
          aria-label={statusText[apiStatus]}
        >
          <i className={`status-dot ${apiStatus}`} />
          <span>Prolog</span>
        </div>

        <div className="sidebar-version">
          <Zap size={13} />
          Experto Solar
          <span>v0.2.0</span>
        </div>
      </div>
    </aside>
  )
}
