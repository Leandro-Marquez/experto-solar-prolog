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

demostrar_preguntando(Objetivo, Prueba) :-
    demostrar_preguntando(Objetivo, Prueba, []).

demostrar_preguntando(Objetivo, hecho(Objetivo), Contexto) :-
    sintoma(Objetivo, _),
    !,
    confirmar_sintoma(Objetivo, Contexto).
demostrar_preguntando(Objetivo, regla(Id, Objetivo, Pruebas), Contexto) :-
    regla(Id, Objetivo, Condiciones),
    demostrar_todas_preguntando(Condiciones, Pruebas,
                                [regla(Id, Objetivo, Condiciones)|Contexto]).

demostrar_todas_preguntando([], [], _).
demostrar_todas_preguntando([Condicion|Resto], [Prueba|Pruebas], Contexto) :-
    demostrar_preguntando(Condicion, Prueba, Contexto),
    demostrar_todas_preguntando(Resto, Pruebas, Contexto).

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
            Encontrados),
    ordenar_por_gravedad(Encontrados, Resultados).

diagnosticar_preguntando(Sintomas, Resultados) :-
    iniciar_sesion_con(Sintomas),
    findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
            (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                once(demostrar_preguntando(Diagnostico, Prueba))
            ),
            Encontrados),
    ordenar_por_gravedad(Encontrados, Resultados).

iniciar_sesion_con(Sintomas) :-
    validar_sintomas(Sintomas),
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)).

validar_sintomas(Sintomas) :-
    must_be(list, Sintomas),
    forall(member(Sintoma, Sintomas), validar_sintoma(Sintoma)).

validar_sintoma(Sintoma) :-
    must_be(atom, Sintoma),
    (   sintoma(Sintoma, _)
    ->  true
    ;   throw(error(existence_error(sintoma, Sintoma), _))
    ).

ordenar_por_gravedad(Resultados, Ordenados) :-
    findall(Nivel-Resultado,
            (   member(Resultado, Resultados),
                arg(2, Resultado, Gravedad),
                nivel_de(Gravedad, Nivel)
            ),
            Pares),
    keysort(Pares, Pares_ordenados),
    pairs_values(Pares_ordenados, Ordenados).

nivel_de(Gravedad, Nivel) :-
    (   nivel_gravedad(Gravedad, Nivel)
    ->  true
    ;   Nivel = 99
    ).

componentes_afectados(Resultados, Componentes) :-
    findall(Componente,
            (   member(resultado(Diagnostico, _, _, _), Resultados),
                diagnostico_en(Diagnostico, Componente)
            ),
            Lista),
    list_to_set(Lista, Componentes).

componentes_conectados(Componente, Conectados) :-
    findall(Otro,
            (   conexion(Componente, Otro)
            ;   conexion(Otro, Componente)
            ),
            Lista),
    list_to_set(Lista, Conectados).
