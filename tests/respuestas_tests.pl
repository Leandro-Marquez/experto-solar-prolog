:- use_module(library(plunit)).

:- begin_tests(respuestas).

test(guarda_una_respuesta_si_como_hecho,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, si),
    hecho(sin_red),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

test(guarda_una_respuesta_no,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no,
    \+ hecho(sin_red).

test(guarda_una_respuesta_no_se,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no_se),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no_se,
    \+ hecho(sin_red).

test(sin_respuesta_no_hay_nada_que_recordar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ respuesta_de(sin_red, _).

test(rechaza_una_respuesta_invalida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_respuesta(sin_red, quizas),
    \+ respuesta_de(sin_red, _).

test(rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_respuesta(sintoma_que_no_existe, si),
    respuestas_actuales(Respuestas),
    Respuestas == [].

test(una_respuesta_nueva_reemplaza_a_la_anterior,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(sin_red, si),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si,
    \+ descartado(sin_red).

test(de_si_a_no_retira_el_hecho,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, si),
    registrar_respuesta(sin_red, no),
    hechos_actuales(Hechos),
    Hechos == [],
    respuesta_de(sin_red, Respuesta),
    Respuesta == no.

test(de_no_se_a_si_confirma_el_sintoma,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no_se),
    registrar_respuesta(sin_red, si),
    \+ desconocido(sin_red),
    hechos_actuales(Hechos),
    Hechos == [sin_red].

test(la_misma_respuesta_no_se_duplica,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(sin_red, no),
    findall(Sintoma, descartado(Sintoma), Descartados),
    Descartados == [sin_red].

test(registrar_hecho_reemplaza_una_respuesta_negativa,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_hecho(sin_red),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

test(hechos_actuales_ignora_las_respuestas_no_y_no_se,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(hay_sol, no_se),
    registrar_respuesta(bateria_baja, si),
    hechos_actuales(Hechos),
    Hechos == [bateria_baja].

test(respuestas_actuales_sigue_el_orden_de_la_kb,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(hay_sol, si),
    registrar_respuesta(sin_red, no),
    registrar_respuesta(bateria_baja, no_se),
    respuestas_actuales(Respuestas),
    Respuestas == [bateria_baja-no_se, sin_red-no, hay_sol-si].

test(reiniciar_borra_los_tres_tipos_de_respuesta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, si),
    registrar_respuesta(hay_sol, no),
    registrar_respuesta(bateria_baja, no_se),
    reiniciar_sesion,
    respuestas_actuales(Respuestas),
    Respuestas == [].

test(re_registrar_un_sintoma_confirmado_conserva_el_orden,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(bateria_baja),
    registrar_hecho(sin_red),
    hechos_actuales(Hechos),
    Hechos == [sin_red, bateria_baja].

test(diagnosticar_empieza_sin_respuestas_previas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(hay_sol, no_se),
    diagnosticar([bateria_baja], _),
    respuestas_actuales(Respuestas),
    Respuestas == [bateria_baja-si].

:- end_tests(respuestas).
