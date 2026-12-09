% Presentacion de los resultados de un diagnostico.

% mostrar_resultados(+Resultados): imprime las causas numeradas, de mayor a menor
% gravedad, con su componente y su recomendacion, y al final un resumen por gravedad
% y los componentes a revisar. Sin resultados lo dice.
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

% mostrar_causas(+Resultados, +Numero): una causa por bloque, con la gravedad en mayusculas.
mostrar_causas([], _).
mostrar_causas([resultado(Diagnostico, Gravedad, Recomendacion, _)|Resto], Numero) :-
    upcase_atom(Gravedad, Etiqueta),
    nombre_de_componente(Diagnostico, Componente),
    format("~n~d. ~w [~w]~n", [Numero, Diagnostico, Etiqueta]),
    format("   Componente: ~w~n", [Componente]),
    format("   Recomendacion: ~w~n", [Recomendacion]),
    Siguiente is Numero + 1,
    mostrar_causas(Resto, Siguiente).

% Nombre legible del componente de un diagnostico (kb/componentes.pl).
nombre_de_componente(Diagnostico, Nombre) :-
    diagnostico_en(Diagnostico, Componente),
    componente(Componente, Nombre).

% Cuantas causas hay de cada gravedad.
mostrar_resumen_de_gravedad(Resultados) :-
    findall(Gravedad,
            member(resultado(_, Gravedad, _, _), Resultados),
            Gravedades),
    contar(critico, Gravedades, Criticos),
    contar(advertencia, Gravedades, Advertencias),
    contar(informativo, Gravedades, Informativos),
    format("Resumen por gravedad: critico ~d, advertencia ~d, informativo ~d.~n",
           [Criticos, Advertencias, Informativos]).

% Componentes afectados, sin repetir.
mostrar_componentes_a_revisar(Resultados) :-
    componentes_afectados(Resultados, Componentes),
    findall(Nombre,
            (   member(Componente, Componentes),
                componente(Componente, Nombre)
            ),
            Nombres),
    atomic_list_concat(Nombres, ', ', Texto),
    format("Componentes a revisar: ~w~n", [Texto]).

% contar(+Elemento, +Lista, -Cantidad): veces que aparece el elemento en la lista.
contar(Elemento, Lista, Cantidad) :-
    aggregate_all(count, member(Elemento, Lista), Cantidad).
