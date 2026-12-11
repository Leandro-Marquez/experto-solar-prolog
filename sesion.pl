% Sesion de la consulta: memoria de las respuestas y dialogo con el usuario.

% Memoria de la sesion: ademas de hecho/1 (motor.pl, sintomas confirmados) se guardan
% los sintomas descartados (respuesta no) y los desconocidos (respuesta no se).
% Asi ningun sintoma se pregunta dos veces.
:- dynamic descartado/1.
:- dynamic desconocido/1.
:- dynamic entrevista_api_activa/0.
:- dynamic pregunta_api_actual/2.

% registrar_hecho(+Sintoma): confirma un sintoma. Falla si el sintoma no existe.
registrar_hecho(Sintoma) :-
    registrar_respuesta(Sintoma, si).

% registrar_respuesta(+Sintoma, +Respuesta): guarda la respuesta (si, no o no_se). Una
% respuesta nueva sustituye a la anterior. Falla si el sintoma no existe o la
% respuesta no es valida.
registrar_respuesta(Sintoma, Respuesta) :-
    sintoma(Sintoma, _),
    guardar_respuesta(Respuesta, Sintoma).

% Cada respuesta se guarda en un solo sitio: se borra de los otros dos y no se
% duplica si ya estaba.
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

% respuesta_de(+Sintoma, ?Respuesta): la respuesta dada a un sintoma. Falla si todavia
% no se ha respondido, que es lo que indica que hay que preguntarlo.
respuesta_de(Sintoma, si) :-
    hecho(Sintoma),
    !.
respuesta_de(Sintoma, no) :-
    descartado(Sintoma),
    !.
respuesta_de(Sintoma, no_se) :-
    desconocido(Sintoma).

% retirar_hecho(+Sintoma): deja de considerar confirmado el sintoma.
retirar_hecho(Sintoma) :-
    retractall(hecho(Sintoma)).

% reiniciar_sesion: borra todas las respuestas.
reiniciar_sesion :-
    retractall(hecho(_)),
    retractall(descartado(_)),
    retractall(desconocido(_)),
    retractall(entrevista_api_activa),
    retractall(pregunta_api_actual(_, _)).

% hechos_actuales(-Hechos): sintomas confirmados, en el orden en que se registraron.
hechos_actuales(Hechos) :-
    findall(Sintoma, hecho(Sintoma), Hechos).

% respuestas_actuales(-Respuestas): lista Sintoma-Respuesta de todo lo respondido, en
% el orden de la base de conocimientos.
respuestas_actuales(Respuestas) :-
    findall(Sintoma-Respuesta,
            (   sintoma(Sintoma, _),
                respuesta_de(Sintoma, Respuesta)
            ),
            Respuestas).

% confirmar_sintoma(+Sintoma): como confirmar_sintoma/2 sin contexto.
confirmar_sintoma(Sintoma) :-
    confirmar_sintoma(Sintoma, []).

% confirmar_sintoma(+Sintoma, +Contexto): verdadero si el sintoma esta confirmado. Si ya
% tiene respuesta se usa; si no, se pregunta al usuario y se guarda lo que responda.
% El contexto es la pila de reglas en curso (ver motor.pl).
confirmar_sintoma(Sintoma, Contexto) :-
    (   respuesta_de(Sintoma, Respuesta)
    ->  true
    ;   entrevista_api_activa
    ->  throw(error(pregunta_pendiente(Sintoma, Contexto), _))
    ;   preguntar(Sintoma, Contexto, Respuesta),
        registrar_respuesta(Sintoma, Respuesta)
    ),
    Respuesta == si.

% preguntar(+Sintoma, -Respuesta): pregunta sin contexto.
preguntar(Sintoma, Respuesta) :-
    preguntar(Sintoma, [], Respuesta).

% preguntar(+Sintoma, +Contexto, -Respuesta): muestra la descripcion del sintoma y lee
% la respuesta de la entrada actual. Si es invalida avisa y repite; si es "por que"
% explica para que regla se pregunta y repite (eso no cuenta como respuesta). Al
% acabarse la entrada se interpreta como no se, para no quedarse en un bucle.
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

% interpretar_respuesta(+Linea, -Respuesta): si, no, no_se, por_que o invalida. Ignora
% mayusculas y espacios de mas. Fin de entrada equivale a no_se.
interpretar_respuesta(end_of_file, no_se) :-
    !.
interpretar_respuesta(Linea, Respuesta) :-
    normalize_space(atom(Atomo), Linea),
    downcase_atom(Atomo, Minusculas),
    (   respuesta_valida(Minusculas, Interpretada)
    ->  Respuesta = Interpretada
    ;   Respuesta = invalida
    ).

% respuesta_valida(+Texto, -Respuesta): textos aceptados y su significado.
% (\u00ed y \u00e9 son la i y la e con tilde).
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
