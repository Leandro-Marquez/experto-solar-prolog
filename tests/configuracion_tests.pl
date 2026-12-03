:- use_module(library(plunit)).

:- begin_tests(configuracion).

test(prioridad_de_salida_por_consumo_de_red_con_sol,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, consume_red_con_bateria_cargada], Diagnosticos),
    Diagnosticos == [revisar_prioridad_de_salida].

test(consumo_de_red_sin_sol_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([consume_red_con_bateria_cargada], Diagnosticos),
    Diagnosticos == [].

test(voltaje_de_corte_mal_configurado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([apaga_con_bateria_aun_cargada], Diagnosticos),
    Diagnosticos == [voltaje_de_corte_mal_configurado].

test(corriente_de_carga_limitada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_carga_lenta], Diagnosticos),
    Diagnosticos == [corriente_de_carga_limitada].

test(tipo_de_bateria_con_voltaje_alto,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide, voltaje_bateria_alto], Diagnosticos),
    Diagnosticos == [tipo_de_bateria_mal_configurado].

test(tipo_de_bateria_con_bateria_que_no_sube,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide, bateria_no_sube], Diagnosticos),
    Diagnosticos == [tipo_de_bateria_mal_configurado].

test(tipo_de_bateria_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide], Diagnosticos),
    Diagnosticos == [].

test(dos_reglas_cumplidas_dan_un_solo_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide, voltaje_bateria_alto, bateria_no_sube], Diagnosticos),
    Diagnosticos == [tipo_de_bateria_mal_configurado].

test(prioridad_de_salida_por_dos_caminos_distintos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_no_carga_desde_red, hay_sol, consume_red_con_bateria_cargada], Diagnosticos),
    Diagnosticos == [revisar_prioridad_de_salida].

test(configuracion_combinada_con_otra_categoria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, bateria_no_sube, tipo_bateria_no_coincide], Diagnosticos),
    Diagnosticos == [bateria_no_carga, tipo_de_bateria_mal_configurado].

:- end_tests(configuracion).
