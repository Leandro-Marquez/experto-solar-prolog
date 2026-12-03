:- use_module(library(plunit)).

:- begin_tests(motor).

test(demuestra_un_sintoma_registrado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(hay_sol),
    once(demostrar(hay_sol)).

test(no_demuestra_un_sintoma_ausente,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ demostrar(hay_sol).

test(demuestra_un_diagnostico_con_todas_sus_condiciones,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    registrar_hecho(sin_red),
    once(demostrar(riesgo_corte_por_bateria_baja)).

test(no_demuestra_un_diagnostico_con_condiciones_incompletas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(bateria_baja),
    \+ demostrar(riesgo_corte_por_bateria_baja).

test(sin_hechos_no_se_demuestra_ningun_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ (   diagnostico(Diagnostico, _, _),
           demostrar(Diagnostico)
       ).

test(demostrar_todas_acepta_la_lista_vacia) :-
    demostrar_todas([]).

test(demostrar_todas_exige_todas_las_condiciones,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(hay_sol),
    \+ demostrar_todas([hay_sol, sin_red]).

test(sin_sintomas_no_hay_diagnosticos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([], Diagnosticos),
    Diagnosticos == [].

test(un_sintoma_incompleto_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja], Diagnosticos),
    Diagnosticos == [].

test(diagnostica_riesgo_de_corte,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

test(diagnostica_bateria_que_no_carga,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, bateria_no_sube], Diagnosticos),
    Diagnosticos == [bateria_no_carga].

test(diagnostica_paneles_o_fusible,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, sin_carga_solar], Diagnosticos),
    Diagnosticos == [revisar_paneles_o_fusible_pv].

test(diagnostica_sobrecarga_del_inversor,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([inversor_se_apaga_con_carga_alta, carga_supera_capacidad], Diagnosticos),
    Diagnosticos == [sobrecarga].

test(diagnostica_prioridad_de_salida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_no_carga_desde_red], Diagnosticos),
    Diagnosticos == [revisar_prioridad_de_salida].

test(diagnostica_sobrecalentamiento_de_bateria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_caliente], Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria].

test(diagnostica_degradacion_de_bateria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_se_descarga_rapido], Diagnosticos),
    Diagnosticos == [posible_degradacion_de_bateria].

test(diagnostica_sobrecarga_de_bateria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([voltaje_bateria_alto, hay_sol], Diagnosticos),
    Diagnosticos == [sobrecarga_de_bateria].

test(diagnostica_varios_a_la_vez,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red, bateria_caliente], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja, riesgo_sobrecalentamiento_bateria].

test(diagnostica_varios_de_categorias_distintas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, bateria_no_sube, sin_carga_solar], Diagnosticos),
    Diagnosticos == [bateria_no_carga, revisar_paneles_o_fusible_pv].

test(el_orden_de_los_sintomas_no_importa,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Primero),
    diagnosticar([sin_red, bateria_baja], Segundo),
    Primero == Segundo.

test(los_sintomas_repetidos_no_alteran_el_resultado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

test(cada_diagnostico_aparece_una_sola_vez,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red, bateria_caliente, hay_sol, bateria_no_sube], Diagnosticos),
    is_set(Diagnosticos).

test(cada_consulta_parte_de_una_sesion_limpia,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], _),
    diagnosticar([hay_sol, sin_carga_solar], Diagnosticos),
    Diagnosticos == [revisar_paneles_o_fusible_pv].

test(los_sintomas_consultados_quedan_en_la_sesion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, sin_carga_solar], _),
    hechos_actuales(Hechos),
    Hechos == [hay_sol, sin_carga_solar].

:- end_tests(motor).
