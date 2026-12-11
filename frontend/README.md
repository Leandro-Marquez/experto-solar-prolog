# Experto Solar — Interfaz

Interfaz web desarrollada con React, TypeScript y Vite. Se comunica con el motor experto SWI-Prolog mediante la API HTTP del proyecto.

## Requisitos

- Node.js LTS y npm.
- SWI-Prolog instalado y disponible en el `PATH`.

## Inicio recomendado

Desde la raiz del repositorio, ejecuta `Iniciar.bat`. El lanzador compila esta interfaz, comprueba si el servidor Prolog esta activo, lo inicia cuando es necesario y abre `http://localhost:8080`.

## Desarrollo de la interfaz

1. Inicia el servidor Prolog desde la raiz con `swipl -s servidor.pl`.
2. Abre otra terminal en esta carpeta.
3. Instala dependencias con `npm.cmd install` en PowerShell (o `npm install` en una terminal donde npm no tenga restricciones).
4. Ejecuta `npm.cmd run dev` y abre la direccion que indique Vite.

El proxy de Vite reenvia las rutas `/api` al servidor Prolog en `http://localhost:8080`.

## Secciones

- **Diagnostico:** seleccion manual de sintomas o entrevista guiada; muestra causas, gravedad, recomendaciones, componentes afectados y explicacion del razonamiento.
- **Instalacion solar:** consulta componentes, sintomas asociados, diagnosticos y conexiones.
- **Reglas de conocimiento:** explora, busca y filtra las reglas del motor.
- **Historial:** conserva en `localStorage` los diagnosticos de este navegador y permite consultar sus explicaciones.

El historial se guarda localmente en el navegador. La entrevista guiada utiliza una unica sesion Prolog activa; la aplicacion esta destinada a un usuario a la vez.
