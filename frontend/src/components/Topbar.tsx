import { Bell, CircleHelp, Search } from 'lucide-react'

interface TopbarProps {
  title: string
  subtitle: string
}

export default function Topbar({ title, subtitle }: TopbarProps) {
  return (
    <header className="topbar">
      <div className="page-heading">
        <div className="eyebrow">CENTRO DE CONTROL <span>/</span> {title.toUpperCase()}</div>
        <h1>{title}</h1><p>{subtitle}</p>
      </div>
      <div className="topbar-actions">
        <button className="icon-button" aria-label="Buscar"><Search size={18} /></button>
        <button className="icon-button" aria-label="Ayuda"><CircleHelp size={18} /></button>
        <button className="icon-button" aria-label="Notificaciones"><Bell size={18} /><i /></button>
        <div className="user-avatar">ES</div>
      </div>
    </header>
  )
}
