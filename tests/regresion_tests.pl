% Suite de regresion: cada diagnostico y cada regla se pueden alcanzar.


:- use_module(library(plunit)).

% Unidad de pruebas: regresion.
:- begin_tests(regresion).

% derivacion(+Objetivo, -Sintomas): sintomas que bastan para demostrar el objetivo (una
% alternativa por cada regla).
derivacion(Objetivo, [Objetivo]) :-
    sintoma(Objetivo, _),
    !.
derivacion(Objetivo, Sintomas) :-
    regla(_, Objetivo, Condiciones),
    derivacion_de_todas(Condiciones, Sintomas).

% derivacion_de_todas(+Condiciones, -Sintomas): sintomas que demuestran todas las condiciones.
derivacion_de_todas([], []).
derivacion_de_todas([Condicion|Resto], Sintomas) :-
    derivacion(Condicion, Primeros),
    derivacion_de_todas(Resto, Siguientes),
    append(Primeros, Siguientes, Juntos),
    sort(Juntos, Sintomas).

% regla_alcanzable(+Id): hay sintomas con los que la conclusion se demuestra con esa regla.
regla_alcanzable(Id) :-
    regla(Id, Conclusion, Condiciones),
    derivacion_de_todas(Condiciones, Sintomas),
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)),
    demostrar(Conclusion, regla(Id, Conclusion, _)),
    !.

% Prueba: todo diagnostico tiene alguna derivacion.
test(todo_diagnostico_tiene_alguna_derivacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, _),
                \+ derivacion(Diagnostico, _)
            ),
            Sin_derivacion),
    Sin_derivacion == [].

% Prueba: todo diagnostico se alcanza con cada una de sus derivaciones.
test(todo_diagnostico_se_alcanza_con_cada_una_de_sus_derivaciones,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Diagnostico-Sintomas,
            (   diagnostico(Diagnostico, _, _),
                derivacion(Diagnostico, Sintomas),
                diagnosticar(Sintomas, Diagnosticos),
                \+ memberchk(Diagnostico, Diagnosticos)
            ),
            Fallos),
    Fallos == [].

% Prueba: toda regla es alcanzable.
test(toda_regla_es_alcanzable,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Id,
            (   regla(Id, _, _),
                \+ regla_alcanzable(Id)
            ),
            Inalcanzables),
    Inalcanzables == [].

% Prueba: todo sintoma forma parte de alguna derivacion.
test(todo_sintoma_forma_parte_de_alguna_derivacion) :-
    findall(Sintoma,
            (   sintoma(Sintoma, _),
                \+ (   diagnostico(Diagnostico, _, _),
                       derivacion(Diagnostico, Sintomas),
                       memberchk(Sintoma, Sintomas)
                   )
            ),
            Sin_uso),
    Sin_uso == [].

% Prueba: el orden de los sintomas no cambia el resultado.
test(el_orden_de_los_sintomas_no_cambia_el_resultado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Diagnostico-Sintomas,
            (   diagnostico(Diagnostico, _, _),
                derivacion(Diagnostico, Sintomas),
                diagnosticar(Sintomas, Normal),
                reverse(Sintomas, Invertidos),
                diagnosticar(Invertidos, Inverso),
                Normal \== Inverso
            ),
            Distintos),
    Distintos == [].

% Prueba: el modo interactivo coincide con el normal para cada derivacion.
test(el_modo_interactivo_coincide_con_el_normal_para_cada_derivacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    findall(Diagnostico-Sintomas,
            (   diagnostico(Diagnostico, _, _),
                derivacion(Diagnostico, Sintomas),
                diagnosticar_con_pruebas(Sintomas, Normal),
                con_entrada("", diagnosticar_preguntando(Sintomas, Preguntando), _),
                Normal \== Preguntando
            ),
            Distintos),
    Distintos == [].

% Prueba: la base de conocimientos conserva su tamano.
test(la_base_de_conocimientos_conserva_su_tamano) :-
    aggregate_all(count, sintoma(_, _), Sintomas),
    aggregate_all(count, diagnostico(_, _, _), Diagnosticos),
    aggregate_all(count, regla(_, _, _), Reglas),
    aggregate_all(count, componente(_, _), Componentes),
    findall(Conclusion,
            (   regla(_, Conclusion, _),
                \+ diagnostico(Conclusion, _, _)
            ),
            Intermedias),
    sort(Intermedias, Intermedias_distintas),
    length(Intermedias_distintas, Cantidad_intermedias),
    Sintomas == 44,
    Diagnosticos == 38,
    Reglas == 53,
    Componentes == 6,
    Cantidad_intermedias == 5.

% Prueba: listar reglas imprime una linea por regla.
test(listar_reglas_imprime_una_linea_por_regla) :-
    with_output_to(string(Salida), listar_reglas),
    split_string(Salida, "\n", "", Partes),
    exclude(==(""), Partes, Lineas),
    length(Lineas, Cantidad),
    aggregate_all(count, regla(_, _, _), Reglas),
    Cantidad == Reglas.

:- end_tests(regresion).
