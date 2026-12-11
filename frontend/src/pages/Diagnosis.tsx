// Flujo de diagnostico manual y entrevista guiada, con resultados y arbol de prueba.


import { useEffect, useMemo, useState } from 'react'
import {
  AlertTriangle,
  BatteryCharging,
  Cpu,
  CheckCircle2,
  ChevronDown,
  ChevronRight,
  LoaderCircle,
  HelpCircle,
  Search,
  SearchCheck,
  ShieldAlert,
  ShieldCheck,
  Sun,
  Zap,
} from 'lucide-react'
import { answerInterview, explainInterviewQuestion, getComponents, getSymptoms, runDiagnosis, startInterview } from '../services/api'
import type {
  DiagnosisHistoryEntry,
  DiagnosisResponse,
  DiagnosisResult,
  InterviewResponse,
  ProofNode,
  SolarComponent,
  Symptom,
} from '../types'

interface DiagnosisProps {
  apiStatus: 'checking' | 'connected' | 'disconnected'
  onDiagnosisCompleted: (entry: DiagnosisHistoryEntry) => boolean
}

// ProofTree: representa recursivamente hechos confirmados y reglas del arbol de prueba.
function ProofTree({ node, depth = 0 }: { node: ProofNode; depth?: number }) {
  if (node.tipo === 'hecho') {
    return (
      <div className="proof-node fact" style={{ marginLeft: depth * 15 }}>
        <CheckCircle2 size={14} />
        <span>Hecho confirmado: <strong>{node.sintoma}</strong></span>
      </div>
    )
  }

  return (
    <div className="proof-branch">
      <div className="proof-node rule" style={{ marginLeft: depth * 15 }}>
        <ChevronDown size={14} />
        <span>
          Regla <strong>{node.id}</strong>: concluye <strong>{node.conclusion}</strong>
        </span>
      </div>
      {(node.condiciones || []).map((child, index) => (
        <ProofTree key={`${node.id}-${index}`} node={child} depth={depth + 1} />
      ))}
    </div>
  )
}

const severityLabels: Record<string, string> = {
  critico: 'Crítico',
  advertencia: 'Advertencia',
  informativo: 'Informativo',
}

