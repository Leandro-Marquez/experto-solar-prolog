// Historial local de diagnosticos, con sus sintomas, resultados y explicaciones.


import { useState } from 'react'
import {
  AlertTriangle, CalendarClock, CheckCircle2, ChevronDown,
  ClipboardList, ShieldAlert, ShieldCheck, Sun, Trash2, Zap,
} from 'lucide-react'
import type { DiagnosisHistoryEntry, ProofNode } from '../types'

interface HistoryProps {
  entries: DiagnosisHistoryEntry[]
  onDelete: (id: string) => void
  onClear: () => void
}

const severityLabels: Record<string, string> = {
  critico: 'Crítico',
  advertencia: 'Advertencia',
  informativo: 'Informativo',
}

// Convierte la fecha ISO del registro a una fecha y hora legibles en espanol.
function formatDate(value: string) {
  const date = new Date(value)

  if (Number.isNaN(date.getTime())) return 'Fecha no disponible'

  return new Intl.DateTimeFormat('es-PR', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(date)
}

// ProofTree: reconstruye visualmente el razonamiento almacenado con cada diagnostico.
function ProofTree({ node, depth = 0 }: { node: ProofNode; depth?: number }) {
  if (node.tipo === 'hecho') {
    return (
      <div className="proof-node fact" style={{ marginLeft: depth * 15 }}>
        <CheckCircle2 size={14} />
        <span>
          Hecho confirmado: <strong>{node.sintoma}</strong>
        </span>
      </div>
    )
  }

  return (
    <div className="proof-branch">
      <div className="proof-node rule" style={{ marginLeft: depth * 15 }}>
        <ChevronDown size={14} />
        <span>
          Regla <strong>{node.id}</strong>: concluye{' '}
          <strong>{node.conclusion}</strong>
        </span>
      </div>

      {(node.condiciones || []).map((child, index) => (
        <ProofTree
          key={`${node.id}-${index}`}
          node={child}
          depth={depth + 1}
        />
      ))}
    </div>
  )
}

// History: muestra, expande y permite eliminar registros del historial local.
export default function History({
  entries,
  onDelete,
  onClear,
}: HistoryProps) {
  const [expanded, setExpanded] = useState<string[]>([])

  const totalDiagnoses = entries.reduce(
    (total, entry) => total + entry.results.length,
    0,
  )

  const criticalDiagnoses = entries.reduce(
    (total, entry) =>
      total +
      entry.results.filter(result => result.gravedad === 'critico').length,
    0,
  )

  const toggleExpanded = (id: string) => {
    setExpanded(current =>
      current.includes(id)
        ? current.filter(item => item !== id)
        : [...current, id],
    )
  }

  const confirmClear = () => {
    if (window.confirm('¿Seguro que deseas eliminar todo el historial de diagnósticos?')) {
      onClear()
    }
  }

  return (
    <section className="history-layout">
      <div className="history-intro">
        <div>
          <span className="section-kicker history-kicker">
            <Sun size={13} />
            REGISTRO DE ACTIVIDAD
          </span>

          <h2>Historial de diagnósticos</h2>

          <p>
            Consulta los análisis realizados, los síntomas enviados al motor
            Prolog y las conclusiones obtenidas.
          </p>
        </div>

        {entries.length > 0 && (
          <button className="history-clear-button" onClick={confirmClear}>
            <Trash2 size={14} />
            Borrar historial
          </button>
        )}
      </div>

      <div className="history-metrics">
        <article className="history-metric-card">
          <span className="history-metric-icon">
            <CalendarClock size={17} />
          </span>

          <div>
            <strong>{entries.length}</strong>
            <span>Análisis realizados</span>
          </div>
        </article>

        <article className="history-metric-card">
          <span className="history-metric-icon green">
            <ClipboardList size={17} />
          </span>

          <div>
            <strong>{totalDiagnoses}</strong>
            <span>Diagnósticos encontrados</span>
          </div>
        </article>

        <article className="history-metric-card">
          <span className="history-metric-icon red">
            <ShieldAlert size={17} />
          </span>

          <div>
            <strong>{criticalDiagnoses}</strong>
            <span>Resultados críticos</span>
          </div>
        </article>
      </div>

      {entries.length === 0 ? (
        <div className="history-empty content-card">
          <div className="history-empty-sun">
            <Sun size={27} />
          </div>

          <strong>Tu historial está vacío</strong>

          <p>
            Cuando ejecutes un diagnóstico, se guardará automáticamente aquí
            junto con sus síntomas, resultados y árbol de prueba.
          </p>

          <span className="history-empty-decoration">
            <Zap size={13} />
            Cada análisis cuenta
          </span>
        </div>
      ) : (
        <div className="history-list">
          {entries.map((entry, index) => (
            <article
              className="history-entry content-card"
              key={entry.id}
            >
              <div className="history-entry-header">
                <div className="history-entry-title">
                  <span className="history-entry-number">
                    ANÁLISIS {String(entries.length - index).padStart(2, '0')}
                  </span>

                  <strong>{formatDate(entry.createdAt)}</strong>
                </div>

                <button
                  className="history-delete-button"
                  onClick={() => onDelete(entry.id)}
                  aria-label="Eliminar este diagnóstico"
                  title="Eliminar este diagnóstico"
                >
                  <Trash2 size={15} />
                </button>
              </div>

              <div className="history-symptoms">
                <span className="history-section-label">
                  SÍNTOMAS CONFIRMADOS
                </span>

                <div className="history-chip-list">
                  {entry.symptoms.length > 0 ? (
                    entry.symptoms.map(symptom => (
                      <span className="history-chip" key={symptom.id}>
                        {symptom.descripcion}
                      </span>
                    ))
                  ) : (
                    <span className="history-no-symptoms">
                      No se confirmaron síntomas
                    </span>
                  )}
                </div>
              </div>

              <div className="history-results-heading">
                <span className="history-section-label">RESULTADO</span>
                <span>{entry.results.length} diagnóstico(s)</span>
              </div>

              {entry.results.length === 0 ? (
                <div className="history-no-results">
                  <ShieldCheck size={16} />
                  No se encontraron diagnósticos para los síntomas seleccionados.
                </div>
              ) : (
                <div className="history-result-list">
                  {entry.results.map(result => {
                    const proofId = `${entry.id}:${result.id}`
                    const isExpanded = expanded.includes(proofId)

                    return (
                      <div
                        className={`history-result ${result.gravedad}`}
                        key={result.id}
                      >
                        <div className="history-result-main">
                          <span className="severity-icon">
                            {result.gravedad === 'critico' ? (
                              <ShieldAlert size={16} />
                            ) : result.gravedad === 'informativo' ? (
                              <ShieldCheck size={16} />
                            ) : (
                              <AlertTriangle size={16} />
                            )}
                          </span>

                          <div>
                            <strong>
                              {result.id.replaceAll('_', ' ')}
                            </strong>
                            <small>
                              {severityLabels[result.gravedad] || result.gravedad}
                            </small>
                          </div>
                        </div>

                        <p className="history-recommendation">
                          {result.recomendacion}
                        </p>

                        <button
                          className="history-proof-toggle"
                          onClick={() => toggleExpanded(proofId)}
                          aria-expanded={isExpanded}
                        >
                          {isExpanded
                            ? 'Ocultar explicación y árbol de prueba'
                            : 'Ver cómo se obtuvo el resultado'}

                          <ChevronDown
                            size={14}
                            className={isExpanded ? 'rotated' : ''}
                          />
                        </button>

                        {isExpanded && (
                          <div className="history-proof-tree">
                            {result.explicacion_como && (
                              <p className="history-how-explanation">{result.explicacion_como}</p>
                            )}
                            <ProofTree node={result.prueba} />
                          </div>
                        )}
                      </div>
                    )
                  })}
                </div>
              )}
            </article>
          ))}
        </div>
      )}
    </section>
  )
}
