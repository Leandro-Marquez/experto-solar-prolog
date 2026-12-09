# Experto Solar (Prolog)

Sistema experto para diagnosticar fallas en una instalacion solar domestica con inversor, baterias, paneles y conexion a la red. Proyecto final de Programacion Declarativa.

Autor: Leandro Marquez Blanco (C-311).

## Que hace

A partir de los sintomas observados, el sistema deduce las causas probables mediante encadenamiento hacia atras, indica su gravedad, recomienda que hacer y conserva el arbol de prueba de cada conclusion. Si faltan datos, los pregunta al usuario una sola vez y recuerda las respuestas.

## Estado del proyecto

| Funcionalidad | Estado |
|---|---|
| Base de conocimientos: 44 sintomas, 38 diagnosticos con gravedad y recomendacion, 53 reglas | Hecho |
| Categorias de reglas: bateria, paneles, red, carga y configuracion | Hecho (todas las categorias ampliadas) |
| Meta-interprete propio con encadenamiento hacia atras | Hecho |
| Arbol de prueba de cada diagnostico | Hecho |
| Conclusiones intermedias encadenadas (reglas que usan la conclusion de otras reglas) | Hecho |
| Dialogo con el usuario solo para los datos que faltan, con memoria (si / no / no se) | Hecho |
| Pruebas automaticas con plunit: consistencia de la KB, motor, explicaciones, menu, casos de ejemplo y regresion | Hecho |
| Orden de los diagnosticos por gravedad (criticos primero) | Hecho |
| Validacion de los sintomas recibidos | Hecho |
| Componentes de la instalacion, sus conexiones y el componente de cada sintoma y diagnostico | Hecho |
| Explicacion "como": el arbol de prueba en texto | Hecho |
| Explicacion "por que" durante las preguntas | Hecho |
| Menu interactivo (preguntas, sintomas conocidos, componentes y reglas) | Hecho |
| Casos de ejemplo completos como pruebas automaticas | Hecho |
| Comentarios en todo el codigo | Pendiente (ultimo paso) |

## Estructura

```
main.pl            carga todo el sistema
motor.pl           meta-interprete y predicados de diagnostico
sesion.pl          memoria de respuestas y dialogo con el usuario
explicaciones.pl   explicaciones del razonamiento (como y por que)
presentacion.pl    formato de los resultados (gravedad, componente y recomendacion)
menu.pl            menu interactivo (iniciar/0)
kb/
  sintomas.pl      sintoma(Id, Descripcion)
  diagnosticos.pl  diagnostico(Id, Gravedad, Recomendacion)
  bateria.pl       regla(IdRegla, Conclusion, Condiciones)
  paneles.pl       regla(IdRegla, Conclusion, Condiciones)
  red.pl           regla(IdRegla, Conclusion, Condiciones)
  carga.pl         regla(IdRegla, Conclusion, Condiciones)
  configuracion.pl regla(IdRegla, Conclusion, Condiciones)
  inferencias.pl   reglas que encadenan conclusiones intermedias
  componentes.pl   componentes, conexiones y componente de cada sintoma y diagnostico
tests/             pruebas plunit (ayudas.pl reune las utilidades comunes)
```

## Uso

Desde la raiz del repositorio, para abrir el menu interactivo:

```
swipl -s main.pl -g iniciar -t halt
```

El menu permite diagnosticar respondiendo preguntas, diagnosticar indicando los sintomas conocidos (separados por comas), ver los componentes con sus sintomas y ver las reglas. Despues de cada diagnostico se puede pedir como se llego a cualquier causa escribiendo su numero.

Tambien se puede trabajar directamente con los predicados desde el interprete:

```
swipl -s main.pl
```

Diagnostico con los sintomas ya conocidos:

```prolog
?- diagnosticar([bateria_baja, sin_red], Diagnosticos).
Diagnosticos = [riesgo_corte_por_bateria_baja].
```

Si la lista contiene un sintoma que no existe, se lanza `existence_error(sintoma, Sintoma)` y la sesion no se modifica.

Con gravedad, recomendacion y arbol de prueba:

```prolog
?- diagnosticar_con_pruebas([bateria_baja, sin_red], Resultados).
Resultados = [resultado(riesgo_corte_por_bateria_baja, critico,
              'Desconectar las cargas no esenciales hasta recuperar la red o el sol',
              regla(bateria_01, riesgo_corte_por_bateria_baja,
                    [hecho(bateria_baja), hecho(sin_red)]))].
```

