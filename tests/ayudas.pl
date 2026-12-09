:- meta_predicate con_entrada(+, 0, -).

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

lineas(Cantidad, Respuesta, Texto) :-
    with_output_to(string(Texto),
                   forall(between(1, Cantidad, _),
                          format("~w~n", [Respuesta]))).

igual_a_lineas(Salida, Lineas) :-
    atomic_list_concat(Lineas, '\n', Texto),
    atom_concat(Texto, '\n', Esperado),
    atom_string(Esperado, Salida).

contiene_lineas(Salida, Lineas) :-
    atomic_list_concat(Lineas, '\n', Texto),
    atom_concat(Texto, '\n', Esperado),
    once(sub_string(Salida, _, _, _, Esperado)).

cuenta(Salida, Texto, Veces) :-
    aggregate_all(count, sub_string(Salida, _, _, _, Texto), Veces).
