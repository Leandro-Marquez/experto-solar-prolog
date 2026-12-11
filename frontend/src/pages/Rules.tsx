import { useEffect, useState } from 'react'
import { AlertTriangle, BookOpen, CheckCircle2, ChevronDown, GitBranch, RefreshCw } from 'lucide-react'
import { getRules } from '../services/api'
import type { KnowledgeRule } from '../types'

interface RulesProps {
  apiStatus: 'checking' | 'connected' | 'disconnected'
}

const conditionLabels: Record<string, string> = {
  sintoma: 'Síntoma',
  diagnostico: 'Diagnóstico',
  inferencia: 'Inferencia',
}

export default function Rules({ apiStatus }: RulesProps) {
  const [rules, setRules] = useState<KnowledgeRule[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [expandedId, setExpandedId] = useState<string | null>(null)

  const loadRules = async () => {
    setLoading(true)
    setError('')
    try {
      const data = await getRules()
      setRules(data)
      setExpandedId(current => current && data.some(rule => rule.id === current) ? current : null)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudieron cargar las reglas.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { void loadRules() }, [])

  if (loading) return <section className="rules-page"><div className="rules-state"><RefreshCw size={22} className="spin" /><span>Cargando reglas de conocimiento...</span></div></section>

  if (error) return (
    <section className="rules-page">
      <div className="rules-state rules-error"><AlertTriangle size={24} /><strong>No se pudieron cargar las reglas</strong><span>{error}</span><button className="rules-retry" onClick={() => void loadRules()}>Reintentar</button></div>
    </section>
  )

  return (
    <section className="rules-page">
      <div className="rules-overview content-card">
        <div className="rules-overview-icon"><BookOpen size={25} /></div>
        <div className="rules-overview-copy"><span className="section-eyebrow">MOTOR DE INFERENCIA</span><h2>Base de conocimiento</h2><p>Explora las reglas que utiliza Prolog para relacionar condiciones y obtener conclusiones durante el diagnóstico.</p></div>
        <div className="rules-total"><strong>{rules.length}</strong><span>reglas</span></div>
      </div>

      {apiStatus !== 'connected' && <div className="rules-notice"><AlertTriangle size={16} /> La conexión con el motor no está disponible en este momento.</div>}

      <div className="rules-list">
        {rules.map((rule, index) => {
          const expanded = expandedId === rule.id
          return (
            <article className={`rule-card content-card ${expanded ? 'expanded' : ''}`} key={rule.id}>
              <button className="rule-card-toggle" onClick={() => setExpandedId(expanded ? null : rule.id)} aria-expanded={expanded}>
                <span className="rule-index">{String(index + 1).padStart(2, '0')}</span>
                <span className="rule-card-heading"><small>{rule.id.replaceAll('_', ' ')}</small><strong>{rule.conclusion.replaceAll('_', ' ')}</strong><span>{rule.condiciones.length} condiciones</span></span>
                <ChevronDown size={18} className="rule-chevron" />
              </button>
              {expanded && <div className="rule-details">
                <div className="rule-flow-heading"><GitBranch size={15} /><strong>Condiciones necesarias</strong></div>
                {rule.condiciones.length ? <div className="rule-condition-list">{rule.condiciones.map(condition => <div className="rule-condition" key={condition.id}><span className={`rule-condition-type ${condition.tipo}`}>{conditionLabels[condition.tipo] || condition.tipo}</span><span>{condition.descripcion}</span></div>)}</div> : <p className="rules-muted">Esta regla no declara condiciones adicionales.</p>}
                <div className="rule-conclusion"><CheckCircle2 size={16} /><div><small>CONCLUSIÓN</small><strong>{rule.conclusion.replaceAll('_', ' ')}</strong></div></div>
                <div className="rule-data-note"><CheckCircle2 size={14} /> Regla obtenida directamente de la base de conocimientos de Prolog.</div>
              </div>}
            </article>
          )
        })}
      </div>
    </section>
  )
}
