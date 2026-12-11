// Vista de la instalacion solar: componentes, sintomas, diagnosticos y conexiones.

import { useEffect, useMemo, useState } from 'react'
import { AlertTriangle, BatteryFull, Cable, CheckCircle2, ChevronDown, Cpu, Gauge, Network, PanelsTopLeft, Plug, RefreshCw, Sun, Zap } from 'lucide-react'
import { getComponents } from '../services/api'
import type { SolarComponent } from '../types'

interface ComponentsProps {
  apiStatus: 'checking' | 'connected' | 'disconnected'
}

const componentIcons: Record<string, typeof Sun> = {
  paneles: PanelsTopLeft,
  bateria: BatteryFull,
  inversor: Cpu,
  red: Plug,
  carga: Zap,
  configuracion: Gauge,
}

// Components: carga la arquitectura solar y permite inspeccionar cada componente.
export default function Components({ apiStatus }: ComponentsProps) {
  const [components, setComponents] = useState<SolarComponent[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [expandedId, setExpandedId] = useState<string | null>(null)

  const componentNames = useMemo(
    () => Object.fromEntries(components.map(component => [component.id, component.nombre])),
    [components],
  )

  // Solicita de nuevo los componentes y actualiza los estados de carga y error.
  const loadComponents = async () => {
    setLoading(true)
    setError('')
    try {
      const data = await getComponents()
      setComponents(data)
      setExpandedId(current => current && data.some(item => item.id === current) ? current : null)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudieron cargar los componentes.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void loadComponents()
  }, [])

  if (loading) {
    return <section className="components-page"><div className="components-state"><RefreshCw size={22} className="spin" /><span>Cargando instalación solar...</span></div></section>
  }

  if (error) {
    return (
      <section className="components-page">
        <div className="components-state components-error">
          <AlertTriangle size={24} />
          <strong>No se pudo cargar la instalación</strong>
          <span>{error}</span>
          <button className="components-retry" onClick={() => void loadComponents()}>Reintentar</button>
        </div>
      </section>
    )
  }

  return (
    <section className="components-page">
      <div className="components-overview content-card">
        <div className="components-overview-icon"><Network size={25} /></div>
        <div className="components-overview-copy">
          <span className="section-eyebrow">ARQUITECTURA DEL SISTEMA</span>
          <h2>Elementos de la instalación</h2>
          <p>Consulta qué función cumple cada elemento, qué síntomas se asocian a él y cómo se conecta con el resto del sistema.</p>
        </div>
        <div className="components-total"><strong>{components.length}</strong><span>componentes</span></div>
      </div>

      {apiStatus !== 'connected' && (
        <div className="components-notice"><AlertTriangle size={16} /> La conexión con el motor no está disponible en este momento.</div>
      )}

      <div className="components-grid">
        {components.map(component => {
          const Icon = componentIcons[component.id] || Cable
          const expanded = expandedId === component.id
          return (
            <article className={`component-card content-card ${expanded ? 'expanded' : ''}`} key={component.id}>
              <button className="component-card-toggle" onClick={() => setExpandedId(expanded ? null : component.id)} aria-expanded={expanded}>
                <span className="component-icon"><Icon size={22} /></span>
                <span className="component-card-heading"><strong>{component.nombre}</strong><small>{component.sintomas.length} síntomas asociados · {component.diagnosticos.length} diagnósticos</small></span>
                <ChevronDown size={18} className="component-chevron" />
              </button>
              {expanded && (
                <div className="component-details">
                  <div className="component-detail-block">
                    <h3>Síntomas asociados</h3>
                    {component.sintomas.length ? (
                      <div className="component-chip-list">{component.sintomas.map(symptom => <span className="component-chip" key={symptom.id}>{symptom.descripcion}</span>)}</div>
                    ) : <p className="component-muted">No hay síntomas asociados.</p>}
                  </div>
                  <div className="component-detail-block">
                    <h3>Diagnósticos relacionados</h3>
                    {component.diagnosticos.length ? (
                      <div className="component-diagnosis-list">{component.diagnosticos.map(diagnosis => (
                        <div className="component-diagnosis" key={diagnosis.id}>
                          <span className={`component-severity ${diagnosis.gravedad}`}>{diagnosis.gravedad}</span>
                          <div><strong>{diagnosis.id.replaceAll('_', ' ')}</strong><p>{diagnosis.recomendacion}</p></div>
                        </div>
                      ))}</div>
                    ) : <p className="component-muted">No hay diagnósticos relacionados.</p>}
                  </div>
                  <div className="component-detail-block">
                    <h3>Conectado con</h3>
                    <div className="component-chip-list">{component.conexiones.map(id => <span className="component-connection" key={id}><Cable size={13} />{componentNames[id] || id}</span>)}</div>
                  </div>
                  <div className="component-data-note"><CheckCircle2 size={14} /> Información obtenida directamente de la base de conocimientos.</div>
                </div>
              )}
            </article>
          )
        })}
      </div>
      <div className="components-footer"><Sun size={15} /> La configuración del inversor se representa como un elemento lógico, no como un componente físico.</div>
    </section>
  )
}
