% Pruebas de la explicacion "por que" durante las preguntas.


:- use_module(library(plunit)).

% Unidad de pruebas: por_que.
:- begin_tests(por_que).

% Prueba: reconoce las formas de pedir la explicacion.
test(reconoce_las_formas_de_pedir_la_explicacion, true(Errores == [])) :-
    findall(Texto-Obtenida,
            (   member(Texto, ["por que", "Por Que", "  por   que ", "por qu\u00e9", "porque"]),
                interpretar_respuesta(Texto, Obtenida),
                Obtenida \== por_que
            ),
            Errores).

% Prueba: la interrogacion sigue siendo no se.
test(la_interrogacion_sigue_siendo_no_se) :-
    interpretar_respuesta("?", Respuesta),
    Respuesta == no_se.

% Prueba: explica la pregunta dentro de una regla simple.
test(explica_la_pregunta_dentro_de_una_regla_simple) :-
    with_output_to(string(Salida),
                   explicar_por_que(sin_red, [regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red])])),
    igual_a_lineas(Salida, [ 'Se pregunta esto porque se intenta comprobar riesgo_corte_por_bateria_baja con la regla bateria_01:',
                    '  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple',
                    '  - No hay suministro de la red electrica: se esta preguntando ahora'
                  ]).

% Prueba: explica la cadena completa de reglas anidadas.
test(explica_la_cadena_completa_de_reglas_anidadas) :-
    with_output_to(string(Salida),
                   explicar_por_que(es_de_noche,
                                    [ regla(inferencia_01, sin_generacion_solar,
                   [es_de_noche]),
             regla(inferencia_04, sin_fuentes_de_energia,
                   [sin_red, sin_generacion_solar]),
             regla(inferencia_05, apagon_inminente,
                   [bateria_baja, sin_fuentes_de_energia])
           ])),
    igual_a_lineas(Salida, [ 'Se pregunta esto porque se intenta comprobar sin_generacion_solar con la regla inferencia_01:',
                    '  - Es de noche o el dia esta muy nublado: se esta preguntando ahora',
                    'que a su vez hace falta para sin_fuentes_de_energia, con la regla inferencia_04:',
                    '  - No hay suministro de la red electrica: ya se cumple',
                    '  - sin_generacion_solar: se esta comprobando',
                    'que a su vez hace falta para apagon_inminente, con la regla inferencia_05:',
                    '  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple',
                    '  - sin_fuentes_de_energia: se esta comprobando'
                  ]).

% Prueba: sin regla en curso lo dice.
test(sin_regla_en_curso_lo_dice) :-
    with_output_to(string(Salida), explicar_por_que(sin_red, [])),
    igual_a_lineas(Salida, [ 'Esta pregunta no forma parte de ninguna regla en curso.'
                  ]).

% Prueba: preguntar sin contexto explica que no hay regla.
test(preguntar_sin_contexto_explica_que_no_hay_regla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("por que\nno\n", preguntar(sin_red, Respuesta), Salida),
    Respuesta == no,
    cuenta(Salida, "Se cumple?", Preguntas),
    Preguntas == 2,
    once(sub_string(Salida, _, _, _, "no forma parte de ninguna regla en curso")).

% Prueba: preguntar con contexto muestra la regla y vuelve a preguntar.
test(preguntar_con_contexto_muestra_la_regla_y_vuelve_a_preguntar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("por que\nsi\n",
                preguntar(sin_red, [regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red])], Respuesta),
                Salida),
    Respuesta == si,
    cuenta(Salida, "Se cumple?", Preguntas),
    Preguntas == 2,
    contiene_lineas(Salida, [ 'Se pregunta esto porque se intenta comprobar riesgo_corte_por_bateria_baja con la regla bateria_01:',
                    '  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple',
                    '  - No hay suministro de la red electrica: se esta preguntando ahora'
                  ]).

% Prueba: pedir la explicacion no se guarda como respuesta.
test(pedir_la_explicacion_no_se_guarda_como_respuesta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("por que\nsi\n", confirmar_sintoma(sin_red), _),
    respuestas_actuales(Respuestas),
    Respuestas == [sin_red-si].

% Prueba: en el diagnostico la explicacion nombra la regla en curso.
test(en_el_diagnostico_la_explicacion_nombra_la_regla_en_curso,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("por que\nsi\n",
                diagnosticar_preguntando([bateria_baja], Resultados),
                Salida),
    member(resultado(riesgo_corte_por_bateria_baja, _, _, _), Resultados),
    contiene_lineas(Salida, [ 'Se pregunta esto porque se intenta comprobar riesgo_corte_por_bateria_baja con la regla bateria_01:',
                    '  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple',
                    '  - No hay suministro de la red electrica: se esta preguntando ahora'
                  ]).

% Prueba: en una cadena de reglas la explicacion sube hasta el diagnostico.
test(en_una_cadena_de_reglas_la_explicacion_sube_hasta_el_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    registrar_hecho(sin_red),
    con_entrada("por que\nsi\n",
                once(demostrar_preguntando(apagon_inminente, Prueba)),
                Salida),
    Prueba == regla(inferencia_05, apagon_inminente,
                    [ hecho(bateria_baja),
                      regla(inferencia_04, sin_fuentes_de_energia,
                            [ hecho(sin_red),
                              regla(inferencia_01, sin_generacion_solar,
                                    [hecho(es_de_noche)])
                            ])
                    ]),
    contiene_lineas(Salida, [ 'Se pregunta esto porque se intenta comprobar sin_generacion_solar con la regla inferencia_01:',
                    '  - Es de noche o el dia esta muy nublado: se esta preguntando ahora',
                    'que a su vez hace falta para sin_fuentes_de_energia, con la regla inferencia_04:',
                    '  - No hay suministro de la red electrica: ya se cumple',
                    '  - sin_generacion_solar: se esta comprobando',
                    'que a su vez hace falta para apagon_inminente, con la regla inferencia_05:',
                    '  - El voltaje de la bateria esta por debajo del minimo recomendado: ya se cumple',
                    '  - sin_fuentes_de_energia: se esta comprobando'
                  ]).

% Prueba: demostrar preguntando sin contexto sigue funcionando.
test(demostrar_preguntando_sin_contexto_sigue_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    con_entrada("si\n", once(demostrar_preguntando(riesgo_corte_por_bateria_baja, Prueba)), _),
    Prueba == regla(bateria_01, riesgo_corte_por_bateria_baja,
                    [hecho(bateria_baja), hecho(sin_red)]).

:- end_tests(por_que).
