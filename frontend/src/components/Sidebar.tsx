import {
  Activity, LayoutDashboard, SearchCheck, Sun, History, Settings2, Zap,
} from 'lucide-react'
import type { Page } from '../types'

interface SidebarProps {
  activePage: Page
  onNavigate: (page: Page) => void
  apiStatus: 'checking' | 'connected' | 'disconnected'
}

const items: { id: Page; label: string; icon: typeof LayoutDashboard }[] = [
  { id: 'overview', label: 'Resumen', icon: LayoutDashboard },
  { id: 'diagnosis', label: 'Diagnóstico', icon: SearchCheck },
  { id: 'installations', label: 'Instalaciones', icon: Sun },
  { id: 'history', label: 'Historial', icon: History },
]

const statusText = {
  checking: 'Comprobando conexión',
  connected: 'Conectado',
  disconnected: 'Sin conexión',
}

export default function Sidebar({ activePage, onNavigate, apiStatus }: SidebarProps) {
  return (
    <aside className="sidebar">
      <div className="brand">
        <div className="brand-mark"><Sun size={21} /></div>
        <div className="brand-copy"><strong>Experto Solar</strong><span>SISTEMA INTELIGENTE</span></div>
      </div>
      <div className="workspace-label">ESPACIO DE TRABAJO</div>
      <nav className="navigation" aria-label="Navegación principal">
        {items.map(({ id, label, icon: Icon }) => (
          <button key={id} className={`nav-item ${activePage === id ? 'active' : ''}`} onClick={() => onNavigate(id)}>
            <Icon size={18} /><span>{label}</span>
            {id === 'diagnosis' && <span className="nav-dot" />}
          </button>
        ))}
      </nav>
      <div className="sidebar-bottom">
        <div className="connection-card">
          <div className="connection-icon"><Activity size={16} /></div>
          <div><strong>Motor Prolog</strong><span><i className={`status-dot ${apiStatus}`} /> {statusText[apiStatus]}</span></div>
        </div>
        <button className="nav-item" onClick={() => onNavigate('overview')}><Settings2 size={18} /><span>Configuración</span></button>
        <div className="sidebar-version"><Zap size={13} /> Experto Solar <span>v0.2.0</span></div>
      </div>
    </aside>
  )
}
