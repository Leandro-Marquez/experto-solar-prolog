% Pruebas de las reglas de configuracion (kb/configuracion.pl).

:- use_module(library(plunit)).

% Unidad de pruebas: configuracion.
:- begin_tests(configuracion).

% Prueba: prioridad de salida por consumo de red con sol.
test(prioridad_de_salida_por_consumo_de_red_con_sol,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, consume_red_con_bateria_cargada], Diagnosticos),
    Diagnosticos == [revisar_prioridad_de_salida].

% Prueba: consumo de red sin sol no basta.
test(consumo_de_red_sin_sol_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([consume_red_con_bateria_cargada], Diagnosticos),
    Diagnosticos == [].

% Prueba: voltaje de corte mal configurado.
test(voltaje_de_corte_mal_configurado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([apaga_con_bateria_aun_cargada], Diagnosticos),
    Diagnosticos == [voltaje_de_corte_mal_configurado].

% Prueba: corriente de carga limitada.
test(corriente_de_carga_limitada,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_carga_lenta], Diagnosticos),
    Diagnosticos == [corriente_de_carga_limitada].

% Prueba: tipo de bateria con voltaje alto.
test(tipo_de_bateria_con_voltaje_alto,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide, voltaje_bateria_alto], Diagnosticos),
    Diagnosticos == [tipo_de_bateria_mal_configurado].

% Prueba: tipo de bateria con bateria que no sube.
test(tipo_de_bateria_con_bateria_que_no_sube,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide, bateria_no_sube], Diagnosticos),
    Diagnosticos == [tipo_de_bateria_mal_configurado].

% Prueba: tipo de bateria solo no basta.
test(tipo_de_bateria_solo_no_basta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide], Diagnosticos),
    Diagnosticos == [].

% Prueba: dos reglas cumplidas dan un solo diagnostico.
test(dos_reglas_cumplidas_dan_un_solo_diagnostico,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([tipo_bateria_no_coincide, voltaje_bateria_alto, bateria_no_sube], Diagnosticos),
    Diagnosticos == [tipo_de_bateria_mal_configurado].

% Prueba: prioridad de salida por dos caminos distintos.
test(prioridad_de_salida_por_dos_caminos_distintos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_no_carga_desde_red, hay_sol, consume_red_con_bateria_cargada], Diagnosticos),
    Diagnosticos == [revisar_prioridad_de_salida].

% Prueba: configuracion combinada con otra categoria.
test(configuracion_combinada_con_otra_categoria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, bateria_no_sube, tipo_bateria_no_coincide], Diagnosticos),
    Diagnosticos == [bateria_no_carga, tipo_de_bateria_mal_configurado].

:- end_tests(configuracion).