Explicar como se llego a una causa:

```prolog
?- diagnosticar_con_pruebas([bateria_baja, sin_red], [R]), explicar_como(R).
Como se llego a riesgo_corte_por_bateria_baja:
  Regla bateria_01: riesgo_corte_por_bateria_baja se cumple porque:
    - El voltaje de la bateria esta por debajo del minimo recomendado: confirmado
    - No hay suministro de la red electrica: confirmado
```

Mostrar los resultados con gravedad, componente y recomendacion:

```prolog
?- diagnosticar_con_pruebas([bateria_baja, sin_red], R), mostrar_resultados(R).
Causas probables (1), de mayor a menor gravedad:

1. riesgo_corte_por_bateria_baja [CRITICO]
   Componente: Banco de baterias
   Recomendacion: Desconectar las cargas no esenciales hasta recuperar la red o el sol

Resumen por gravedad: critico 1, advertencia 0, informativo 0.
Componentes a revisar: Banco de baterias
```

Los resultados salen ordenados por gravedad: primero `critico`, luego `advertencia` y por ultimo `informativo`. A igual gravedad se respeta el orden de la base de conocimientos.

Preguntando al usuario solo lo que falta (la lista recibe los sintomas ya conocidos y puede ser vacia):

```prolog
?- diagnosticar_preguntando([bateria_baja], Resultados).

No hay suministro de la red electrica
Se cumple? (si/no/no se/por que): si

Hay radiacion solar suficiente
Se cumple? (si/no/no se/por que): ...
```

Respuestas aceptadas: `si`, `s`, `no`, `n`, `no se`, `ns` y `?`. Con `por que` (o `porque`) el sistema explica para que regla pregunta eso, sin contar como respuesta, y vuelve a preguntar. Ejemplo, al preguntar por `sin_red` con `bateria_baja` ya conocido:

```
Se pregunta esto porque se intenta comprobar riesgo_corte_por_bateria_baja con la regla bateria_01:
  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple
  - No hay suministro de la red electrica: se esta preguntando ahora
```

En una cadena de reglas, la explicacion sube nivel a nivel hasta el diagnostico que se intenta comprobar. Un sintoma ya respondido no se vuelve a preguntar, y si una condicion de una regla se responde `no`, no se preguntan las demas condiciones de esa regla.

## Guia de uso

### 1. Abrir el menu

```
swipl -s main.pl -g iniciar -t halt
```

Se elige una opcion escribiendo su numero y pulsando Enter. Al terminar la entrada (Ctrl+D) el programa se despide solo.

### 2. Diagnosticar respondiendo preguntas

La opcion 1 pregunta solo lo que hace falta. Se responde `si`, `no`, `no se` o `por que`. Con `por que` el sistema explica para que regla pregunta eso y vuelve a preguntar:

```
Opcion: 1

El voltaje de la bateria esta por debajo del minimo recomendado
Se cumple? (si/no/no se/por que): si

No hay suministro de la red electrica
Se cumple? (si/no/no se/por que): por que
Se pregunta esto porque se intenta comprobar riesgo_corte_por_bateria_baja con la regla bateria_01:
  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple
  - No hay suministro de la red electrica: se esta preguntando ahora

No hay suministro de la red electrica
Se cumple? (si/no/no se/por que): si

Hay radiacion solar suficiente
Se cumple? (si/no/no se/por que): ...
```

Un sintoma que ya se respondio no se vuelve a preguntar, y si una condicion de una regla es `no`, no se preguntan las demas condiciones de esa regla.

### 3. Diagnosticar con los sintomas ya conocidos y ver como se llego a una causa

La opcion 2 evita las preguntas: se escriben los sintomas separados por comas. Despues de los resultados se puede escribir el numero de una causa para ver su explicacion. Ejemplo completo (lo que se escribe es la linea que sigue a cada pregunta):

