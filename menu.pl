iniciar :-
    format("~nExperto Solar: diagnostico de fallas en instalaciones solares~n"),
    menu_principal.

menu_principal :-
    mostrar_menu,
    leer_linea(Linea),
    opcion_del_menu(Linea, Opcion),
    ejecutar_opcion(Opcion).

mostrar_menu :-
    format("~nQue desea hacer?~n"),
    format("  1. Diagnosticar respondiendo preguntas~n"),
    format("  2. Diagnosticar indicando los sintomas conocidos~n"),
    format("  3. Ver los componentes y sus sintomas~n"),
    format("  4. Ver las reglas~n"),
    format("  5. Salir~n"),
    format("Opcion: "),
    flush_output.

leer_linea(Linea) :-
    current_input(Entrada),
    read_line_to_string(Entrada, Leida),
    (   Leida == end_of_file
    ->  Linea = end_of_file
    ;   normalize_space(atom(Linea), Leida)
    ).

opcion_del_menu(end_of_file, salir) :-
    !.
opcion_del_menu(Linea, Opcion) :-
    downcase_atom(Linea, Minusculas),
    (   opcion_valida(Minusculas, Encontrada)
    ->  Opcion = Encontrada
    ;   Opcion = invalida
    ).

opcion_valida('1', preguntas).
opcion_valida('2', sintomas_conocidos).
opcion_valida('3', componentes).
opcion_valida('4', reglas).
opcion_valida('5', salir).
opcion_valida(salir, salir).

ejecutar_opcion(salir) :-
    !,
    format("~nHasta luego.~n").
ejecutar_opcion(preguntas) :-
    !,
    diagnosticar_con_preguntas,
    menu_principal.
ejecutar_opcion(sintomas_conocidos) :-
    !,
    diagnosticar_sintomas_conocidos,
    menu_principal.
ejecutar_opcion(componentes) :-
    !,
    listar_componentes,
    menu_principal.
ejecutar_opcion(reglas) :-
    !,
    format("~nReglas del sistema, una por linea:~n"),
    listar_reglas,
    menu_principal.
ejecutar_opcion(invalida) :-
    format("~nOpcion no valida.~n"),
    menu_principal.

diagnosticar_con_preguntas :-
    diagnosticar_preguntando([], Resultados),
    nl,
    presentar_y_explicar(Resultados).

diagnosticar_sintomas_conocidos :-
    format("~nIndique los sintomas separados por comas (por ejemplo: bateria_baja, sin_red):~n> "),
    flush_output,
    leer_linea(Linea),
    sintomas_de_la_linea(Linea, Sintomas),
    (   Sintomas == []
    ->  format("~nNo indico ningun sintoma.~n")
    ;   catch(diagnosticar_con_pruebas(Sintomas, Resultados),
              error(existence_error(sintoma, Desconocido), _),
              (   format("~nSintoma desconocido: ~w~n", [Desconocido]),
                  fail
              ))
    ->  nl,
        presentar_y_explicar(Resultados)
    ;   true
    ).

sintomas_de_la_linea(end_of_file, []) :-
    !.
sintomas_de_la_linea(Linea, Sintomas) :-
    split_string(Linea, ",", " ", Partes),
    findall(Sintoma,
            (   member(Parte, Partes),
                Parte \== "",
                atom_string(Original, Parte),
                downcase_atom(Original, Sintoma)
            ),
            Sintomas).

presentar_y_explicar(Resultados) :-
    mostrar_resultados(Resultados),
    ofrecer_explicaciones(Resultados).

ofrecer_explicaciones([]) :-
    !.
ofrecer_explicaciones(Resultados) :-
    length(Resultados, Total),
    format("~nEscriba el numero de una causa (1-~d) para ver como se llego a ella, o pulse Enter para volver: ",
           [Total]),
    flush_output,
    leer_linea(Linea),
    (   numero_entre(Linea, 1, Total, Numero)
    ->  nth1(Numero, Resultados, Resultado),
        nl,
        explicar_como(Resultado),
        ofrecer_explicaciones(Resultados)
    ;   true
    ).

numero_entre(Linea, Minimo, Maximo, Numero) :-
    atom_codes(Linea, Codigos),
    Codigos \== [],
    forall(member(Codigo, Codigos), code_type(Codigo, digit)),
    number_codes(Numero, Codigos),
    between(Minimo, Maximo, Numero).

listar_componentes :-
    forall(componente(Componente, Nombre),
           (   componentes_conectados(Componente, Conectados),
               findall(Nombre_conectado,
                       (   member(Otro, Conectados),
                           componente(Otro, Nombre_conectado)
                       ),
                       Nombres),
               atomic_list_concat(Nombres, ', ', Texto),
               format("~n~w (~w)~n", [Nombre, Componente]),
               format("  Conectado con: ~w~n", [Texto]),
               forall(sintoma_en(Sintoma, Componente),
                      (   sintoma(Sintoma, Descripcion),
                          format("  - ~w: ~w~n", [Sintoma, Descripcion])
                      ))
           )).
