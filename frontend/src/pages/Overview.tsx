import {
  ArrowUpRight, BatteryCharging, CircleAlert, ClipboardCheck, Gauge,
  Plus, Sun, Zap, ChevronRight, Activity, SearchCheck,
} from 'lucide-react'

interface OverviewProps {
  apiStatus: 'checking' | 'connected' | 'disconnected'
  onStartDiagnosis: () => void
}

export default function Overview({ apiStatus, onStartDiagnosis }: OverviewProps) {
  const connected = apiStatus === 'connected'
  const statusValue = apiStatus === 'checking' ? 'Comprobando' : connected ? 'Conectado' : 'Sin conexión'
  const statusDetail = connected ? 'API de SWI-Prolog disponible' : apiStatus === 'checking' ? 'Consultando el servidor local' : 'Inicia el servidor Prolog para conectar'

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
        <div className="banner-decoration">ES / 002</div>
      </section>

      <section className="section-block">
        <div className="section-heading">
          <div><span className="section-kicker">VISTA GENERAL</span><h2>Resumen del sistema</h2></div>
          <span className="updated-label"><i className={connected ? 'connected' : ''} /> {connected ? 'Datos del backend' : 'Esperando conexión'}</span>
        </div>
        <div className="metric-grid">
          <article className="metric-card">
            <div className="metric-icon blue"><Activity size={19} /></div>
            <div className="metric-label">ESTADO DEL MOTOR</div>
            <div className="metric-value">{statusValue}</div>
            <div className="metric-detail">{statusDetail}</div>
          </article>
          <article className="metric-card">
            <div className="metric-icon green"><ClipboardCheck size={19} /></div>
            <div className="metric-label">MOTOR DE INFERENCIA</div>
            <div className="metric-value">Prolog</div>
            <div className="metric-detail">Diagnósticos calculados en el backend</div>
          </article>
          <article className="metric-card">
            <div className="metric-icon amber"><CircleAlert size={19} /></div>
            <div className="metric-label">ESTADO DE LA INTEGRACIÓN</div>
            <div className="metric-value">{connected ? 'Operativa' : 'Pendiente'}</div>
            <div className="metric-detail">Comunicación local mediante HTTP y JSON</div>
          </article>
        </div>
      </section>

      <section className="lower-grid">
        <article className="content-card">
          <div className="card-heading">
            <div><span className="section-kicker">DIAGNÓSTICO</span><h3>Motor experto</h3></div>
            <button className="subtle-button" onClick={onStartDiagnosis}><Plus size={16} /> Nuevo análisis</button>
          </div>
          <div className="empty-state">
            <div className="empty-illustration"><Sun size={25} /></div>
            <strong>{connected ? 'El motor está listo' : 'Esperando al motor Prolog'}</strong>
            <p>{connected ? 'Puedes iniciar un diagnóstico seleccionando los síntomas observados en tu instalación.' : 'Inicia el servidor SWI-Prolog para habilitar los diagnósticos reales.'}</p>
            <button className="text-button" onClick={onStartDiagnosis}>Abrir diagnóstico <ChevronRight size={15} /></button>
          </div>
        </article>
        <article className="content-card">
          <div className="card-heading">
            <div><span className="section-kicker">INTEGRACIÓN</span><h3>Servicios locales</h3></div>
            <div className="more-button">API</div>
          </div>
          <div className="activity-empty">
            <div className="activity-icon"><Gauge size={21} /></div>
            <div><strong>Servidor HTTP de Prolog</strong><p>Puerto 8080 · /api/health</p></div>
          </div>
          <div className="activity-foot"><span>ESTADO DE CONEXIÓN</span><span>{connected ? 'ACTIVO' : 'INACTIVO'}</span></div>
        </article>
      </section>
      <div className="demo-notice"><span>i</span> La interfaz consulta el estado del backend local. Los diagnósticos se ejecutan en el motor Prolog, no en JavaScript.</div>
    </>
  )
}
