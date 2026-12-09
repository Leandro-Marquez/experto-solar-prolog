% Casos de ejemplo completos, de los sintomas al resultado, pasando tambien por el menu.


:- use_module(library(plunit)).

% Unidad de pruebas: casos_de_ejemplo.
:- begin_tests(casos_de_ejemplo).

% escenario(Nombre, Sintomas, Diagnosticos, Componentes): un caso de ejemplo con lo que
% se espera obtener.
escenario(apagon_nocturno,
         [es_de_noche, sin_red, bateria_baja],
         [riesgo_corte_por_bateria_baja, apagon_inminente],
         [bateria]).

escenario(bateria_danada,
         [bateria_hinchada, olor_acido_bateria, bateria_caliente],
         [riesgo_sobrecalentamiento_bateria, bateria_danada_fisicamente, posible_fuga_o_gasificacion_de_bateria],
         [bateria]).

escenario(paneles_con_poca_produccion,
         [hay_sol, produccion_baja_con_sol, sombra_sobre_paneles, paneles_sucios],
         [perdidas_por_sombra, limpieza_de_paneles_necesaria],
         [paneles]).

escenario(red_inestable_con_poca_autonomia,
         [cortes_de_red_frecuentes, voltaje_red_fuera_de_rango, bateria_antigua, bateria_se_descarga_rapido],
         [posible_degradacion_de_bateria, fin_de_vida_util_de_bateria, voltaje_de_red_fuera_de_rango, autonomia_insuficiente_con_red_inestable, red_electrica_inestable],
         [bateria, red]).

escenario(sobrecarga_con_cables_calientes,
         [carga_supera_capacidad, inversor_se_apaga_con_carga_alta, inversor_muy_caliente, cables_de_carga_calientes],
         [sobrecarga, riesgo_de_incendio_en_cableado_de_carga, riesgo_de_incendio_por_sobrecarga, sobrecalentamiento_del_inversor],
         [carga, inversor]).

escenario(arranque_de_motores,
         [hay_motores_conectados, inversor_se_apaga_con_carga_alta],
         [picos_de_arranque_exceden_capacidad],
         [carga]).

escenario(configuracion_incorrecta,
         [consume_red_con_bateria_cargada, hay_sol, tipo_bateria_no_coincide, voltaje_bateria_alto],
         [sobrecarga_de_bateria, tipo_de_bateria_mal_configurado, revisar_prioridad_de_salida],
         [bateria, configuracion]).

escenario(instalacion_sana,
         [hay_sol],
         [],
         []).

% hojas(+Prueba, -Sintomas): sintomas de las hojas del arbol de prueba, de izquierda a derecha.
hojas(hecho(Sintoma), [Sintoma]).
hojas(regla(_, _, Pruebas), Hojas) :-
    maplist(hojas, Pruebas, Listas),
    append(Listas, Hojas).

% entrada_del_menu(+Sintomas, -Entrada): opcion 2 del menu con esos sintomas, Enter y salir.
entrada_del_menu(Sintomas, Entrada) :-
    atomic_list_concat(Sintomas, ', ', Lista),
    format(string(Entrada), "2\n~w\n\n5\n", [Lista]).

% Prueba: hay al menos ocho escenarios.
test(hay_al_menos_ocho_escenarios) :-
    aggregate_all(count, escenario(_, _, _, _), Cantidad),
    Cantidad >= 8.

% Prueba: cada escenario da los diagnosticos esperados.
test(cada_escenario_da_los_diagnosticos_esperados,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Nombre-Obtenidos,
            (   escenario(Nombre, Sintomas, Esperados, _),
                diagnosticar(Sintomas, Obtenidos),
                Obtenidos \== Esperados
            ),
            Errores),
    Errores == [].

% Prueba: cada escenario afecta a los componentes esperados.
test(cada_escenario_afecta_a_los_componentes_esperados,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Nombre-Obtenidos,
            (   escenario(Nombre, Sintomas, _, Esperados),
                diagnosticar_con_pruebas(Sintomas, Resultados),
                componentes_afectados(Resultados, Obtenidos),
                Obtenidos \== Esperados
            ),
            Errores),
    Errores == [].

% Prueba: los escenarios dan resultados distintos.
test(los_escenarios_dan_resultados_distintos) :-
    findall(Diagnosticos, escenario(_, _, Diagnosticos, _), Lista),
    is_set(Lista).

