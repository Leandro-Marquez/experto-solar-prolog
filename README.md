# Experto Solar

**Sistema experto para el diagnóstico de fallas en instalaciones solares domésticas**, desarrollado con Prolog y una interfaz web en React.

<p align="center">
  <img src="experto-solar-dashboard.webp" alt="Panel principal de Experto Solar" width="100%">
</p>

## Descripción

Experto Solar analiza los síntomas observados en una instalación solar y utiliza un motor de inferencia basado en encadenamiento hacia atrás para identificar posibles causas. Para cada diagnóstico presenta su gravedad, una recomendación técnica y la explicación del razonamiento utilizado.

El sistema combina una base de conocimientos en Prolog con una aplicación web que permite realizar diagnósticos, consultar los componentes de la instalación y explorar las reglas de conocimiento.

## Funcionalidades

- **Diagnóstico manual:** selección de los síntomas conocidos para obtener posibles causas.
- **Entrevista guiada:** el sistema formula preguntas según los datos que necesita y permite responder «Sí», «No» o «No lo sé».
- **Explicación «Cómo»:** muestra las reglas y condiciones que permitieron llegar a cada diagnóstico.
- **Explicación «Por qué»:** explica por qué el sistema formula una pregunta durante la entrevista.
- **Componentes de la instalación:** consulta de los componentes solares, sus conexiones y los síntomas o diagnósticos asociados.
- **Explorador de reglas:** consulta, búsqueda y filtrado de las reglas de la base de conocimientos.
- **Historial:** conserva los diagnósticos realizados en el navegador.
- **Clasificación por gravedad:** organiza los resultados en críticos, advertencias e informativos.
- **Árbol de prueba:** conserva la estructura de inferencias que respalda cada conclusión.

## Tecnologías

- **Motor experto:** SWI-Prolog.
- **Backend y API:** Prolog, usando las bibliotecas HTTP de SWI-Prolog.
- **Frontend:** React, TypeScript y Vite.
- **Estilos e iconografía:** CSS y Lucide React.

## Requisitos

Para ejecutar la aplicación se necesita:

- [SWI-Prolog](https://www.swi-prolog.org/) instalado y disponible en el `PATH`.
- [Node.js](https://nodejs.org/) con npm disponible en el `PATH`.
- Windows para utilizar el lanzador incluido (`Iniciar.bat`).

## Ejecución

1. Clona o descarga el repositorio.
2. Comprueba que SWI-Prolog y Node.js estén instalados.
3. Ejecuta `Iniciar.bat` desde la raíz del proyecto.
4. El lanzador compila el frontend, inicia el servidor Prolog y abre la aplicación en el navegador.

La aplicación queda disponible en:

```text
http://localhost:8080
```

El frontend también puede ejecutarse en modo desarrollo desde la carpeta `frontend`:

```bash
npm install
npm run dev
```

En ese modo, el servidor Prolog debe estar iniciado para que las peticiones a la API puedan responder.

## Estructura del proyecto

```text
experto-solar-prolog/
├── api.pl
├── servidor.pl
├── main.pl
├── motor.pl
├── sesion.pl
├── explicaciones.pl
├── presentacion.pl
├── menu.pl
├── kb/
│   ├── sintomas.pl
│   ├── diagnosticos.pl
│   ├── bateria.pl
│   ├── paneles.pl
│   ├── red.pl
│   ├── carga.pl
│   ├── configuracion.pl
│   ├── inferencias.pl
│   └── componentes.pl
├── tests/
│   └── ...
└── frontend/
    ├── src/
    └── package.json
```

## Base de conocimientos y motor de inferencia

La base de conocimientos contiene:

- 44 síntomas.
- 38 diagnósticos con gravedad y recomendación.
- 53 reglas distribuidas por categorías.
- 6 componentes principales de la instalación: paneles, baterías, inversor, red, cargas y configuración.

Las condiciones de una regla deben cumplirse para que se derive su conclusión. Las reglas también pueden utilizar conclusiones intermedias, por lo que una explicación puede contener varios niveles de inferencia.

## Pruebas

Desde la raíz del repositorio, ejecuta:

```bash
swipl tests/correr.pl
```

La suite utiliza PlUnit y comprueba la consistencia de la base de conocimientos, el motor de inferencia, las sesiones, las explicaciones, los casos de ejemplo y las regresiones.

## Uso desde Prolog

El sistema también conserva su modo interactivo de consola:

```bash
swipl -s main.pl -g iniciar -t halt
```

Para cargar el sistema y consultar sus predicados desde el intérprete:

```bash
swipl -s main.pl
```

Ejemplo de diagnóstico con síntomas conocidos:

```prolog
?- diagnosticar([bateria_baja, sin_red], Diagnosticos).
```

## Proyecto académico

Proyecto final de **Programación Declarativa**.

**Autor:** Leandro Marquez Blanco (C-311).
