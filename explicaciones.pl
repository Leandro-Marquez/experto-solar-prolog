explicar_como(resultado(Diagnostico, _, _, Prueba)) :-
    format("Como se llego a ~w:~n", [Diagnostico]),
    explicar_prueba(Prueba, 1).

explicar_prueba(hecho(Sintoma), Nivel) :-
    sintoma(Sintoma, Descripcion),
    sangria(Nivel),
    format("- ~w: confirmado~n", [Descripcion]).
explicar_prueba(regla(Id, Conclusion, Pruebas), Nivel) :-
    sangria(Nivel),
    format("Regla ~w: ~w se cumple porque:~n", [Id, Conclusion]),
    Siguiente is Nivel + 1,
    forall(member(Prueba, Pruebas), explicar_prueba(Prueba, Siguiente)).

sangria(Nivel) :-
    Espacios is Nivel * 2,
    format("~*c", [Espacios, 32]).

explicar_por_que(_, []) :-
    !,
    format("Esta pregunta no forma parte de ninguna regla en curso.~n").
explicar_por_que(Sintoma, Contexto) :-
    explicar_niveles(Contexto, Sintoma, primero).

explicar_niveles([], _, _).
explicar_niveles([regla(Id, Conclusion, Condiciones)|Resto], Actual, Nivel) :-
    (   Nivel == primero
    ->  format("Se pregunta esto porque se intenta comprobar ~w con la regla ~w:~n",
               [Conclusion, Id])
    ;   format("que a su vez hace falta para ~w, con la regla ~w:~n", [Conclusion, Id])
    ),
    listar_condiciones(Condiciones, Actual, antes),
    explicar_niveles(Resto, Conclusion, siguiente).

listar_condiciones([], _, _).
listar_condiciones([Condicion|Resto], Actual, Estado) :-
    (   Condicion == Actual
    ->  etiqueta_actual(Condicion, Etiqueta),
        Siguiente = despues
    ;   Estado == antes
    ->  Etiqueta = 'ya se cumple',
        Siguiente = antes
    ;   Etiqueta = pendiente,
        Siguiente = despues
    ),
    texto_de(Condicion, Texto),
    format("  - ~w: ~w~n", [Texto, Etiqueta]),
    listar_condiciones(Resto, Actual, Siguiente).

etiqueta_actual(Condicion, 'se esta preguntando ahora') :-
    sintoma(Condicion, _),
    !.
etiqueta_actual(_, 'se esta comprobando').

texto_de(Condicion, Texto) :-
    (   sintoma(Condicion, Descripcion)
    ->  Texto = Descripcion
    ;   Texto = Condicion
    ).
