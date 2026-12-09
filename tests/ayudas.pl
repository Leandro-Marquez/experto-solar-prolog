% Utilidades comunes de las pruebas: simulacion de la entrada del usuario y comprobaciones
% sobre lo que imprime el programa. Las carga tests/correr.pl antes de las pruebas.

:- meta_predicate con_entrada(+, 0, -).

% con_entrada(+Texto, :Objetivo, -Salida): ejecuta el objetivo como si el usuario hubiera
% escrito el texto y devuelve todo lo que imprime. Al acabarse el texto la entrada da
% fin de archivo. Siempre restablece la entrada anterior.
con_entrada(Texto, Objetivo, Salida) :-
    setup_call_cleanup(
        (   open_string(Texto, Flujo),
            set_stream(Flujo, eof_action(eof_code)),
            current_input(Anterior),
            set_input(Flujo)
        ),
        with_output_to(string(Salida), Objetivo),
        (   set_input(Anterior),
            close(Flujo)
        )).

% lineas(+Cantidad, +Respuesta, -Texto): la misma respuesta repetida en Cantidad lineas.
lineas(Cantidad, Respuesta, Texto) :-
    with_output_to(string(Texto),
                   forall(between(1, Cantidad, _),
                          format("~w~n", [Respuesta]))).

% igual_a_lineas(+Salida, +Lineas): la salida es exactamente esas lineas, cada una
% terminada en salto de linea.
igual_a_lineas(Salida, Lineas) :-
    atomic_list_concat(Lineas, '\n', Texto),
    atom_concat(Texto, '\n', Esperado),
    atom_string(Esperado, Salida).

% contiene_lineas(+Salida, +Lineas): la salida contiene ese bloque de lineas.
contiene_lineas(Salida, Lineas) :-
    atomic_list_concat(Lineas, '\n', Texto),
    atom_concat(Texto, '\n', Esperado),
    once(sub_string(Salida, _, _, _, Esperado)).

% cuenta(+Salida, +Texto, -Veces): cuantas veces aparece el texto en la salida.
cuenta(Salida, Texto, Veces) :-
    aggregate_all(count, sub_string(Salida, _, _, _, Texto), Veces).
