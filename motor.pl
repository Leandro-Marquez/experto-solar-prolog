:- dynamic hecho/1.

demostrar(Objetivo) :-
    demostrar(Objetivo, _).

demostrar(Objetivo, hecho(Objetivo)) :-
    hecho(Objetivo).
demostrar(Objetivo, regla(Id, Objetivo, Pruebas)) :-
    regla(Id, Objetivo, Condiciones),
    demostrar_todas(Condiciones, Pruebas).

demostrar_todas(Condiciones) :-
    demostrar_todas(Condiciones, _).

demostrar_todas([], []).
demostrar_todas([Condicion|Resto], [Prueba|Pruebas]) :-
    demostrar(Condicion, Prueba),
    demostrar_todas(Resto, Pruebas).

diagnosticar(Sintomas, Diagnosticos) :-
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)),
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, _),
                once(demostrar(Diagnostico))
            ),
            Diagnosticos).
