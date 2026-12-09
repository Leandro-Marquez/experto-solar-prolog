% Pruebas de la memoria de respuestas (si, no y no se).

:- use_module(library(plunit)).

% Unidad de pruebas: respuestas.
:- begin_tests(respuestas).

% Prueba: guarda una respuesta si como hecho.
test(guarda_una_respuesta_si_como_hecho,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, si),
    hecho(sin_red),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

% Prueba: guarda una respuesta no.
test(guarda_una_respuesta_no,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no,
    \+ hecho(sin_red).

% Prueba: guarda una respuesta no se.
test(guarda_una_respuesta_no_se,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no_se),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no_se,
    \+ hecho(sin_red).

% Prueba: sin respuesta no hay nada que recordar.
test(sin_respuesta_no_hay_nada_que_recordar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ respuesta_de(sin_red, _).

% Prueba: rechaza una respuesta invalida.
test(rechaza_una_respuesta_invalida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_respuesta(sin_red, quizas),
    \+ respuesta_de(sin_red, _).

% Prueba: rechaza un sintoma desconocido.
test(rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_respuesta(sintoma_que_no_existe, si),
    respuestas_actuales(Respuestas),
    Respuestas == [].

% Prueba: una respuesta nueva reemplaza a la anterior.
test(una_respuesta_nueva_reemplaza_a_la_anterior,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(sin_red, si),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si,
    \+ descartado(sin_red).

% Prueba: de si a no retira el hecho.
test(de_si_a_no_retira_el_hecho,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, si),
    registrar_respuesta(sin_red, no),
    hechos_actuales(Hechos),
    Hechos == [],
    respuesta_de(sin_red, Respuesta),
    Respuesta == no.

% Prueba: de no se a si confirma el sintoma.
test(de_no_se_a_si_confirma_el_sintoma,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no_se),
    registrar_respuesta(sin_red, si),
    \+ desconocido(sin_red),
    hechos_actuales(Hechos),
    Hechos == [sin_red].

% Prueba: la misma respuesta no se duplica.
test(la_misma_respuesta_no_se_duplica,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(sin_red, no),
    findall(Sintoma, descartado(Sintoma), Descartados),
    Descartados == [sin_red].

% Prueba: registrar hecho reemplaza una respuesta negativa.
test(registrar_hecho_reemplaza_una_respuesta_negativa,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_hecho(sin_red),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

% Prueba: hechos actuales ignora las respuestas no y no se.
test(hechos_actuales_ignora_las_respuestas_no_y_no_se,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(hay_sol, no_se),
    registrar_respuesta(bateria_baja, si),
    hechos_actuales(Hechos),
    Hechos == [bateria_baja].

% Prueba: respuestas actuales sigue el orden de la kb.
test(respuestas_actuales_sigue_el_orden_de_la_kb,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(hay_sol, si),
    registrar_respuesta(sin_red, no),
    registrar_respuesta(bateria_baja, no_se),
    respuestas_actuales(Respuestas),
    Respuestas == [bateria_baja-no_se, sin_red-no, hay_sol-si].

% Prueba: reiniciar borra los tres tipos de respuesta.
test(reiniciar_borra_los_tres_tipos_de_respuesta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, si),
    registrar_respuesta(hay_sol, no),
    registrar_respuesta(bateria_baja, no_se),
    reiniciar_sesion,
    respuestas_actuales(Respuestas),
    Respuestas == [].

% Prueba: re registrar un sintoma confirmado conserva el orden.
test(re_registrar_un_sintoma_confirmado_conserva_el_orden,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(bateria_baja),
    registrar_hecho(sin_red),
    hechos_actuales(Hechos),
    Hechos == [sin_red, bateria_baja].

% Prueba: diagnosticar empieza sin respuestas previas.
test(diagnosticar_empieza_sin_respuestas_previas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_respuesta(sin_red, no),
    registrar_respuesta(hay_sol, no_se),
    diagnosticar([bateria_baja], _),
    respuestas_actuales(Respuestas),
    Respuestas == [bateria_baja-si].

:- end_tests(respuestas).
