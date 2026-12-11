// Vista auxiliar para secciones que aun no forman parte de las funciones principales.

import { ArrowLeft, Construction } from 'lucide-react'

interface PlaceholderProps {
  title: string
  description: string
  onBack: () => void
}

// Placeholder: presenta una seccion informativa y permite regresar a la vista anterior.
export default function Placeholder({ title, description, onBack }: PlaceholderProps) {
  return (
    <section className="placeholder-page">
      <div className="placeholder-icon"><Construction size={27} /></div>
      <span className="section-kicker">MÓDULO EN DESARROLLO</span>
      <h2>{title}</h2>
      <p>{description}</p>
      <button className="text-button" onClick={onBack}><ArrowLeft size={16} /> Volver al resumen</button>
    </section>
  )
}
