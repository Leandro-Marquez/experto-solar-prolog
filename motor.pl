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
    diagnosticar_con_pruebas(Sintomas, Resultados),
    findall(Diagnostico,
            member(resultado(Diagnostico, _, _, _), Resultados),
            Diagnosticos).

diagnosticar_con_pruebas(Sintomas, Resultados) :-
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)),
    findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
            (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                once(demostrar(Diagnostico, Prueba))
            ),
            Resultados).
