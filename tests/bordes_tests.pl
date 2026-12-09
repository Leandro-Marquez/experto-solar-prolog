% Casos borde del menu y del dialogo: entradas raras, fin de entrada y repeticiones.


:- use_module(library(plunit)).

% Unidad de pruebas: casos_borde.
:- begin_tests(casos_borde).

% Prueba: acepta los sintomas en mayusculas.
test(acepta_los_sintomas_en_mayusculas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nBATERIA_BAJA, SIN_RED\n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "1. riesgo_corte_por_bateria_baja [CRITICO]")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Sintoma desconocido").

% Prueba: un sintoma repetido no cambia el resultado.
test(un_sintoma_repetido_no_cambia_el_resultado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, bateria_baja, sin_red\n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Causas probables (1)")).

% Prueba: ignora las comas y los espacios de mas.
test(ignora_las_comas_y_los_espacios_de_mas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\n , bateria_baja,, sin_red , \n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Causas probables (1)")),
    once(sub_string(Salida, _, _, _, "1. riesgo_corte_por_bateria_baja [CRITICO]")).

% Prueba: una linea solo con comas equivale a no indicar sintomas.
test(una_linea_solo_con_comas_equivale_a_no_indicar_sintomas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\n , ,\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "No indico ningun sintoma.")),
    \+ sub_string(Salida, _, _, _, "Causas probables").

% Prueba: un sintoma con espacios internos es desconocido.
test(un_sintoma_con_espacios_internos_es_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria baja\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Sintoma desconocido: bateria baja")),
    \+ sub_string(Salida, _, _, _, "Causas probables").

% Prueba: si la entrada acaba al pedir los sintomas no hay sintomas.
test(si_la_entrada_acaba_al_pedir_los_sintomas_no_hay_sintomas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "No indico ningun sintoma.")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")).

% Prueba: si la entrada acaba al ofrecer la explicacion se despide.
test(si_la_entrada_acaba_al_ofrecer_la_explicacion_se_despide,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Causas probables (1)")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a").

% Prueba: el numero de la causa admite espacios.
test(el_numero_de_la_causa_admite_espacios,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n 1 \n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Como se llego a riesgo_corte_por_bateria_baja:")).

% Prueba: una causa con ceros a la izquierda tambien vale.
test(una_causa_con_ceros_a_la_izquierda_tambien_vale,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n01\n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Como se llego a riesgo_corte_por_bateria_baja:")).

% Prueba: un texto no numerico vuelve al menu sin explicar.
test(un_texto_no_numerico_vuelve_al_menu_sin_explicar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\nabc\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a"),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 2.

% Prueba: el cero vuelve al menu sin explicar.
test(el_cero_vuelve_al_menu_sin_explicar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n0\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a"),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 2.

% Prueba: un numero negativo vuelve al menu sin explicar.
test(un_numero_negativo_vuelve_al_menu_sin_explicar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n-1\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a"),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 2.

% Prueba: un numero decimal vuelve al menu sin explicar.
test(un_numero_decimal_vuelve_al_menu_sin_explicar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n1.5\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a"),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 2.

% Prueba: un numero enorme no rompe nada.
test(un_numero_enorme_no_rompe_nada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n99999999999999999999\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a"),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 2.

% Prueba: la opcion con cero a la izquierda no es valida.
test(la_opcion_con_cero_a_la_izquierda_no_es_valida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("05\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Opcion no valida.")),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 2.

% Prueba: un texto cualquiera como opcion no es valido.
test(un_texto_cualquiera_como_opcion_no_es_valido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("abc\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Opcion no valida.")),
    cuenta(Salida, "Opcion no valida.", Veces0),
    Veces0 == 1.

% Prueba: dos diagnosticos seguidos no se mezclan.
test(dos_diagnosticos_seguidos_no_se_mezclan,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n\n2\nhay_sol\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Causas probables (1)")),
    once(sub_string(Salida, _, _, _, "No se encontro ninguna causa con los sintomas indicados.")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    cuenta(Salida, "Que desea hacer?", Veces0),
    Veces0 == 3.

% Prueba: indicar todos los sintomas a la vez no rompe nada.
test(indicar_todos_los_sintomas_a_la_vez_no_rompe_nada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, bateria_no_sube, sin_red, hay_sol, sin_carga_solar, inversor_se_apaga_con_carga_alta, carga_supera_capacidad, bateria_no_carga_desde_red, bateria_caliente, bateria_se_descarga_rapido, voltaje_bateria_alto, consume_red_con_bateria_cargada, apaga_con_bateria_aun_cargada, bateria_carga_lenta, tipo_bateria_no_coincide, bateria_hinchada, olor_acido_bateria, bornes_sulfatados, bateria_antigua, diferencia_voltaje_entre_baterias, corte_nocturno_frecuente, consumo_nocturno_alto, sombra_sobre_paneles, paneles_sucios, produccion_baja_con_sol, panel_con_vidrio_roto, cable_pv_danado, conector_pv_danado, voltaje_pv_bajo, error_aislamiento_pv, fusible_pv_disparado, red_presente_inversor_no_conecta, voltaje_red_fuera_de_rango, frecuencia_red_inestable, equipos_se_reinician_al_cambiar_de_fuente, descargas_al_tocar_equipos, cortes_de_red_frecuentes, arranque_de_motores_apaga_inversor, hay_motores_conectados, bateria_se_descarga_sin_uso, inversor_muy_caliente, cables_de_carga_calientes, breaker_de_salida_se_dispara, es_de_noche\n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Causas probables (38), de mayor a menor gravedad:")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")),
    \+ sub_string(Salida, _, _, _, "Como se llego a").

% Prueba: pedir varias veces la explicacion y luego acabar la entrada.
test(pedir_varias_veces_la_explicacion_y_luego_acabar_la_entrada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    lineas(5, 'por que', Entrada),
    con_entrada(Entrada,
                preguntar(sin_red,
                          [regla(bateria_01, riesgo_corte_por_bateria_baja,
                                 [bateria_baja, sin_red])],
                          Respuesta),
                Salida),
    Respuesta == no_se,
    cuenta(Salida, "Se pregunta esto porque", Explicaciones),
    Explicaciones == 5,
    cuenta(Salida, "Se cumple?", Preguntas),
    Preguntas == 6.

% Prueba: pedir la explicacion de la primera pregunta y acabar la entrada.
test(pedir_la_explicacion_de_la_primera_pregunta_y_acabar_la_entrada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("por que\n", diagnosticar_preguntando([], Resultados), Salida),
    Resultados == [],
    contiene_lineas(Salida, [ 'Se pregunta esto porque se intenta comprobar riesgo_corte_por_bateria_baja con la regla bateria_01:',
                    '  - El voltaje de la bateria esta por debajo del minimo recomendado: se esta preguntando ahora',
                    '  - No hay suministro de la red electrica: pendiente'
                  ]).

:- end_tests(casos_borde).
