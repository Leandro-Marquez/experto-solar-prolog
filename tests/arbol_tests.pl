% Pruebas del arbol de prueba que construye demostrar/2 y del diagnostico detallado.

:- use_module(library(plunit)).

% Unidad de pruebas: arbol_de_prueba.
:- begin_tests(arbol_de_prueba).

% hojas(+Prueba, -Sintomas): sintomas de las hojas del arbol de prueba, de izquierda a derecha.
hojas(hecho(Sintoma), [Sintoma]).
hojas(regla(_, _, Pruebas), Hojas) :-
    maplist(hojas, Pruebas, Listas),
    append(Listas, Hojas).

% Prueba: un sintoma registrado es un hecho en el arbol.
test(un_sintoma_registrado_es_un_hecho_en_el_arbol,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(hay_sol),
    once(demostrar(hay_sol, Prueba)),
    Prueba == hecho(hay_sol).

% Prueba: un diagnostico se prueba con su regla y sus hechos.
test(un_diagnostico_se_prueba_con_su_regla_y_sus_hechos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    registrar_hecho(sin_red),
    once(demostrar(riesgo_corte_por_bateria_baja, Prueba)),
    Prueba == regla(bateria_01, riesgo_corte_por_bateria_baja,
                    [hecho(bateria_baja), hecho(sin_red)]).

% Prueba: no hay prueba si faltan condiciones.
test(no_hay_prueba_si_faltan_condiciones,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    \+ demostrar(riesgo_corte_por_bateria_baja, _).

% Prueba: no hay prueba de lo que no se cumple.
test(no_hay_prueba_de_lo_que_no_se_cumple,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ demostrar(sobrecarga, _).

% Prueba: las pruebas siguen el orden de las condiciones.
test(las_pruebas_siguen_el_orden_de_las_condiciones,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(bateria_baja),
    once(demostrar(riesgo_corte_por_bateria_baja, Prueba)),
    Prueba == regla(bateria_01, riesgo_corte_por_bateria_baja,
                    [hecho(bateria_baja), hecho(sin_red)]).

% Prueba: demostrar todas da una prueba por condicion.
test(demostrar_todas_da_una_prueba_por_condicion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(hay_sol),
    registrar_hecho(sin_carga_solar),
    once(demostrar_todas([hay_sol, sin_carga_solar], Pruebas)),
    Pruebas == [hecho(hay_sol), hecho(sin_carga_solar)].

% Prueba: demostrar todas de lista vacia da lista vacia.
test(demostrar_todas_de_lista_vacia_da_lista_vacia) :-
    demostrar_todas([], Pruebas),
    Pruebas == [].

% Prueba: un diagnostico con dos reglas tiene dos pruebas.
test(un_diagnostico_con_dos_reglas_tiene_dos_pruebas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_no_carga_desde_red),
    registrar_hecho(hay_sol),
    registrar_hecho(consume_red_con_bateria_cargada),
    findall(Prueba, demostrar(revisar_prioridad_de_salida, Prueba), Pruebas),
    Pruebas == [ regla(red_01, revisar_prioridad_de_salida,
                       [hecho(bateria_no_carga_desde_red)]),
                 regla(configuracion_01, revisar_prioridad_de_salida,
                       [hecho(hay_sol), hecho(consume_red_con_bateria_cargada)])
               ].

% Prueba: demostrar 1 y demostrar 2 coinciden.
test(demostrar_1_y_demostrar_2_coinciden,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    registrar_hecho(sin_red),
    registrar_hecho(bateria_caliente),
    findall(Diagnostico1,
            (   diagnostico(Diagnostico1, _, _),
                once(demostrar(Diagnostico1))
            ),
            Con_demostrar_1),
    findall(Diagnostico2,
            (   diagnostico(Diagnostico2, _, _),
                once(demostrar(Diagnostico2, _))
            ),
            Con_demostrar_2),
    Con_demostrar_1 == Con_demostrar_2.

% Prueba: sin sintomas no hay resultados.
test(sin_sintomas_no_hay_resultados,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([], Resultados),
    Resultados == [].

% Prueba: el resultado trae gravedad y recomendacion de la kb.
test(el_resultado_trae_gravedad_y_recomendacion_de_la_kb,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_caliente],
                             [resultado(riesgo_sobrecalentamiento_bateria,
                                        Gravedad, Recomendacion, _)]),
    Gravedad == critico,
    diagnostico(riesgo_sobrecalentamiento_bateria, Gravedad, Recomendacion).

% Prueba: el resultado trae la prueba del diagnostico.
test(el_resultado_trae_la_prueba_del_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red],
                             [resultado(riesgo_corte_por_bateria_baja,
                                        critico, _, Prueba)]),
    Prueba == regla(bateria_01, riesgo_corte_por_bateria_baja,
                    [hecho(bateria_baja), hecho(sin_red)]).

% Prueba: a igual gravedad los resultados siguen el orden de la kb.
test(a_igual_gravedad_los_resultados_siguen_el_orden_de_la_kb,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, bateria_caliente], Resultados),
    findall(Diagnostico,
            member(resultado(Diagnostico, _, _, _), Resultados),
            Nombres),
    Nombres == [riesgo_corte_por_bateria_baja, riesgo_sobrecalentamiento_bateria].

% Prueba: coincide con diagnosticar.
test(coincide_con_diagnosticar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    Sintomas = [hay_sol, bateria_no_sube, sin_carga_solar],
    diagnosticar(Sintomas, Diagnosticos),
    diagnosticar_con_pruebas(Sintomas, Resultados),
    findall(Diagnostico,
            member(resultado(Diagnostico, _, _, _), Resultados),
            Nombres),
    Nombres == Diagnosticos.

% Prueba: dos reglas cumplidas dan una sola prueba.
test(dos_reglas_cumplidas_dan_una_sola_prueba,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([tipo_bateria_no_coincide, voltaje_bateria_alto, bateria_no_sube],
                             [resultado(tipo_de_bateria_mal_configurado,
                                        advertencia, _, Prueba)]),
    Prueba == regla(configuracion_04, tipo_de_bateria_mal_configurado,
                    [hecho(tipo_bateria_no_coincide), hecho(voltaje_bateria_alto)]).

% Prueba: las hojas de las pruebas son los sintomas usados.
test(las_hojas_de_las_pruebas_son_los_sintomas_usados,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([hay_sol, bateria_no_sube, sin_carga_solar], Resultados),
    findall(Hoja,
            (   member(resultado(_, _, _, Prueba), Resultados),
                hojas(Prueba, Hojas),
                member(Hoja, Hojas)
            ),
            Lista),
    Lista == [hay_sol, bateria_no_sube, hay_sol, sin_carga_solar].

:- end_tests(arbol_de_prueba).
