% Pruebas de las reglas de paneles (kb/paneles.pl).

:- use_module(library(plunit)).

% Unidad de pruebas: reglas_de_paneles.
:- begin_tests(reglas_de_paneles).

% Prueba: sombra con baja produccion y sol.
test(sombra_con_baja_produccion_y_sol,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, produccion_baja_con_sol, sombra_sobre_paneles], Diagnosticos),
    Diagnosticos == [perdidas_por_sombra].

% Prueba: sombra sin sol no basta.
test(sombra_sin_sol_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([produccion_baja_con_sol, sombra_sobre_paneles], Diagnosticos),
    Diagnosticos == [].

% Prueba: sombra sin baja produccion no basta.
test(sombra_sin_baja_produccion_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, sombra_sobre_paneles], Diagnosticos),
    Diagnosticos == [].

% Prueba: suciedad con baja produccion y sol.
test(suciedad_con_baja_produccion_y_sol,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, produccion_baja_con_sol, paneles_sucios], Diagnosticos),
    Diagnosticos == [limpieza_de_paneles_necesaria].

% Prueba: sombra y suciedad dan dos diagnosticos.
test(sombra_y_suciedad_dan_dos_diagnosticos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, produccion_baja_con_sol,
                  sombra_sobre_paneles, paneles_sucios],
                 Diagnosticos),
    Diagnosticos == [perdidas_por_sombra, limpieza_de_paneles_necesaria].

% Prueba: vidrio roto indica panel danado.
test(vidrio_roto_indica_panel_danado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([panel_con_vidrio_roto], Diagnosticos),
    Diagnosticos == [panel_danado].

% Prueba: cable danado indica cable en mal estado.
test(cable_danado_indica_cable_en_mal_estado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([cable_pv_danado], Diagnosticos),
    Diagnosticos == [cable_pv_en_mal_estado].

% Prueba: conector danado indica conector defectuoso.
test(conector_danado_indica_conector_defectuoso,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([conector_pv_danado], Diagnosticos),
    Diagnosticos == [conector_pv_defectuoso].

% Prueba: voltaje bajo con sol indica string incompleto.
test(voltaje_bajo_con_sol_indica_string_incompleto,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, voltaje_pv_bajo], Diagnosticos),
    Diagnosticos == [string_de_paneles_incompleto].

% Prueba: voltaje bajo sin sol no basta.
test(voltaje_bajo_sin_sol_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([voltaje_pv_bajo], Diagnosticos),
    Diagnosticos == [].

% Prueba: error de aislamiento indica fuga a tierra.
test(error_de_aislamiento_indica_fuga_a_tierra,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([error_aislamiento_pv], Diagnosticos),
    Diagnosticos == [fuga_a_tierra_en_el_campo_pv].

% Prueba: fusible disparado indica revisar paneles o fusible.
test(fusible_disparado_indica_revisar_paneles_o_fusible,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([fusible_pv_disparado], Diagnosticos),
    Diagnosticos == [revisar_paneles_o_fusible_pv].

% Prueba: la prueba del fusible usa la regla nueva.
test(la_prueba_del_fusible_usa_la_regla_nueva,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([fusible_pv_disparado],
                             [resultado(revisar_paneles_o_fusible_pv,
                                        advertencia, _, Prueba)]),
    Prueba == regla(paneles_09, revisar_paneles_o_fusible_pv,
                    [hecho(fusible_pv_disparado)]).

% Prueba: paneles o fusible tiene dos pruebas posibles.
test(paneles_o_fusible_tiene_dos_pruebas_posibles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(hay_sol),
    registrar_hecho(sin_carga_solar),
    registrar_hecho(fusible_pv_disparado),
    findall(Prueba, demostrar(revisar_paneles_o_fusible_pv, Prueba), Pruebas),
    Pruebas == [ regla(paneles_01, revisar_paneles_o_fusible_pv,
                       [hecho(hay_sol), hecho(sin_carga_solar)]),
                 regla(paneles_09, revisar_paneles_o_fusible_pv,
                       [hecho(fusible_pv_disparado)])
               ].

% Prueba: con las dos causas el diagnostico sale una sola vez.
test(con_las_dos_causas_el_diagnostico_sale_una_sola_vez,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, sin_carga_solar, fusible_pv_disparado], Diagnosticos),
    Diagnosticos == [revisar_paneles_o_fusible_pv].

% Prueba: los riesgos electricos salen primero y en el orden de la kb.
test(los_riesgos_electricos_salen_primero_y_en_el_orden_de_la_kb,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([error_aislamiento_pv, conector_pv_danado, cable_pv_danado],
                 Diagnosticos),
    Diagnosticos == [cable_pv_en_mal_estado,
                     conector_pv_defectuoso,
                     fuga_a_tierra_en_el_campo_pv].

% Prueba: ordena los tres niveles de gravedad.
test(ordena_los_tres_niveles_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([panel_con_vidrio_roto, cable_pv_danado, hay_sol,
                  produccion_baja_con_sol, paneles_sucios],
                 Diagnosticos),
    Diagnosticos == [cable_pv_en_mal_estado,
                     panel_danado,
                     limpieza_de_paneles_necesaria].

% Prueba: se combina con las reglas de bateria.
test(se_combina_con_las_reglas_de_bateria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([panel_con_vidrio_roto, bateria_hinchada], Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente, panel_danado].

% Prueba: un cable danado es critico y trae su recomendacion.
test(un_cable_danado_es_critico_y_trae_su_recomendacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([cable_pv_danado],
                             [resultado(cable_pv_en_mal_estado,
                                        Gravedad, Recomendacion, _)]),
    Gravedad == critico,
    diagnostico(cable_pv_en_mal_estado, Gravedad, Recomendacion).

% Prueba: las reglas anteriores siguen funcionando.
test(las_reglas_anteriores_siguen_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, sin_carga_solar], Diagnosticos),
    Diagnosticos == [revisar_paneles_o_fusible_pv].

:- end_tests(reglas_de_paneles).
