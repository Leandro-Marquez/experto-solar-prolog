:- use_module(library(plunit)).

:- begin_tests(base_de_conocimientos).

test(ids_de_reglas_unicos) :-
    findall(Id, regla(Id, _, _), Ids),
    is_set(Ids).

test(sintomas_sin_duplicados) :-
    findall(Sintoma, sintoma(Sintoma, _), Sintomas),
    is_set(Sintomas).

test(diagnosticos_sin_duplicados) :-
    findall(Diagnostico, diagnostico(Diagnostico, _, _), Diagnosticos),
    is_set(Diagnosticos).

test(sintomas_y_diagnosticos_no_comparten_nombre, true(Repetidos == [])) :-
    findall(Nombre,
            (   sintoma(Nombre, _),
                diagnostico(Nombre, _, _)
            ),
            Repetidos).

test(descripciones_de_sintomas_validas, true(Invalidos == [])) :-
    findall(Sintoma,
            (   sintoma(Sintoma, Descripcion),
                \+ (atom(Descripcion), Descripcion \== '')
            ),
            Invalidos).

test(gravedades_validas, true(Invalidos == [])) :-
    findall(Diagnostico,
            (   diagnostico(Diagnostico, Gravedad, _),
                \+ nivel_gravedad(Gravedad, _)
            ),
            Invalidos).

test(recomendaciones_validas, true(Invalidos == [])) :-
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, Recomendacion),
                \+ (atom(Recomendacion), Recomendacion \== '')
            ),
            Invalidos).

test(reglas_con_condiciones, true(Vacias == [])) :-
    findall(Id, regla(Id, _, []), Vacias).

test(todo_diagnostico_tiene_regla, true(Sin_regla == [])) :-
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, _),
                \+ regla(_, Diagnostico, _)
            ),
            Sin_regla).

test(conclusiones_son_diagnosticos_o_condiciones, true(Huerfanas == [])) :-
    findall(Conclusion,
            (   regla(_, Conclusion, _),
                \+ diagnostico(Conclusion, _, _),
                \+ (   regla(_, _, Condiciones),
                       memberchk(Conclusion, Condiciones)
                   )
            ),
            Lista),
    sort(Lista, Huerfanas).

test(condiciones_son_sintomas_o_conclusiones, true(Desconocidas == [])) :-
    findall(Condicion,
            (   regla(_, _, Condiciones),
                member(Condicion, Condiciones),
                \+ sintoma(Condicion, _),
                \+ regla(_, Condicion, _)
            ),
            Lista),
    sort(Lista, Desconocidas).

test(ninguna_descripcion_contiene_a_otra, true(Solapadas == [])) :-
    findall(Sintoma_corto-Sintoma_largo,
            (   sintoma(Sintoma_corto, Descripcion_corta),
                sintoma(Sintoma_largo, Descripcion_larga),
                Sintoma_corto \== Sintoma_largo,
                sub_atom(Descripcion_larga, _, _, _, Descripcion_corta)
            ),
            Solapadas).

test(todo_sintoma_se_usa_en_alguna_regla, true(Sin_uso == [])) :-
    findall(Sintoma,
            (   sintoma(Sintoma, _),
                \+ (   regla(_, _, Condiciones),
                       memberchk(Sintoma, Condiciones)
                   )
            ),
            Sin_uso).

:- end_tests(base_de_conocimientos).
