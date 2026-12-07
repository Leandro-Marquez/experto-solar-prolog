import { useEffect, useMemo, useState } from 'react'
import { AlertTriangle, CheckCircle2, ChevronDown, ChevronRight, LoaderCircle, Search, SearchCheck, ShieldAlert, ShieldCheck } from 'lucide-react'
import { getSymptoms, runDiagnosis } from '../services/api'
import type { DiagnosisHistoryEntry, DiagnosisResult, ProofNode, Symptom } from '../types'

interface DiagnosisProps {
  apiStatus: 'checking' | 'connected' | 'disconnected'
  onDiagnosisCompleted: (entry: DiagnosisHistoryEntry) => boolean
}

function ProofTree({ node, depth = 0 }: { node: ProofNode; depth?: number }) {
  if (node.tipo === 'hecho') {
    return <div className="proof-node fact" style={{ marginLeft: depth * 15 }}><CheckCircle2 size={14} /><span>Hecho confirmado: <strong>{node.sintoma}</strong></span></div>
  }

  return (
    <div className="proof-branch">
      <div className="proof-node rule" style={{ marginLeft: depth * 15 }}>
        <ChevronDown size={14} />
        <span>Regla <strong>{node.id}</strong>: concluye <strong>{node.conclusion}</strong></span>
      </div>
      {(node.condiciones || []).map((child, index) => <ProofTree key={`${node.id}-${index}`} node={child} depth={depth + 1} />)}
    </div>
  )
}

const severityLabels: Record<string, string> = {
  critico: 'Crítico',
  advertencia: 'Advertencia',
  informativo: 'Informativo',
}

