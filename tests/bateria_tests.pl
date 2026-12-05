:- use_module(library(plunit)).

:- begin_tests(reglas_de_bateria).

test(bateria_hinchada_es_dano_fisico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_hinchada], Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente].

test(olor_a_acido_indica_fuga_o_gasificacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([olor_acido_bateria], Diagnosticos),
    Diagnosticos == [posible_fuga_o_gasificacion_de_bateria].

test(bornes_sulfatados_indican_bornes_en_mal_estado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bornes_sulfatados], Diagnosticos),
    Diagnosticos == [bornes_en_mal_estado].

test(bateria_antigua_que_se_descarga_rapido_esta_al_final_de_su_vida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_antigua, bateria_se_descarga_rapido], Diagnosticos),
    Diagnosticos == [posible_degradacion_de_bateria, fin_de_vida_util_de_bateria].

test(bateria_antigua_sola_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_antigua], Diagnosticos),
    Diagnosticos == [].

test(descarga_rapida_sin_antiguedad_solo_da_degradacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_se_descarga_rapido], Diagnosticos),
    Diagnosticos == [posible_degradacion_de_bateria].

test(diferencia_de_voltaje_indica_banco_desbalanceado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([diferencia_voltaje_entre_baterias], Diagnosticos),
    Diagnosticos == [banco_de_baterias_desbalanceado].

test(corte_nocturno_con_consumo_alto_indica_capacidad_insuficiente,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([corte_nocturno_frecuente, consumo_nocturno_alto], Diagnosticos),
    Diagnosticos == [capacidad_insuficiente_del_banco].

test(corte_nocturno_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([corte_nocturno_frecuente], Diagnosticos),
    Diagnosticos == [].

test(consumo_nocturno_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([consumo_nocturno_alto], Diagnosticos),
    Diagnosticos == [].

test(lo_grave_va_antes_que_las_advertencias,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bornes_sulfatados, bateria_hinchada], Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente, bornes_en_mal_estado].

test(ordena_los_tres_niveles_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([consumo_nocturno_alto, corte_nocturno_frecuente,
                  bornes_sulfatados, bateria_hinchada],
                 Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente,
                     bornes_en_mal_estado,
                     capacidad_insuficiente_del_banco].

test(se_combina_con_los_sintomas_anteriores,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_caliente, bateria_hinchada], Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria, bateria_danada_fisicamente].

test(la_prueba_de_la_bateria_hinchada_usa_su_regla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada],
                             [resultado(bateria_danada_fisicamente,
                                        critico, _, Prueba)]),
    Prueba == regla(bateria_06, bateria_danada_fisicamente,
                    [hecho(bateria_hinchada)]).

test(la_fuga_de_bateria_es_critica_y_trae_su_recomendacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([olor_acido_bateria],
                             [resultado(posible_fuga_o_gasificacion_de_bateria,
                                        Gravedad, Recomendacion, _)]),
    Gravedad == critico,
    diagnostico(posible_fuga_o_gasificacion_de_bateria, Gravedad, Recomendacion).

test(las_reglas_anteriores_siguen_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

:- end_tests(reglas_de_bateria).
