:- dynamic hecho/1.

demostrar(Objetivo) :-
    hecho(Objetivo).
demostrar(Objetivo) :-
    regla(_, Objetivo, Condiciones),
    demostrar_todas(Condiciones).

demostrar_todas([]).
demostrar_todas([Condicion|Resto]) :-
    demostrar(Condicion),
    demostrar_todas(Resto).
