% Explicaciones del razonamiento: "como" se llego a una causa y "por que" se hace una
% pregunta. Las dos salen del arbol de prueba y del contexto que construye el motor.

% explicar_como(+Resultado): imprime como se llego a una causa, recorriendo su arbol de
% prueba. Cada nivel de reglas se desplaza dos espacios a la derecha.
explicar_como(resultado(Diagnostico, _, _, Prueba)) :-
    format("Como se llego a ~w:~n", [Diagnostico]),
    explicar_prueba(Prueba, 1).

% explicar_prueba(+Prueba, +Nivel): un sintoma se muestra con su descripcion.
explicar_prueba(hecho(Sintoma), Nivel) :-
    sintoma(Sintoma, Descripcion),
    sangria(Nivel),
    format("- ~w: confirmado~n", [Descripcion]).
% Una regla se muestra con su identificador y despues, un nivel mas adentro, las
% pruebas de sus condiciones.
explicar_prueba(regla(Id, Conclusion, Pruebas), Nivel) :-
    sangria(Nivel),
    format("Regla ~w: ~w se cumple porque:~n", [Id, Conclusion]),
    Siguiente is Nivel + 1,
    forall(member(Prueba, Pruebas), explicar_prueba(Prueba, Siguiente)).

% sangria(+Nivel): imprime dos espacios por cada nivel.
sangria(Nivel) :-
    Espacios is Nivel * 2,
    format("~*c", [Espacios, 32]).

% explicar_por_que(+Sintoma, +Contexto): explica por que se pregunta un sintoma, a partir
% de la pila de reglas en curso. Sin contexto no hay regla que mencionar.
explicar_por_que(_, []) :-
    !,
    format("Esta pregunta no forma parte de ninguna regla en curso.~n").
explicar_por_que(Sintoma, Contexto) :-
    explicar_niveles(Contexto, Sintoma, primero).

% explicar_niveles(+Contexto, +Actual, +Nivel): una frase por cada regla de la pila, de la
% mas interna a la mas externa. Actual es lo que se esta comprobando en ese nivel.
explicar_niveles([], _, _).
explicar_niveles([regla(Id, Conclusion, Condiciones)|Resto], Actual, Nivel) :-
    (   Nivel == primero
    ->  format("Se pregunta esto porque se intenta comprobar ~w con la regla ~w:~n",
               [Conclusion, Id])
    ;   format("que a su vez hace falta para ~w, con la regla ~w:~n", [Conclusion, Id])
    ),
    listar_condiciones(Condiciones, Actual, antes),
    explicar_niveles(Resto, Conclusion, siguiente).

% listar_condiciones(+Condiciones, +Actual, +Estado): estado de cada condicion de la regla.
% Las anteriores a la actual ya se cumplen (la regla se comprueba en orden), la actual
% se esta comprobando y las siguientes estan pendientes.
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

% Un sintoma se pregunta; una conclusion intermedia se comprueba con otras reglas.
etiqueta_actual(Condicion, 'se esta preguntando ahora') :-
    sintoma(Condicion, _),
    !.
etiqueta_actual(_, 'se esta comprobando').

% Los sintomas se muestran con su descripcion y las conclusiones por su nombre.
texto_de(Condicion, Texto) :-
    (   sintoma(Condicion, Descripcion)
    ->  Texto = Descripcion
    ;   Texto = Condicion
    ).