// Diagnosis: coordina la seleccion manual, la entrevista guiada y la presentacion de resultados.
export default function Diagnosis({
  apiStatus,
  onDiagnosisCompleted,
}: DiagnosisProps) {
  const [symptoms, setSymptoms] = useState<Symptom[]>([])
  const [components, setComponents] = useState<SolarComponent[]>([])
  const [affectedComponents, setAffectedComponents] = useState<string[]>([])
  const [selected, setSelected] = useState<string[]>([])
  const [query, setQuery] = useState('')
  const [results, setResults] = useState<DiagnosisResult[] | null>(null)
  const [loadingSymptoms, setLoadingSymptoms] = useState(true)
  const [loadingDiagnosis, setLoadingDiagnosis] = useState(false)
  const [interviewActive, setInterviewActive] = useState(false)
  const [interviewQuestion, setInterviewQuestion] = useState<{ id: string; descripcion: string } | null>(null)
  const [interviewLoading, setInterviewLoading] = useState(false)
  const [whyExplanation, setWhyExplanation] = useState('')
  const [whyLoading, setWhyLoading] = useState(false)
  const [error, setError] = useState('')

  // Guarda los resultados recibidos y crea la entrada correspondiente para el historial.
  const saveDiagnosis = (data: DiagnosisResponse) => {
    setResults(data.resultados)
    setAffectedComponents(data.componentes_afectados || [])

    const entry: DiagnosisHistoryEntry = {
      id: `${Date.now()}-${Math.random().toString(36).slice(2, 9)}`,
      createdAt: new Date().toISOString(),
      symptoms: (data.sintomas_confirmados || []).map(
        id =>
          symptoms.find(item => item.id === id) || {
            id,
            descripcion: id.replaceAll('_', ' '),
          },
      ),
      results: data.resultados,
    }

    if (!onDiagnosisCompleted(entry)) {
      setError(
        'El diagnóstico se completó, pero no se pudo guardar en el historial del navegador.',
      )
    }
  }

  const handleInterviewStep = (data: InterviewResponse) => {
    if (data.estado === 'pregunta' && data.pregunta) {
      setInterviewQuestion(data.pregunta)
      setWhyExplanation('')
      return
    }

    setInterviewActive(false)
    setInterviewQuestion(null)
    saveDiagnosis({
      resultados: data.resultados || [],
      componentes_afectados: data.componentes_afectados || [],
      sintomas_confirmados: data.sintomas_confirmados || [],
    })
  }

  const beginInterview = async () => {
    setInterviewLoading(true)
    setError('')
    setResults(null)
    setAffectedComponents([])
    setInterviewActive(true)
    setSelected([])
    setInterviewQuestion(null)
    setWhyExplanation('')

    try {
      handleInterviewStep(await startInterview())
    } catch (reason) {
      setInterviewActive(false)
      setError(reason instanceof Error ? reason.message : 'No se pudo iniciar la entrevista.')
    } finally {
      setInterviewLoading(false)
    }
  }

  const respondToInterview = async (answer: 'si' | 'no' | 'no_se') => {
    setInterviewLoading(true)
    setError('')

    try {
      handleInterviewStep(await answerInterview(answer))
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'No se pudo registrar la respuesta.')
    } finally {
      setInterviewLoading(false)
    }
  }

  const requestWhyExplanation = async () => {
    setWhyLoading(true)
    setWhyExplanation('')

    try {
      setWhyExplanation(await explainInterviewQuestion())
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'No se pudo obtener la explicación.')
    } finally {
      setWhyLoading(false)
    }
  }

  useEffect(() => {
    let active = true

    getComponents()
      .then(data => {
        if (active) setComponents(data)
      })
      .catch(() => {})

    getSymptoms()
      .then(data => {
        if (active) {
          setSymptoms(data)
          setError('')
        }
      })
      .catch(reason => {
        if (active) {
          setError(
            reason instanceof Error
              ? reason.message
              : 'No se pudo cargar la lista de síntomas.',
          )
        }
      })
      .finally(() => {
        if (active) setLoadingSymptoms(false)
      })

    return () => {
      active = false
    }
  }, [])

  const filteredSymptoms = useMemo(() => {
    const normalized = query.trim().toLocaleLowerCase()

    if (!normalized) return symptoms

    return symptoms.filter(
      item =>
        item.descripcion.toLocaleLowerCase().includes(normalized) ||
        item.id.toLocaleLowerCase().includes(normalized),
    )
  }, [symptoms, query])

  const toggleSymptom = (id: string) => {
    setInterviewActive(false)
    setInterviewQuestion(null)
    setSelected(current =>
      current.includes(id)
        ? current.filter(item => item !== id)
        : [...current, id],
    )
    setResults(null)
    setAffectedComponents([])
  }

  const submit = async () => {
    if (interviewActive) return

    setLoadingDiagnosis(true)
    setError('')
    setInterviewActive(false)
    setInterviewQuestion(null)
    setResults(null)
    setAffectedComponents([])

    try {
      const data = await runDiagnosis(selected)
      saveDiagnosis(data)
    } catch (reason) {
      setError(
        reason instanceof Error
          ? reason.message
          : 'No se pudo ejecutar el diagnóstico.',
      )
    } finally {
      setLoadingDiagnosis(false)
    }
  }

  return (
    <section className="diagnosis-layout">
      <div className="diagnosis-hero">
        <div className="welcome-content">
          <div className="banner-kicker">
            <span className="pulse-dot" />
            SISTEMA INTELIGENTE DE DIAGNÓSTICO
          </div>

          <h2>
            Tu instalación solar,
            <br />
            <em>bajo análisis.</em>
          </h2>

          <p>
            Analiza los síntomas de tu instalación, identifica posibles fallos
            y recibe recomendaciones técnicas fundamentadas en el motor experto Prolog.
          </p>
        </div>

        <div className={`api-pill ${apiStatus}`}>
          <span />
          {apiStatus === 'connected'
            ? 'Motor conectado'
            : apiStatus === 'checking'
              ? 'Comprobando motor'
              : 'Motor desconectado'}
        </div>

        <div className="solar-art" aria-hidden="true">
          <div className="orbit orbit-one" />
          <div className="orbit orbit-two" />

          <div className="sun-core">
            <Sun size={48} strokeWidth={1.2} />
          </div>

          <div className="panel-art">
            <div className="panel-grid">
              {Array.from({ length: 12 }).map((_, i) => (
                <span key={i} />
              ))}
            </div>
          </div>

          <div className="energy-line line-one" />
          <div className="energy-line line-two" />

          <div className="energy-node node-one">
            <Zap size={14} />
          </div>

          <div className="energy-node node-two">
            <BatteryCharging size={14} />
          </div>
        </div>
      </div>

      <div className="diagnosis-columns">
        <article className="content-card symptom-panel">
          <div className="card-heading">
            <div>
              <span className="section-kicker">PASO 1</span>
              <h3>Síntomas observados</h3>
            </div>
            <span className="selection-count">
              {selected.length} seleccionados
            </span>
          </div>

          <div className="symptom-search">
            <Search size={16} />
            <input
              value={query}
              onChange={event => setQuery(event.target.value)}
              placeholder="Buscar un síntoma..."
            />
          </div>

          {loadingSymptoms ? (
            <div className="inline-state">
              <LoaderCircle size={18} className="spin" />
              Cargando síntomas desde Prolog...
            </div>
          ) : (
            <div className="symptom-list">
              {filteredSymptoms.map(item => (
                <label
                  className={`symptom-option ${
                    selected.includes(item.id) ? 'selected' : ''
                  }`}
                  key={item.id}
                >
                  <input
                    type="checkbox"
                    checked={selected.includes(item.id)}
                    onChange={() => toggleSymptom(item.id)}
                  />

                  <span className="custom-check">
                    {selected.includes(item.id) ? '✓' : ''}
                  </span>

                  <span>
                    <strong>{item.descripcion}</strong>
                    <small>{item.id}</small>
                  </span>
                </label>
              ))}

              {filteredSymptoms.length === 0 && (
                <div className="inline-state">
                  No hay síntomas que coincidan con la búsqueda.
                </div>
              )}
            </div>
          )}

          <div className="symptom-actions">
            <button
              className="text-button"
              onClick={() => {
                setSelected([])
                setInterviewActive(false)
                setInterviewQuestion(null)
                setResults(null)
                setAffectedComponents([])
              }}
              disabled={selected.length === 0}
            >
              Limpiar selección
            </button>

            <button
              className="guided-button"
              onClick={beginInterview}
              disabled={apiStatus !== 'connected' || interviewLoading || loadingDiagnosis}
            >
              {interviewLoading ? <LoaderCircle size={15} className="spin" /> : <HelpCircle size={15} />}
              Entrevista guiada
            </button>

            <button
              className="primary-button"
              onClick={submit}
              disabled={
                apiStatus !== 'connected' ||
                loadingDiagnosis ||
                interviewLoading ||
                loadingSymptoms ||
                interviewActive
              }
            >
              {loadingDiagnosis ? (
                <LoaderCircle size={16} className="spin" />
              ) : (
                <SearchCheck size={16} />
              )}
              {interviewActive ? 'Diagnóstico al finalizar entrevista' : 'Ejecutar diagnóstico'}
              <ChevronRight size={15} />
            </button>
          </div>

          <p className="selection-hint">
            Puedes seleccionar síntomas manualmente o iniciar una entrevista. Al responder la última pregunta, Prolog ejecutará y mostrará el diagnóstico automáticamente.
          </p>

          {interviewActive && interviewQuestion && (
            <div className="interview-panel">
              <div className="interview-kicker">ENTREVISTA DE DIAGNÓSTICO</div>
              <strong>{interviewQuestion.descripcion}</strong>
              <div className="interview-actions">
                <button onClick={() => respondToInterview('si')} disabled={interviewLoading}>Sí</button>
                <button onClick={() => respondToInterview('no')} disabled={interviewLoading}>No</button>
                <button onClick={() => respondToInterview('no_se')} disabled={interviewLoading}>No lo sé</button>
              </div>
              <button className="why-button" onClick={requestWhyExplanation} disabled={whyLoading || interviewLoading}>
                {whyLoading ? <LoaderCircle size={14} className="spin" /> : <HelpCircle size={14} />}
                ¿Por qué me preguntas esto?
              </button>
              {whyExplanation && <p className="why-explanation">{whyExplanation}</p>}
            </div>
          )}
        </article>

        <article className="content-card results-panel">
          <div className="card-heading">
            <div>
              <span className="section-kicker">PASO 2</span>
              <h3>Resultados del análisis</h3>
            </div>
            <ShieldCheck size={19} color="#9bdfad" />
          </div>

          {error && (
            <div className="error-state">
              <AlertTriangle size={17} />
              <span>{error}</span>
            </div>
          )}

          {!results && !error && (
            <div className="result-empty">
              <div className="empty-illustration">
                <SearchCheck size={24} />
              </div>
              <strong>Esperando el análisis</strong>
              <p>
                Selecciona los síntomas y ejecuta el diagnóstico para consultar
                las conclusiones del motor Prolog.
              </p>
            </div>
          )}

          {results && results.length === 0 && (
            <div className="result-empty">
              <div className="empty-illustration">
                <ShieldCheck size={24} />
              </div>
              <strong>No se encontraron diagnósticos</strong>
              <p>
                Con los síntomas seleccionados no se pudo demostrar ninguna
                regla diagnóstica.
              </p>
            </div>
          )}

          {results && results.length > 0 && (
            <div className="results-list">
              <div className="results-summary">
                {results.length} diagnóstico(s) encontrado(s)
              </div>

              {affectedComponents.length > 0 && (
                <div className="affected-components">
                  <div className="affected-components-heading">
                    <span className="affected-components-icon">
                      <Cpu size={17} />
                    </span>
                    <div>
                      <strong>Componentes afectados</strong>
                      <small>
                        {affectedComponents.length} componente(s) relacionados con los resultados
                      </small>
                    </div>
                  </div>
                  <div className="affected-components-list">
                    {affectedComponents.map(id => {
                      const component = components.find(item => item.id === id)
                      return (
                        <span className="affected-component-chip" key={id}>
                          <Zap size={13} />
                          {component?.nombre || id.replaceAll('_', ' ')}
                        </span>
                      )
                    })}
                  </div>
                </div>
              )}

              {results.map(result => {
                const relatedComponents = components.filter(component =>
                  component.diagnosticos.some(diagnosis => diagnosis.id === result.id),
                )

                return (
                  <details
                    className={`diagnosis-result ${result.gravedad}`}
                    key={result.id}
                  >
                  <summary>
                    <span className="severity-icon">
                      {result.gravedad === 'critico' ? (
                        <ShieldAlert size={17} />
                      ) : (
                        <AlertTriangle size={17} />
                      )}
                    </span>

                    <span className="result-title">
                      <strong>{result.id.replaceAll('_', ' ')}</strong>
                      <small>
                        {severityLabels[result.gravedad] || result.gravedad}
                      </small>
                    </span>

                    <ChevronDown size={16} />
                  </summary>

                  <div className="result-body">
                    {relatedComponents.length > 0 && (
                      <div className="result-related-components">
                        <div className="result-related-heading">
                          <Cpu size={15} />
                          <strong>Componentes relacionados</strong>
                        </div>
                        <div className="result-related-list">
                          {relatedComponents.map(component => (
                            <span className="result-related-chip" key={component.id}>
                              <Zap size={12} />
                              {component.nombre}
                            </span>
                          ))}
                        </div>
                      </div>
                    )}

                    <div className="recommendation">
                      <strong>Recomendación</strong>
                      <p>{result.recomendacion}</p>
                    </div>

                    <details className="how-explanation">
                      <summary>¿Cómo se llegó a este diagnóstico?</summary>
                      <p>{result.explicacion_como}</p>
                    </details>

                    <div className="proof-heading">ÁRBOL DE PRUEBA</div>
                    <ProofTree node={result.prueba} />
                  </div>
                  </details>
                )
              })}
            </div>
          )}
        </article>
      </div>
    </section>
  )
}