```
Experto Solar: diagnostico de fallas en instalaciones solares

Que desea hacer?
  1. Diagnosticar respondiendo preguntas
  2. Diagnosticar indicando los sintomas conocidos
  3. Ver los componentes y sus sintomas
  4. Ver las reglas
  5. Salir
Opcion: 2

Indique los sintomas separados por comas (por ejemplo: bateria_baja, sin_red):
> es_de_noche, sin_red, bateria_baja

Causas probables (2), de mayor a menor gravedad:

1. riesgo_corte_por_bateria_baja [CRITICO]
   Componente: Banco de baterias
   Recomendacion: Desconectar las cargas no esenciales hasta recuperar la red o el sol

2. apagon_inminente [CRITICO]
   Componente: Banco de baterias
   Recomendacion: Apagar todo lo que no sea esencial, conservar la bateria y conseguir una fuente alternativa antes de que el inversor se corte

Resumen por gravedad: critico 2, advertencia 0, informativo 0.
Componentes a revisar: Banco de baterias

Escriba el numero de una causa (1-2) para ver como se llego a ella, o pulse Enter para volver: 2

Como se llego a apagon_inminente:
  Regla inferencia_05: apagon_inminente se cumple porque:
    - El voltaje de la bateria esta por debajo del minimo recomendado: confirmado
    Regla inferencia_04: sin_fuentes_de_energia se cumple porque:
      - No hay suministro de la red electrica: confirmado
      Regla inferencia_01: sin_generacion_solar se cumple porque:
        - Es de noche o el dia esta muy nublado: confirmado

Escriba el numero de una causa (1-2) para ver como se llego a ella, o pulse Enter para volver: 

Que desea hacer?
  1. Diagnosticar respondiendo preguntas
  2. Diagnosticar indicando los sintomas conocidos
  3. Ver los componentes y sus sintomas
  4. Ver las reglas
  5. Salir
Opcion: 5

Hasta luego.
```

### 4. Como leer el resultado

- Las causas salen de mayor a menor gravedad: `CRITICO` (riesgo para las personas o la instalacion), `ADVERTENCIA` (puede empeorar) e `INFORMATIVO` (a revisar con calma).
- Cada causa indica el componente de la instalacion afectado y la accion recomendada.
- El resumen final cuenta las causas por gravedad y lista los componentes a revisar.

## Base de conocimientos

```prolog
sintoma(sin_red, 'No hay suministro de la red electrica').

diagnostico(riesgo_corte_por_bateria_baja, critico,
            'Desconectar las cargas no esenciales hasta recuperar la red o el sol').

regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red]).
```

- Las gravedades posibles son `critico`, `advertencia` e `informativo`; su prioridad se define con `nivel_gravedad(Gravedad, Nivel)` en `kb/diagnosticos.pl` (nivel 1 = mas grave).
- Las condiciones de una regla se deben cumplir todas.
- Un diagnostico puede tener varias reglas; cada una es una causa alternativa.
- Una condicion puede ser un sintoma o la conclusion de otra regla (una conclusion intermedia, como `sin_generacion_solar`); en ese caso el arbol de prueba tiene varios niveles.
- `kb/componentes.pl` describe los 6 componentes (paneles, baterias, inversor, red, cargas y configuracion), como se conectan (`conexion/2`) y a que componente pertenece cada sintoma (`sintoma_en/2`) y cada diagnostico (`diagnostico_en/2`).

## Como ampliar la base de conocimientos

1. Si hace falta un sintoma nuevo, anadirlo a `kb/sintomas.pl` y asignarle un componente con `sintoma_en/2` en `kb/componentes.pl`.
2. Si hace falta un diagnostico nuevo, anadirlo a `kb/diagnosticos.pl` con su gravedad y su recomendacion, y asignarle un componente con `diagnostico_en/2`.
3. Escribir la regla en el archivo de su categoria (`kb/bateria.pl`, `kb/paneles.pl`, `kb/red.pl`, `kb/carga.pl`, `kb/configuracion.pl`) o en `kb/inferencias.pl` si usa conclusiones intermedias. Usar un identificador nuevo y que sus condiciones sean sintomas o conclusiones de otras reglas.
4. Ejecutar `swipl tests/correr.pl`: las pruebas de consistencia avisan si falta algo (un sintoma sin componente, una regla con una condicion desconocida, un ciclo, etc.).

## Pruebas

Desde la raiz del repositorio:

```
swipl tests/correr.pl
```

Las pruebas comprueban la consistencia de la base de conocimientos (sin ciclos, sin sintomas huerfanos, cada sintoma y diagnostico con su componente), el motor de inferencia, el arbol de prueba, la memoria de respuestas, el dialogo con respuestas simuladas, las explicaciones "como" y "por que", el menu con entradas simuladas, ocho casos de ejemplo completos y una suite de regresion que comprueba que cada regla y cada diagnostico se pueden alcanzar. Para simular al usuario se usa `con_entrada/3`, de `tests/ayudas.pl`.

## Entrega

11 de diciembre de 2026.
