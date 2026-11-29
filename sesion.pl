registrar_hecho(Sintoma) :-
    sintoma(Sintoma, _),
    (   hecho(Sintoma)
    ->  true
    ;   assertz(hecho(Sintoma))
    ).

retirar_hecho(Sintoma) :-
    retractall(hecho(Sintoma)).

reiniciar_sesion :-
    retractall(hecho(_)).

hechos_actuales(Hechos) :-
    findall(Sintoma, hecho(Sintoma), Hechos).
