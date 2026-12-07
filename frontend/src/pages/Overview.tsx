import {
  ArrowUpRight, BatteryCharging, CircleAlert, ClipboardCheck, Gauge,
  Plus, Sun, Zap, ChevronRight, Activity, SearchCheck,
} from 'lucide-react'

interface OverviewProps { onStartDiagnosis: () => void }

const metrics = [
  { label: 'ESTADO DEL SISTEMA', value: 'Sin conexión', detail: 'Conecta el motor Prolog para analizar', icon: Activity, tone: 'blue' },
  { label: 'DIAGNÓSTICOS', value: '—', detail: 'Todavía no hay análisis', icon: ClipboardCheck, tone: 'green' },
  { label: 'ALERTAS ACTIVAS', value: '—', detail: 'Esperando datos de instalación', icon: CircleAlert, tone: 'amber' },
]

export default function Overview({ onStartDiagnosis }: OverviewProps) {
  return (
    <>
      <section className="welcome-banner">
        <div className="welcome-content">
          <div className="banner-kicker"><span className="pulse-dot" /> PLATAFORMA DE DIAGNÓSTICO SOLAR</div>
          <h2>Tu instalación solar,<br /><em>bajo control.</em></h2>
          <p>Analiza el comportamiento de tu sistema, identifica posibles fallos y recibe recomendaciones técnicas fundamentadas.</p>
          <button className="primary-button" onClick={onStartDiagnosis}>
            <SearchCheck size={17} /> Iniciar diagnóstico <ArrowUpRight size={16} />
          </button>
        </div>
        <div className="solar-art" aria-hidden="true">
          <div className="orbit orbit-one" /><div className="orbit orbit-two" />
          <div className="sun-core"><Sun size={48} strokeWidth={1.2} /></div>
          <div className="panel-art"><div className="panel-grid">{Array.from({ length: 12 }).map((_, i) => <span key={i} />)}</div></div>
          <div className="energy-line line-one" /><div className="energy-line line-two" />
          <div className="energy-node node-one"><Zap size={14} /></div>
          <div className="energy-node node-two"><BatteryCharging size={14} /></div>
        </div>
        <div className="banner-decoration">ES / 001</div>
      </section>

      <section className="section-block">
        <div className="section-heading">
          <div><span className="section-kicker">VISTA GENERAL</span><h2>Resumen del sistema</h2></div>
          <span className="updated-label"><i /> Datos de demostración</span>
        </div>
        <div className="metric-grid">
          {metrics.map(({ label, value, detail, icon: Icon, tone }) => (
            <article className="metric-card" key={label}>
              <div className={`metric-icon ${tone}`}><Icon size={19} /></div>
              <div className="metric-label">{label}</div><div className="metric-value">{value}</div>
              <div className="metric-detail">{detail}</div>
            </article>
          ))}
        </div>
      </section>

      <section className="lower-grid">
        <article className="content-card">
          <div className="card-heading">
            <div><span className="section-kicker">ACTIVOS</span><h3>Instalaciones</h3></div>
            <button className="subtle-button"><Plus size={16} /> Nueva</button>
          </div>
          <div className="empty-state">
            <div className="empty-illustration"><Sun size={25} /></div>
            <strong>Aún no hay instalaciones</strong>
            <p>Cuando registres una instalación, podrás consultar sus componentes y realizar diagnósticos.</p>
            <button className="text-button">Conocer cómo funciona <ChevronRight size={15} /></button>
          </div>
        </article>
        <article className="content-card">
          <div className="card-heading">
            <div><span className="section-kicker">SEGUIMIENTO</span><h3>Actividad reciente</h3></div>
            <button className="more-button" aria-label="Más opciones">•••</button>
          </div>
          <div className="activity-empty">
            <div className="activity-icon"><Gauge size={21} /></div>
            <div><strong>Todo está por comenzar</strong><p>Los diagnósticos y eventos aparecerán aquí.</p></div>
          </div>
          <div className="activity-foot"><span>HISTORIAL DEL SISTEMA</span><span>0 EVENTOS</span></div>
        </article>
      </section>
      <div className="demo-notice"><span>i</span> Esta primera versión utiliza información de demostración. Todavía no está conectada al motor de inferencia Prolog.</div>
    </>
  )
}
