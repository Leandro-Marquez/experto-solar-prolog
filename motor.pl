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

demostrar_preguntando(Objetivo, hecho(Objetivo)) :-
    sintoma(Objetivo, _),
    !,
    confirmar_sintoma(Objetivo).
demostrar_preguntando(Objetivo, regla(Id, Objetivo, Pruebas)) :-
    regla(Id, Objetivo, Condiciones),
    demostrar_todas_preguntando(Condiciones, Pruebas).

demostrar_todas_preguntando([], []).
demostrar_todas_preguntando([Condicion|Resto], [Prueba|Pruebas]) :-
    demostrar_preguntando(Condicion, Prueba),
    demostrar_todas_preguntando(Resto, Pruebas).

diagnosticar(Sintomas, Diagnosticos) :-
    diagnosticar_con_pruebas(Sintomas, Resultados),
    findall(Diagnostico,
            member(resultado(Diagnostico, _, _, _), Resultados),
            Diagnosticos).

diagnosticar_con_pruebas(Sintomas, Resultados) :-
    iniciar_sesion_con(Sintomas),
    findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
            (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                once(demostrar(Diagnostico, Prueba))
            ),
            Resultados).

diagnosticar_preguntando(Sintomas, Resultados) :-
    iniciar_sesion_con(Sintomas),
    findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
            (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                once(demostrar_preguntando(Diagnostico, Prueba))
            ),
            Resultados).

iniciar_sesion_con(Sintomas) :-
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)).
