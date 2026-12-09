mostrar_resultados([]) :-
    !,
    format("No se encontro ninguna causa con los sintomas indicados.~n").
mostrar_resultados(Resultados) :-
    length(Resultados, Total),
    format("Causas probables (~d), de mayor a menor gravedad:~n", [Total]),
    mostrar_causas(Resultados, 1),
    nl,
    mostrar_resumen_de_gravedad(Resultados),
    mostrar_componentes_a_revisar(Resultados).

mostrar_causas([], _).
mostrar_causas([resultado(Diagnostico, Gravedad, Recomendacion, _)|Resto], Numero) :-
    upcase_atom(Gravedad, Etiqueta),
    nombre_de_componente(Diagnostico, Componente),
    format("~n~d. ~w [~w]~n", [Numero, Diagnostico, Etiqueta]),
    format("   Componente: ~w~n", [Componente]),
    format("   Recomendacion: ~w~n", [Recomendacion]),
    Siguiente is Numero + 1,
    mostrar_causas(Resto, Siguiente).

nombre_de_componente(Diagnostico, Nombre) :-
    diagnostico_en(Diagnostico, Componente),
    componente(Componente, Nombre).

mostrar_resumen_de_gravedad(Resultados) :-
    findall(Gravedad,
            member(resultado(_, Gravedad, _, _), Resultados),
            Gravedades),
    contar(critico, Gravedades, Criticos),
    contar(advertencia, Gravedades, Advertencias),
    contar(informativo, Gravedades, Informativos),
    format("Resumen por gravedad: critico ~d, advertencia ~d, informativo ~d.~n",
           [Criticos, Advertencias, Informativos]).

mostrar_componentes_a_revisar(Resultados) :-
    componentes_afectados(Resultados, Componentes),
    findall(Nombre,
            (   member(Componente, Componentes),
                componente(Componente, Nombre)
            ),
            Nombres),
    atomic_list_concat(Nombres, ', ', Texto),
    format("Componentes a revisar: ~w~n", [Texto]).

contar(Elemento, Lista, Cantidad) :-
    aggregate_all(count, member(Elemento, Lista), Cantidad).
