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
