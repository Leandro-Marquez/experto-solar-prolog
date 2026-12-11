# Experto Solar Prolog

Sistema experto para diagnosticar fallas en una instalacion solar domestica con inversor, baterias, paneles, cargas y conexion a la red. Proyecto de Programacion Declarativa con motor de inferencia en SWI-Prolog e interfaz web React + TypeScript.

Autor: Leandro Marquez Blanco (C-311).

## Funcionalidades

- Base de conocimientos con sintomas, diagnosticos, gravedad, recomendaciones, reglas por categoria y conclusiones intermedias.
- Motor propio de encadenamiento hacia atras que construye un arbol de prueba para cada diagnostico.
- Diagnostico manual a partir de sintomas seleccionados.
- Entrevista guiada que pregunta unicamente por los datos necesarios y recuerda respuestas `si`, `no` y `no se`.
- Explicaciones **Como** (reglas y condiciones que justifican un resultado) y **Por que** (motivo de la pregunta actual).
- Clasificacion de resultados por gravedad y relacion con los componentes de la instalacion.
- Explorador de componentes, conexiones y reglas de conocimiento.
- Historial local de diagnosticos en el navegador.
- Pruebas automaticas con PL-Unit.

## Requisitos

- SWI-Prolog instalado y accesible desde el `PATH`.
- Node.js LTS y npm.
- Windows para utilizar directamente el lanzador `Iniciar.bat`; los comandos tambien pueden ejecutarse manualmente en otros sistemas compatibles.

## Iniciar la aplicacion

La forma recomendada en Windows es ejecutar `Iniciar.bat` desde la raiz del proyecto. El script comprueba que SWI-Prolog y npm esten disponibles, compila el frontend, comprueba si la API ya responde, inicia el servidor Prolog si hace falta y abre el navegador en `http://localhost:8080`. Las dependencias de npm deben estar instaladas previamente.

Para iniciar los servicios manualmente:

1. Desde `frontend/`, instala dependencias con `npm install` y compila con `npm run build`.
2. Desde la raiz, ejecuta `swipl -s servidor.pl`.
3. Abre `http://localhost:8080`.

Para trabajar en modo desarrollo, inicia primero `swipl -s servidor.pl` y, en otra terminal, ejecuta desde `frontend/` `npm install` y `npm run dev`. Vite reenvia las solicitudes `/api` al servidor Prolog del puerto 8080.

## Secciones de la interfaz

| Seccion | Descripcion |
|---|---|
| Diagnostico | Seleccion manual de sintomas o entrevista guiada; resultados, gravedad, recomendaciones, componentes afectados y explicaciones. |
| Instalacion solar | Componentes de la instalacion, sintomas, diagnosticos asociados y conexiones. |
| Reglas de conocimiento | Consulta, busqueda y filtros por reglas de diagnostico e inferencia. |
| Historial | Diagnosticos guardados en el almacenamiento local del navegador, con sus sintomas y explicaciones. |

La entrevista guiada utiliza una unica sesion Prolog activa. Por tanto, esta version esta pensada para un usuario a la vez, no para entrevistas simultaneas de distintos usuarios. El historial, en cambio, se almacena por navegador mediante `localStorage`.

## Estructura del proyecto

```text
main.pl             Punto de entrada y carga de modulos Prolog
motor.pl            Meta-interprete y arboles de prueba
sesion.pl           Memoria de respuestas y entrevista
explicaciones.pl    Explicaciones Como y Por que
presentacion.pl     Formato de resultados en consola
menu.pl             Menu interactivo de consola
api.pl              Endpoints HTTP y conversion JSON
servidor.pl          Servidor HTTP y archivos del frontend
kb/                  Base de conocimientos
  sintomas.pl        Catalogo de sintomas
  diagnosticos.pl    Diagnosticos, gravedad y recomendaciones
  bateria.pl         Reglas relacionadas con baterias
  paneles.pl         Reglas relacionadas con paneles
  red.pl             Reglas relacionadas con la red electrica
  carga.pl           Reglas relacionadas con las cargas
  configuracion.pl   Reglas de configuracion
  inferencias.pl     Conclusiones intermedias encadenadas
  componentes.pl     Componentes, conexiones y asociaciones
tests/               Pruebas automatizadas PL-Unit
frontend/            Aplicacion React + TypeScript + Vite
  src/components/    Navegacion y encabezados comunes
  src/pages/         Diagnostico, historial, componentes y reglas
  src/services/      Comunicacion con API e historial local
  src/types/         Tipos compartidos de TypeScript
```

