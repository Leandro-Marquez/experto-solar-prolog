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

confirmar_sintoma(Sintoma) :-
    confirmar_sintoma(Sintoma, []).

confirmar_sintoma(Sintoma, Contexto) :-
    (   respuesta_de(Sintoma, Respuesta)
    ->  true
    ;   preguntar(Sintoma, Contexto, Respuesta),
        registrar_respuesta(Sintoma, Respuesta)
    ),
    Respuesta == si.

preguntar(Sintoma, Respuesta) :-
    preguntar(Sintoma, [], Respuesta).

preguntar(Sintoma, Contexto, Respuesta) :-
    sintoma(Sintoma, Descripcion),
    format("~n~w~nSe cumple? (si/no/no se/por que): ", [Descripcion]),
    flush_output,
    current_input(Entrada),
    read_line_to_string(Entrada, Linea),
    interpretar_respuesta(Linea, Interpretada),
    (   Interpretada == invalida
    ->  format("Responda si, no, no se o por que.~n"),
        preguntar(Sintoma, Contexto, Respuesta)
    ;   Interpretada == por_que
    ->  explicar_por_que(Sintoma, Contexto),
        preguntar(Sintoma, Contexto, Respuesta)
    ;   Respuesta = Interpretada
    ).

interpretar_respuesta(end_of_file, no_se) :-
    !.
interpretar_respuesta(Linea, Respuesta) :-
    normalize_space(atom(Atomo), Linea),
    downcase_atom(Atomo, Minusculas),
    (   respuesta_valida(Minusculas, Interpretada)
    ->  Respuesta = Interpretada
    ;   Respuesta = invalida
    ).

respuesta_valida(si, si).
respuesta_valida(s, si).
respuesta_valida('s\u00ed', si).
respuesta_valida(no, no).
respuesta_valida(n, no).
respuesta_valida('no se', no_se).
respuesta_valida('no s\u00e9', no_se).
respuesta_valida(ns, no_se).
respuesta_valida('?', no_se).
respuesta_valida('por que', por_que).
respuesta_valida('por qu\u00e9', por_que).
respuesta_valida(porque, por_que).
