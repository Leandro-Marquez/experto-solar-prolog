// Explorador de reglas de la base de conocimientos, con busqueda y filtros.

import { useEffect, useMemo, useState } from 'react'
import { AlertTriangle, BookOpen, CheckCircle2, ChevronDown, GitBranch, RefreshCw, Search, X } from 'lucide-react'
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

// Rules: carga las reglas, aplica busqueda y filtra por tipo de conclusion.
export default function Rules({ apiStatus }: RulesProps) {
  const [rules, setRules] = useState<KnowledgeRule[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [expandedId, setExpandedId] = useState<string | null>(null)
  const [search, setSearch] = useState('')
  const [typeFilter, setTypeFilter] = useState<'todos' | 'diagnostico' | 'inferencia'>('todos')

  // Calcula las reglas visibles segun el texto de busqueda y el filtro seleccionado.
  const filteredRules = useMemo(() => {
    const query = search.trim().toLocaleLowerCase()
    return rules.filter(rule => {
      const matchesType = typeFilter === 'todos' || rule.tipo_conclusion === typeFilter
      const searchable = [rule.id, rule.conclusion, ...rule.condiciones.flatMap(condition => [condition.id, condition.descripcion, condition.tipo])].join(' ').toLocaleLowerCase()
      return matchesType && (!query || searchable.includes(query))
    })
  }, [rules, search, typeFilter])

  // Recupera la base de reglas y restablece la seleccion expandida si ya no existe.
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

      <div className="rules-kind-guide content-card">
        <div className="rules-kind-item"><span className="rules-kind-dot diagnosis" /><div><strong>Reglas de diagnóstico</strong><span>Su conclusión corresponde a un diagnóstico definido en la base de conocimientos.</span></div></div>
        <div className="rules-kind-item"><span className="rules-kind-dot inference" /><div><strong>Reglas de inferencia</strong><span>Su conclusión es intermedia: puede servir como condición para que otra regla llegue a un diagnóstico.</span></div></div>
      </div>

      <div className="rules-toolbar content-card">
        <label className="rules-search">
          <Search size={17} />
          <input value={search} onChange={event => setSearch(event.target.value)} placeholder="Buscar por regla, conclusión o condición..." aria-label="Buscar reglas" />
          {search && <button type="button" onClick={() => setSearch('')} aria-label="Limpiar búsqueda"><X size={15} /></button>}
        </label>
        <select className="rules-filter" value={typeFilter} onChange={event => setTypeFilter(event.target.value as typeof typeFilter)} aria-label="Filtrar por tipo de conclusión">
          <option value="todos">Todas las reglas</option>
          <option value="diagnostico">Reglas de diagnóstico</option>
          <option value="inferencia">Reglas de inferencia</option>
        </select>
        <span className="rules-match-count">{filteredRules.length} de {rules.length} reglas</span>
      </div>

      <div className="rules-list">
        {filteredRules.length ? filteredRules.map((rule, index) => {
          const expanded = expandedId === rule.id
          return (
            <article className={`rule-card content-card ${expanded ? 'expanded' : ''}`} key={rule.id}>
              <button className="rule-card-toggle" onClick={() => setExpandedId(expanded ? null : rule.id)} aria-expanded={expanded}>
                <span className="rule-index">{String(index + 1).padStart(2, '0')}</span>
                <span className="rule-card-heading"><small>{rule.id.replaceAll('_', ' ')}</small><strong>{rule.conclusion.replaceAll('_', ' ')}</strong><span>{rule.condiciones.length} condiciones · {rule.tipo_conclusion === 'diagnostico' ? 'Diagnóstico' : 'Inferencia intermedia'}</span></span>
                <ChevronDown size={18} className="rule-chevron" />
              </button>
              {expanded && <div className="rule-details">
                <div className="rule-flow-heading"><GitBranch size={15} /><strong>Condiciones necesarias</strong></div>
                <p className="rule-explanation">La regla se cumple cuando se satisfacen todas las condiciones que aparecen debajo. Las condiciones marcadas como inferencia son conclusiones intermedias que otra regla puede haber deducido previamente.</p>
                {rule.condiciones.length ? <div className="rule-condition-list">{rule.condiciones.map(condition => <div className="rule-condition" key={condition.id}><span className={`rule-condition-type ${condition.tipo}`}>{conditionLabels[condition.tipo] || condition.tipo}</span><span>{condition.descripcion}</span></div>)}</div> : <p className="rules-muted">Esta regla no declara condiciones adicionales.</p>}
                <div className={`rule-conclusion ${rule.tipo_conclusion}`}><CheckCircle2 size={16} /><div><small>{rule.tipo_conclusion === 'diagnostico' ? 'DIAGNÓSTICO OBTENIDO' : 'CONCLUSIÓN INTERMEDIA'}</small><strong>{rule.conclusion.replaceAll('_', ' ')}</strong></div></div>
                <div className="rule-data-note"><CheckCircle2 size={14} /> Regla obtenida directamente de la base de conocimientos de Prolog.</div>
              </div>}
            </article>
          )
        }) : <div className="rules-empty content-card"><Search size={22} /><strong>No se encontraron reglas</strong><span>Prueba con otro término o cambia el filtro seleccionado.</span><button type="button" onClick={() => { setSearch(''); setTypeFilter('todos') }}>Limpiar filtros</button></div>}
      </div>
    </section>
  )
}