## API HTTP

El servidor escucha en el puerto `8080`. Las respuestas y solicitudes usan JSON.

| Metodo | Ruta | Funcion |
|---|---|---|
| `GET` | `/api/health` | Estado del servidor y del motor. |
| `GET` | `/api/sintomas` | Catalogo de sintomas. |
| `GET` | `/api/componentes` | Componentes, sintomas, diagnosticos y conexiones. |
| `GET` | `/api/reglas` | Reglas y condiciones de la base de conocimientos. |
| `POST` | `/api/diagnostico` | Diagnostico manual a partir de `{ "sintomas": ["bateria_baja"] }`. |
| `POST` | `/api/entrevista/iniciar` | Reinicia e inicia una entrevista guiada. |
| `POST` | `/api/entrevista/responder` | Recibe `{ "respuesta": "si" }`, `no` o `no_se`. |
| `GET` | `/api/entrevista/por_que` | Explica por que se formula la pregunta pendiente. |

El diagnostico devuelve resultados con gravedad, recomendacion, arbol de prueba y explicacion textual, ademas de los componentes afectados y los sintomas confirmados. La entrevista devuelve `estado: "pregunta"` mientras necesita informacion y `estado: "completado"` al finalizar con los resultados. Los errores de validacion se devuelven como JSON con estado HTTP 400.

## Uso directo de Prolog

Desde la raiz del repositorio, para abrir el menu de consola:

```bash
swipl -s main.pl -g iniciar -t halt
```

Para cargar el sistema en el interprete:

```bash
swipl -s main.pl
```

Ejemplo de diagnostico con sintomas conocidos:

```prolog
?- diagnosticar([bateria_baja, sin_red], Diagnosticos).
Diagnosticos = [riesgo_corte_por_bateria_baja].
```

Ejemplo de resultado detallado:

```prolog
?- diagnosticar_con_pruebas([bateria_baja, sin_red], Resultados).
```

Para consultar la explicacion de un resultado, se puede utilizar `explicar_como/1`. Durante el dialogo interactivo, `por que` permite consultar el contexto de la pregunta actual.

## Ampliar la base de conocimientos

1. Anadir el sintoma en `kb/sintomas.pl` y asociarlo a un componente mediante `sintoma_en/2` en `kb/componentes.pl`.
2. Anadir el diagnostico en `kb/diagnosticos.pl`, con gravedad y recomendacion, y asociarlo mediante `diagnostico_en/2`.
3. Crear una regla en el archivo de categoria correspondiente o en `kb/inferencias.pl` si depende de conclusiones intermedias.
4. Ejecutar la suite de pruebas para detectar referencias incompletas, ciclos y diagnosticos no alcanzables.

## Pruebas

Desde la raiz del proyecto:

```bash
swipl tests/correr.pl
```

La suite comprueba la consistencia de la base de conocimientos, el motor, los arboles de prueba, la memoria de respuestas, el dialogo, las explicaciones, la presentacion, los componentes, el menu, casos completos y regresiones de reglas y diagnosticos.

## Documentacion del codigo

Los modulos Prolog, las vistas y servicios de React, los tipos compartidos y la configuracion incluyen comentarios que describen su responsabilidad y los puntos principales de entrada. Este README sirve como guia de arquitectura, ejecucion, API y mantenimiento.