% Prueba: la instalacion sana no da causas.
test(la_instalacion_sana_no_da_causas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    escenario(instalacion_sana, Sintomas, [], []),
    diagnosticar_con_pruebas(Sintomas, Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    igual_a_lineas(Salida, ['No se encontro ninguna causa con los sintomas indicados.']).

% Prueba: las causas de cada escenario salen de mayor a menor gravedad.
test(las_causas_de_cada_escenario_salen_de_mayor_a_menor_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Nombre,
            (   escenario(Nombre, Sintomas, _, _),
                diagnosticar_con_pruebas(Sintomas, Resultados),
                findall(Nivel,
                        (   member(resultado(_, Gravedad, _, _), Resultados),
                            nivel_gravedad(Gravedad, Nivel)
                        ),
                        Niveles),
                msort(Niveles, Ordenados),
                Niveles \== Ordenados
            ),
            Desordenados),
    Desordenados == [].

% Prueba: cada causa se explica solo con sintomas del escenario.
test(cada_causa_se_explica_solo_con_sintomas_del_escenario,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Nombre-Diagnostico,
            (   escenario(Nombre, Sintomas, _, _),
                diagnosticar_con_pruebas(Sintomas, Resultados),
                member(resultado(Diagnostico, _, _, Prueba), Resultados),
                hojas(Prueba, Hojas),
                member(Hoja, Hojas),
                \+ memberchk(Hoja, Sintomas)
            ),
            Ajenos),
    Ajenos == [].

% Prueba: la pantalla anuncia las causas de cada escenario desde el menu.
test(la_pantalla_anuncia_las_causas_de_cada_escenario_desde_el_menu,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Nombre,
            (   escenario(Nombre, Sintomas, Diagnosticos, _),
                entrada_del_menu(Sintomas, Entrada),
                con_entrada(Entrada, iniciar, Salida),
                length(Diagnosticos, Cantidad),
                (   Cantidad =:= 0
                ->  Esperado = "No se encontro ninguna causa con los sintomas indicados."
                ;   format(string(Esperado), "Causas probables (~d), de mayor a menor gravedad:", [Cantidad])
                ),
                \+ sub_string(Salida, _, _, _, Esperado)
            ),
            Sin_anuncio),
    Sin_anuncio == [].

% Prueba: sesion completa del apagon nocturno con la explicacion de la causa 2.
test(sesion_completa_del_apagon_nocturno_con_la_explicacion_de_la_causa_2,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nes_de_noche, sin_red, bateria_baja\n2\n\n5\n", iniciar, Salida),
    igual_a_lineas(Salida, [ '',
                    'Experto Solar: diagnostico de fallas en instalaciones solares',
                    '',
                    'Que desea hacer?',
                    '  1. Diagnosticar respondiendo preguntas',
                    '  2. Diagnosticar indicando los sintomas conocidos',
                    '  3. Ver los componentes y sus sintomas',
                    '  4. Ver las reglas',
                    '  5. Salir',
                    'Opcion: ',
                    'Indique los sintomas separados por comas (por ejemplo: bateria_baja, sin_red):',
                    '> ',
                    'Causas probables (2), de mayor a menor gravedad:',
                    '',
                    '1. riesgo_corte_por_bateria_baja [CRITICO]',
                    '   Componente: Banco de baterias',
                    '   Recomendacion: Desconectar las cargas no esenciales hasta recuperar la red o el sol',
                    '',
                    '2. apagon_inminente [CRITICO]',
                    '   Componente: Banco de baterias',
                    '   Recomendacion: Apagar todo lo que no sea esencial, conservar la bateria y conseguir una fuente alternativa antes de que el inversor se corte',
                    '',
                    'Resumen por gravedad: critico 2, advertencia 0, informativo 0.',
                    'Componentes a revisar: Banco de baterias',
                    '',
                    'Escriba el numero de una causa (1-2) para ver como se llego a ella, o pulse Enter para volver: ',
                    'Como se llego a apagon_inminente:',
                    '  Regla inferencia_05: apagon_inminente se cumple porque:',
                    '    - El voltaje de la bateria esta por debajo del minimo recomendado: confirmado',
                    '    Regla inferencia_04: sin_fuentes_de_energia se cumple porque:',
                    '      - No hay suministro de la red electrica: confirmado',
                    '      Regla inferencia_01: sin_generacion_solar se cumple porque:',
                    '        - Es de noche o el dia esta muy nublado: confirmado',
                    '',
                    'Escriba el numero de una causa (1-2) para ver como se llego a ella, o pulse Enter para volver: ',
                    'Que desea hacer?',
                    '  1. Diagnosticar respondiendo preguntas',
                    '  2. Diagnosticar indicando los sintomas conocidos',
                    '  3. Ver los componentes y sus sintomas',
                    '  4. Ver las reglas',
                    '  5. Salir',
                    'Opcion: ',
                    'Hasta luego.'
                  ]).

:- end_tests(casos_de_ejemplo).
