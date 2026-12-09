% Pruebas de las reglas de bateria (kb/bateria.pl).

:- use_module(library(plunit)).

% Unidad de pruebas: reglas_de_bateria.
:- begin_tests(reglas_de_bateria).

% Prueba: bateria hinchada es dano fisico.
test(bateria_hinchada_es_dano_fisico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_hinchada], Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente].

% Prueba: olor a acido indica fuga o gasificacion.
test(olor_a_acido_indica_fuga_o_gasificacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([olor_acido_bateria], Diagnosticos),
    Diagnosticos == [posible_fuga_o_gasificacion_de_bateria].

% Prueba: bornes sulfatados indican bornes en mal estado.
test(bornes_sulfatados_indican_bornes_en_mal_estado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bornes_sulfatados], Diagnosticos),
    Diagnosticos == [bornes_en_mal_estado].

% Prueba: bateria antigua que se descarga rapido esta al final de su vida.
test(bateria_antigua_que_se_descarga_rapido_esta_al_final_de_su_vida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_antigua, bateria_se_descarga_rapido], Diagnosticos),
    Diagnosticos == [posible_degradacion_de_bateria, fin_de_vida_util_de_bateria].

% Prueba: bateria antigua sola no basta.
test(bateria_antigua_sola_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_antigua], Diagnosticos),
    Diagnosticos == [].

% Prueba: descarga rapida sin antiguedad solo da degradacion.
test(descarga_rapida_sin_antiguedad_solo_da_degradacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_se_descarga_rapido], Diagnosticos),
    Diagnosticos == [posible_degradacion_de_bateria].

% Prueba: diferencia de voltaje indica banco desbalanceado.
test(diferencia_de_voltaje_indica_banco_desbalanceado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([diferencia_voltaje_entre_baterias], Diagnosticos),
    Diagnosticos == [banco_de_baterias_desbalanceado].

% Prueba: corte nocturno con consumo alto indica capacidad insuficiente.
test(corte_nocturno_con_consumo_alto_indica_capacidad_insuficiente,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([corte_nocturno_frecuente, consumo_nocturno_alto], Diagnosticos),
    Diagnosticos == [capacidad_insuficiente_del_banco].

% Prueba: corte nocturno solo no basta.
test(corte_nocturno_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([corte_nocturno_frecuente], Diagnosticos),
    Diagnosticos == [].

% Prueba: consumo nocturno solo no basta.
test(consumo_nocturno_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([consumo_nocturno_alto], Diagnosticos),
    Diagnosticos == [].

% Prueba: lo grave va antes que las advertencias.
test(lo_grave_va_antes_que_las_advertencias,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bornes_sulfatados, bateria_hinchada], Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente, bornes_en_mal_estado].

% Prueba: ordena los tres niveles de gravedad.
test(ordena_los_tres_niveles_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([consumo_nocturno_alto, corte_nocturno_frecuente,
                  bornes_sulfatados, bateria_hinchada],
                 Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente,
                     bornes_en_mal_estado,
                     capacidad_insuficiente_del_banco].

% Prueba: se combina con los sintomas anteriores.
test(se_combina_con_los_sintomas_anteriores,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_caliente, bateria_hinchada], Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria, bateria_danada_fisicamente].

% Prueba: la prueba de la bateria hinchada usa su regla.
test(la_prueba_de_la_bateria_hinchada_usa_su_regla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada],
                             [resultado(bateria_danada_fisicamente,
                                        critico, _, Prueba)]),
    Prueba == regla(bateria_06, bateria_danada_fisicamente,
                    [hecho(bateria_hinchada)]).

% Prueba: la fuga de bateria es critica y trae su recomendacion.
test(la_fuga_de_bateria_es_critica_y_trae_su_recomendacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([olor_acido_bateria],
                             [resultado(posible_fuga_o_gasificacion_de_bateria,
                                        Gravedad, Recomendacion, _)]),
    Gravedad == critico,
    diagnostico(posible_fuga_o_gasificacion_de_bateria, Gravedad, Recomendacion).

% Prueba: las reglas anteriores siguen funcionando.
test(las_reglas_anteriores_siguen_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

:- end_tests(reglas_de_bateria).
