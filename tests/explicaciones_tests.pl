% Pruebas de la explicacion "como" (explicar_como/1).


:- use_module(library(plunit)).

% Unidad de pruebas: explicar_como.
:- begin_tests(explicar_como).

% resultado_de(+Nombre, +Resultados, -Resultado): el resultado de un diagnostico concreto.
resultado_de(Nombre, Resultados, Resultado) :-
    member(Resultado, Resultados),
    arg(1, Resultado, Nombre),
    !.

% Prueba: explica un diagnostico directo.
test(explica_un_diagnostico_directo,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], [Resultado]),
    with_output_to(string(Salida), explicar_como(Resultado)),
    igual_a_lineas(Salida, [ 'Como se llego a riesgo_corte_por_bateria_baja:',
                    '  Regla bateria_01: riesgo_corte_por_bateria_baja se cumple porque:',
                    '    - El voltaje de la bateria esta por debajo del minimo recomendado: confirmado',
                    '    - No hay suministro de la red electrica: confirmado'
                  ]).

% Prueba: explica un diagnostico con varios niveles.
test(explica_un_diagnostico_con_varios_niveles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, es_de_noche], Resultados),
    resultado_de(apagon_inminente, Resultados, Resultado),
    with_output_to(string(Salida), explicar_como(Resultado)),
    igual_a_lineas(Salida, [ 'Como se llego a apagon_inminente:',
                    '  Regla inferencia_05: apagon_inminente se cumple porque:',
                    '    - El voltaje de la bateria esta por debajo del minimo recomendado: confirmado',
                    '    Regla inferencia_04: sin_fuentes_de_energia se cumple porque:',
                    '      - No hay suministro de la red electrica: confirmado',
                    '      Regla inferencia_01: sin_generacion_solar se cumple porque:',
                    '        - Es de noche o el dia esta muy nublado: confirmado'
                  ]).

% Prueba: explica la regla nueva del fusible.
test(explica_la_regla_nueva_del_fusible,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([fusible_pv_disparado], [Resultado]),
    with_output_to(string(Salida), explicar_como(Resultado)),
    igual_a_lineas(Salida, [ 'Como se llego a revisar_paneles_o_fusible_pv:',
                    '  Regla paneles_09: revisar_paneles_o_fusible_pv se cumple porque:',
                    '    - El fusible o el breaker del lado de los paneles esta disparado o quemado: confirmado'
                  ]).

% Prueba: muestra la descripcion del sintoma y no su nombre.
test(muestra_la_descripcion_del_sintoma_y_no_su_nombre,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], [Resultado]),
    with_output_to(string(Salida), explicar_como(Resultado)),
    sintoma(bateria_baja, Descripcion),
    once(sub_string(Salida, _, _, _, Descripcion)),
    \+ sub_string(Salida, _, _, _, "- bateria_baja").

% Prueba: cada resultado empieza con su cabecera.
test(cada_resultado_empieza_con_su_cabecera,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, es_de_noche, bateria_caliente],
                             Resultados),
    length(Resultados, Cantidad),
    Cantidad > 1,
    forall(member(Resultado, Resultados),
           (   arg(1, Resultado, Diagnostico),
               with_output_to(string(Salida), explicar_como(Resultado)),
               format(string(Cabecera), "Como se llego a ~w:~n", [Diagnostico]),
               sub_string(Salida, 0, _, _, Cabecera)
           )).

% Prueba: la salida tiene una linea por regla y por sintoma.
test(la_salida_tiene_una_linea_por_regla_y_por_sintoma,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, es_de_noche], Resultados),
    resultado_de(apagon_inminente, Resultados, Resultado),
    with_output_to(string(Salida), explicar_como(Resultado)),
    split_string(Salida, "\n", "", Partes),
    length(Partes, Cantidad),
    Cantidad == 8.

% Prueba: la salida termina en salto de linea.
test(la_salida_termina_en_salto_de_linea,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], [Resultado]),
    with_output_to(string(Salida), explicar_como(Resultado)),
    sub_string(Salida, _, 1, 0, "\n").

% Prueba: no cambia la sesion.
test(no_cambia_la_sesion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], [Resultado]),
    hechos_actuales(Antes),
    with_output_to(string(_), explicar_como(Resultado)),
    hechos_actuales(Despues),
    Antes == Despues.

% Prueba: falla si no recibe un resultado.
test(falla_si_no_recibe_un_resultado) :-
    \+ with_output_to(string(_), explicar_como(algo_que_no_es_un_resultado)).

:- end_tests(explicar_como).
