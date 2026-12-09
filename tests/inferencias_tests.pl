% Pruebas de las conclusiones intermedias encadenadas (kb/inferencias.pl).

:- use_module(library(plunit)).

% Unidad de pruebas: inferencias.
:- begin_tests(inferencias).

% hojas(+Prueba, -Sintomas): sintomas de las hojas del arbol de prueba, de izquierda a derecha.
hojas(hecho(Sintoma), [Sintoma]).
hojas(regla(_, _, Pruebas), Hojas) :-
    maplist(hojas, Pruebas, Listas),
    append(Listas, Hojas).

% profundidad(+Prueba, -N): niveles de reglas del arbol (un hecho tiene 0).
profundidad(hecho(_), 0).
profundidad(regla(_, _, Pruebas), Profundidad) :-
    maplist(profundidad, Pruebas, Profundidades),
    max_list([0|Profundidades], Maxima),
    Profundidad is Maxima + 1.

% Prueba: el apagon se deduce de noche sin red y con bateria baja.
test(el_apagon_se_deduce_de_noche_sin_red_y_con_bateria_baja,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red, es_de_noche], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja, apagon_inminente].

% Prueba: el apagon se deduce tambien si los paneles no cargan.
test(el_apagon_se_deduce_tambien_si_los_paneles_no_cargan,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red, hay_sol, sin_carga_solar], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja, apagon_inminente,
                     revisar_paneles_o_fusible_pv].

% Prueba: el apagon se deduce tambien con el fusible disparado.
test(el_apagon_se_deduce_tambien_con_el_fusible_disparado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red, fusible_pv_disparado], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja, apagon_inminente,
                     revisar_paneles_o_fusible_pv].

% Prueba: con sol y paneles cargando no hay apagon.
test(con_sol_y_paneles_cargando_no_hay_apagon,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red, hay_sol], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

% Prueba: sin red no hay apagon.
test(sin_red_no_hay_apagon,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, es_de_noche], Diagnosticos),
    Diagnosticos == [].

% Prueba: con bateria suficiente no hay apagon.
test(con_bateria_suficiente_no_hay_apagon,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([sin_red, es_de_noche], Diagnosticos),
    Diagnosticos == [].

% Prueba: la prueba del apagon tiene varios niveles.
test(la_prueba_del_apagon_tiene_varios_niveles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, es_de_noche], Resultados),
    member(resultado(apagon_inminente, critico, _, Prueba), Resultados),
    Prueba == regla(inferencia_05, apagon_inminente,
                    [ hecho(bateria_baja),
                      regla(inferencia_04, sin_fuentes_de_energia,
                            [ hecho(sin_red),
                              regla(inferencia_01, sin_generacion_solar,
                                    [hecho(es_de_noche)])
                            ])
                    ]).

% Prueba: la profundidad de la prueba cuenta los niveles.
test(la_profundidad_de_la_prueba_cuenta_los_niveles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, es_de_noche], Resultados),
    member(resultado(apagon_inminente, _, _, Prueba_apagon), Resultados),
    member(resultado(riesgo_corte_por_bateria_baja, _, _, Prueba_corte), Resultados),
    profundidad(Prueba_apagon, Profundidad_apagon),
    profundidad(Prueba_corte, Profundidad_corte),
    Profundidad_apagon == 3,
    Profundidad_corte == 1.

% Prueba: las hojas de la prueba son los sintomas usados.
test(las_hojas_de_la_prueba_son_los_sintomas_usados,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red, es_de_noche], Resultados),
    member(resultado(apagon_inminente, _, _, Prueba), Resultados),
    hojas(Prueba, Hojas),
    Hojas == [bateria_baja, sin_red, es_de_noche].

% Prueba: una conclusion intermedia tiene una prueba por cada regla cumplida.
test(una_conclusion_intermedia_tiene_una_prueba_por_cada_regla_cumplida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(es_de_noche),
    registrar_hecho(fusible_pv_disparado),
    findall(Prueba, demostrar(sin_generacion_solar, Prueba), Pruebas),
    Pruebas == [ regla(inferencia_01, sin_generacion_solar, [hecho(es_de_noche)]),
                 regla(inferencia_03, sin_generacion_solar, [hecho(fusible_pv_disparado)])
               ].

% Prueba: una conclusion intermedia no es un diagnostico.
test(una_conclusion_intermedia_no_es_un_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([es_de_noche], Diagnosticos),
    Diagnosticos == [],
    \+ diagnostico(sin_generacion_solar, _, _).

% Prueba: sobrecarga con cables calientes indica riesgo de incendio.
test(sobrecarga_con_cables_calientes_indica_riesgo_de_incendio,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([carga_supera_capacidad, cables_de_carga_calientes], Diagnosticos),
    Diagnosticos == [riesgo_de_incendio_en_cableado_de_carga,
                     riesgo_de_incendio_por_sobrecarga].

% Prueba: apagado y calor del inversor tambien cuentan como sobrecarga.
test(apagado_y_calor_del_inversor_tambien_cuentan_como_sobrecarga,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([inversor_se_apaga_con_carga_alta, inversor_muy_caliente,
                  cables_de_carga_calientes],
                 Diagnosticos),
    Diagnosticos == [riesgo_de_incendio_en_cableado_de_carga,
                     riesgo_de_incendio_por_sobrecarga,
                     sobrecalentamiento_del_inversor].

% Prueba: sobrecarga sin cables calientes no da riesgo de incendio.
test(sobrecarga_sin_cables_calientes_no_da_riesgo_de_incendio,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([carga_supera_capacidad], Diagnosticos),
    Diagnosticos == [].

% Prueba: red inestable con poca autonomia.
test(red_inestable_con_poca_autonomia,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([cortes_de_red_frecuentes, corte_nocturno_frecuente,
                  consumo_nocturno_alto],
                 Diagnosticos),
    Diagnosticos == [autonomia_insuficiente_con_red_inestable,
                     capacidad_insuficiente_del_banco,
                     red_electrica_inestable].

% Prueba: red inestable por voltaje con bateria antigua.
test(red_inestable_por_voltaje_con_bateria_antigua,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([voltaje_red_fuera_de_rango, bateria_antigua,
                  bateria_se_descarga_rapido],
                 Diagnosticos),
    Diagnosticos == [posible_degradacion_de_bateria,
                     fin_de_vida_util_de_bateria,
                     voltaje_de_red_fuera_de_rango,
                     autonomia_insuficiente_con_red_inestable].

% Prueba: red inestable sin problema de autonomia no basta.
test(red_inestable_sin_problema_de_autonomia_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([cortes_de_red_frecuentes], Diagnosticos),
    Diagnosticos == [red_electrica_inestable].

% Prueba: poca autonomia sin red inestable no basta.
test(poca_autonomia_sin_red_inestable_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([corte_nocturno_frecuente, consumo_nocturno_alto], Diagnosticos),
    Diagnosticos == [capacidad_insuficiente_del_banco].

% Prueba: el modo interactivo tambien deduce conclusiones intermedias.
test(el_modo_interactivo_tambien_deduce_conclusiones_intermedias,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("",
                diagnosticar_preguntando([bateria_baja, sin_red, es_de_noche],
                                         Resultados),
                _),
    findall(Nombre,
            member(resultado(Nombre, _, _, _), Resultados),
            Nombres),
    Nombres == [riesgo_corte_por_bateria_baja, apagon_inminente].

:- end_tests(inferencias).
