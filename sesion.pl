:- dynamic descartado/1.
:- dynamic desconocido/1.

registrar_hecho(Sintoma) :-
    registrar_respuesta(Sintoma, si).

registrar_respuesta(Sintoma, Respuesta) :-
    sintoma(Sintoma, _),
    guardar_respuesta(Respuesta, Sintoma).

guardar_respuesta(si, Sintoma) :-
    retractall(descartado(Sintoma)),
    retractall(desconocido(Sintoma)),
    (   hecho(Sintoma)
    ->  true
    ;   assertz(hecho(Sintoma))
    ).
guardar_respuesta(no, Sintoma) :-
    retractall(hecho(Sintoma)),
    retractall(desconocido(Sintoma)),
    (   descartado(Sintoma)
    ->  true
    ;   assertz(descartado(Sintoma))
    ).
guardar_respuesta(no_se, Sintoma) :-
    retractall(hecho(Sintoma)),
    retractall(descartado(Sintoma)),
    (   desconocido(Sintoma)
    ->  true
    ;   assertz(desconocido(Sintoma))
    ).

respuesta_de(Sintoma, si) :-
    hecho(Sintoma),
    !.
respuesta_de(Sintoma, no) :-
    descartado(Sintoma),
    !.
respuesta_de(Sintoma, no_se) :-
    desconocido(Sintoma).

retirar_hecho(Sintoma) :-
    retractall(hecho(Sintoma)).

reiniciar_sesion :-
    retractall(hecho(_)),
    retractall(descartado(_)),
    retractall(desconocido(_)).

hechos_actuales(Hechos) :-
    findall(Sintoma, hecho(Sintoma), Hechos).

respuestas_actuales(Respuestas) :-
    findall(Sintoma-Respuesta,
            (   sintoma(Sintoma, _),
                respuesta_de(Sintoma, Respuesta)
            ),
            Respuestas).
