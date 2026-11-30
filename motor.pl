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

diagnosticar(Sintomas, Diagnosticos) :-
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)),
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, _),
                once(demostrar(Diagnostico))
            ),
            Diagnosticos).
