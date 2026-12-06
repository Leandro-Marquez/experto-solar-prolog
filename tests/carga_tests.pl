:- use_module(library(plunit)).

:- begin_tests(reglas_de_carga).

test(el_arranque_de_motores_indica_picos_de_arranque,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([arranque_de_motores_apaga_inversor], Diagnosticos),
    Diagnosticos == [picos_de_arranque_exceden_capacidad].

test(motores_con_apagado_por_carga_alta_indican_picos_de_arranque,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_motores_conectados, inversor_se_apaga_con_carga_alta],
                 Diagnosticos),
    Diagnosticos == [picos_de_arranque_exceden_capacidad].

test(motores_solos_no_bastan,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_motores_conectados], Diagnosticos),
    Diagnosticos == [].

test(apagado_por_carga_alta_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([inversor_se_apaga_con_carga_alta], Diagnosticos),
    Diagnosticos == [].

test(dos_causas_dan_un_solo_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([arranque_de_motores_apaga_inversor, hay_motores_conectados,
                  inversor_se_apaga_con_carga_alta],
                 Diagnosticos),
    Diagnosticos == [picos_de_arranque_exceden_capacidad].

test(los_picos_de_arranque_tienen_dos_pruebas_posibles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(arranque_de_motores_apaga_inversor),
    registrar_hecho(hay_motores_conectados),
    registrar_hecho(inversor_se_apaga_con_carga_alta),
    findall(Prueba, demostrar(picos_de_arranque_exceden_capacidad, Prueba), Pruebas),
    Pruebas == [ regla(carga_02, picos_de_arranque_exceden_capacidad,
                       [hecho(arranque_de_motores_apaga_inversor)]),
                 regla(carga_03, picos_de_arranque_exceden_capacidad,
                       [hecho(hay_motores_conectados),
                        hecho(inversor_se_apaga_con_carga_alta)])
               ].

test(descarga_sin_uso_indica_consumo_en_espera,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_se_descarga_sin_uso], Diagnosticos),
    Diagnosticos == [consumo_en_espera_alto].

test(inversor_caliente_indica_sobrecalentamiento,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([inversor_muy_caliente], Diagnosticos),
    Diagnosticos == [sobrecalentamiento_del_inversor].

test(cables_calientes_indican_riesgo_de_incendio,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([cables_de_carga_calientes], Diagnosticos),
    Diagnosticos == [riesgo_de_incendio_en_cableado_de_carga].

test(breaker_que_salta_indica_proteccion_disparada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([breaker_de_salida_se_dispara], Diagnosticos),
    Diagnosticos == [proteccion_de_salida_disparada].

test(la_sobrecarga_anterior_sigue_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([inversor_se_apaga_con_carga_alta, carga_supera_capacidad],
                 Diagnosticos),
    Diagnosticos == [sobrecarga].

test(sobrecarga_y_motores_dan_dos_diagnosticos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([inversor_se_apaga_con_carga_alta, carga_supera_capacidad,
                  hay_motores_conectados],
                 Diagnosticos),
    Diagnosticos == [sobrecarga, picos_de_arranque_exceden_capacidad].

test(ordena_los_tres_niveles_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([breaker_de_salida_se_dispara, cables_de_carga_calientes,
                  bateria_se_descarga_sin_uso],
                 Diagnosticos),
    Diagnosticos == [riesgo_de_incendio_en_cableado_de_carga,
                     proteccion_de_salida_disparada,
                     consumo_en_espera_alto].

test(se_combina_con_los_sintomas_de_bateria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_se_descarga_sin_uso, consumo_nocturno_alto],
                 Diagnosticos),
    Diagnosticos == [consumo_en_espera_alto].

test(la_prueba_de_los_cables_calientes_usa_su_regla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([cables_de_carga_calientes],
                             [resultado(riesgo_de_incendio_en_cableado_de_carga,
                                        Gravedad, Recomendacion, Prueba)]),
    Gravedad == critico,
    Prueba == regla(carga_06, riesgo_de_incendio_en_cableado_de_carga,
                    [hecho(cables_de_carga_calientes)]),
    diagnostico(riesgo_de_incendio_en_cableado_de_carga, Gravedad, Recomendacion).

:- end_tests(reglas_de_carga).
