// Encabezado comun de las paginas, con el titulo y la descripcion de la seccion activa.


interface TopbarProps {
  title: string
  subtitle: string
}

export default function Topbar({ title, subtitle }: TopbarProps) {
  return (
    <header className="topbar">
      <div className="page-heading">
        <div className="eyebrow">
          CENTRO DE CONTROL <span>/</span> {title.toUpperCase()}
        </div>
        <h1>{title}</h1>
        <p>{subtitle}</p>
      </div>
    </header>
  )
}