export default function Diagnosis({ apiStatus, onDiagnosisCompleted }: DiagnosisProps) {
  const [symptoms, setSymptoms] = useState<Symptom[]>([])
  const [selected, setSelected] = useState<string[]>([])
  const [query, setQuery] = useState('')
  const [results, setResults] = useState<DiagnosisResult[] | null>(null)
  const [loadingSymptoms, setLoadingSymptoms] = useState(true)
  const [loadingDiagnosis, setLoadingDiagnosis] = useState(false)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true
    getSymptoms()
      .then(data => {
        if (active) {
          setSymptoms(data)
          setError('')
        }
      })
      .catch(reason => {
        if (active) setError(reason instanceof Error ? reason.message : 'No se pudo cargar la lista de síntomas.')
      })
      .finally(() => {
        if (active) setLoadingSymptoms(false)
      })
    return () => { active = false }
  }, [])

  const filteredSymptoms = useMemo(() => {
    const normalized = query.trim().toLocaleLowerCase()
    if (!normalized) return symptoms
    return symptoms.filter(item => item.descripcion.toLocaleLowerCase().includes(normalized) || item.id.toLocaleLowerCase().includes(normalized))
  }, [symptoms, query])

  const toggleSymptom = (id: string) => {
    setSelected(current => current.includes(id) ? current.filter(item => item !== id) : [...current, id])
    setResults(null)
  }

  const submit = async () => {
    setLoadingDiagnosis(true)
    setError('')
    setResults(null)
    try {
      const data = await runDiagnosis(selected)
      setResults(data)
      const entry: DiagnosisHistoryEntry = {
        id: `${Date.now()}-${Math.random().toString(36).slice(2, 9)}`,
        createdAt: new Date().toISOString(),
        symptoms: selected.map(id => symptoms.find(item => item.id === id) || { id, descripcion: id.replaceAll('_', ' ') }),
        results: data,
      }
      if (!onDiagnosisCompleted(entry)) setError('El diagnóstico se completó, pero no se pudo guardar en el historial del navegador.')
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'No se pudo ejecutar el diagnóstico.')
    } finally {
      setLoadingDiagnosis(false)
    }
  }

  return (
    <section className="diagnosis-layout">
      <div className="diagnosis-intro">
        <div><span className="section-kicker">MOTOR DE INFERENCIA PROLOG</span><h2>¿Qué está ocurriendo en tu instalación?</h2><p>Selecciona los síntomas que has observado. El motor Prolog evaluará sus reglas y devolverá los diagnósticos compatibles.</p></div>
        <div className={`api-pill ${apiStatus}`}><span /> {apiStatus === 'connected' ? 'Backend conectado' : apiStatus === 'checking' ? 'Comprobando backend' : 'Backend desconectado'}</div>
      </div>

      <div className="diagnosis-columns">
        <article className="content-card symptom-panel">
          <div className="card-heading">
            <div><span className="section-kicker">PASO 1</span><h3>Síntomas observados</h3></div>
            <span className="selection-count">{selected.length} seleccionados</span>
          </div>
          <div className="symptom-search"><Search size={16} /><input value={query} onChange={event => setQuery(event.target.value)} placeholder="Buscar un síntoma..." /></div>
          {loadingSymptoms ? <div className="inline-state"><LoaderCircle size={18} className="spin" /> Cargando síntomas desde Prolog...</div> : (
            <div className="symptom-list">
              {filteredSymptoms.map(item => (
                <label className={`symptom-option ${selected.includes(item.id) ? 'selected' : ''}`} key={item.id}>
                  <input type="checkbox" checked={selected.includes(item.id)} onChange={() => toggleSymptom(item.id)} />
                  <span className="custom-check">{selected.includes(item.id) ? '✓' : ''}</span>
                  <span><strong>{item.descripcion}</strong><small>{item.id}</small></span>
                </label>
              ))}
              {filteredSymptoms.length === 0 && <div className="inline-state">No hay síntomas que coincidan con la búsqueda.</div>}
            </div>
          )}
          <div className="symptom-actions">
            <button className="text-button" onClick={() => { setSelected([]); setResults(null) }} disabled={selected.length === 0}>Limpiar selección</button>
            <button className="primary-button" onClick={submit} disabled={apiStatus !== 'connected' || loadingDiagnosis || loadingSymptoms}>
              {loadingDiagnosis ? <LoaderCircle size={16} className="spin" /> : <SearchCheck size={16} />}
              Ejecutar diagnóstico <ChevronRight size={15} />
            </button>
          </div>
          <p className="selection-hint">Puedes seleccionar varios síntomas. Las condiciones no seleccionadas se consideran no confirmadas en esta primera versión.</p>
        </article>

        <article className="content-card results-panel">
          <div className="card-heading">
            <div><span className="section-kicker">PASO 2</span><h3>Resultados del análisis</h3></div>
            <ShieldCheck size={19} color="#9bdfad" />
          </div>
          {error && <div className="error-state"><AlertTriangle size={17} /><span>{error}</span></div>}
          {!results && !error && <div className="result-empty"><div className="empty-illustration"><SearchCheck size={24} /></div><strong>Esperando el análisis</strong><p>Selecciona los síntomas y ejecuta el diagnóstico para consultar las conclusiones del motor Prolog.</p></div>}
          {results && results.length === 0 && <div className="result-empty"><div className="empty-illustration"><ShieldCheck size={24} /></div><strong>No se encontraron diagnósticos</strong><p>Con los síntomas seleccionados no se pudo demostrar ninguna regla diagnóstica.</p></div>}
          {results && results.length > 0 && (
            <div className="results-list">
              <div className="results-summary">{results.length} diagnóstico(s) encontrado(s)</div>
              {results.map(result => (
                <details className={`diagnosis-result ${result.gravedad}`} key={result.id}>
                  <summary>
                    <span className="severity-icon">{result.gravedad === 'critico' ? <ShieldAlert size={17} /> : <AlertTriangle size={17} />}</span>
                    <span className="result-title"><strong>{result.id.replaceAll('_', ' ')}</strong><small>{severityLabels[result.gravedad] || result.gravedad}</small></span>
                    <ChevronDown size={16} />
                  </summary>
                  <div className="result-body">
                    <div className="recommendation"><strong>Recomendación</strong><p>{result.recomendacion}</p></div>
                    <div className="proof-heading">ÁRBOL DE PRUEBA</div>
                    <ProofTree node={result.prueba} />
                  </div>
                </details>
              ))}
            </div>
          )}
        </article>
      </div>
    </section>
  )
}
