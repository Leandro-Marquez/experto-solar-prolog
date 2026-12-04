:- use_module(library(plunit)).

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

:- begin_tests(dialogo).

test(interpreta_las_respuestas_validas, true(Errores == [])) :-
    findall(Texto-Obtenida,
            (   member(Texto-Esperada,
                       ["si"-si, "SI"-si, "  s  "-si, "s\u00ed"-si,
                        "no"-no, "N"-no,
                        "no se"-no_se, "No   SE"-no_se, "ns"-no_se, "?"-no_se]),
                (   interpretar_respuesta(Texto, Interpretada)
                ->  Obtenida = Interpretada
                ;   Obtenida = fallo
                ),
                Obtenida \== Esperada
            ),
            Errores).

test(interpreta_como_invalida_una_respuesta_desconocida, true(Errores == [])) :-
    findall(Texto-Obtenida,
            (   member(Texto, ["quizas", "", "   ", "si no", "claro"]),
                (   interpretar_respuesta(Texto, Interpretada)
                ->  Obtenida = Interpretada
                ;   Obtenida = fallo
                ),
                Obtenida \== invalida
            ),
            Errores).

test(el_fin_de_entrada_se_interpreta_como_no_se) :-
    interpretar_respuesta(end_of_file, Respuesta),
    Respuesta == no_se.

test(preguntar_devuelve_la_respuesta_del_usuario) :-
    con_entrada("si\n", preguntar(sin_red, Respuesta), _),
    Respuesta == si.

test(preguntar_acepta_no_se) :-
    con_entrada("no se\n", preguntar(sin_red, Respuesta), _),
    Respuesta == no_se.

test(preguntar_muestra_la_descripcion_del_sintoma) :-
    sintoma(sin_red, Descripcion),
    con_entrada("si\n", preguntar(sin_red, _), Salida),
    once(sub_string(Salida, _, _, _, Descripcion)).

test(preguntar_repite_si_la_respuesta_no_es_valida) :-
    con_entrada("quizas\nno\n", preguntar(sin_red, Respuesta), Salida),
    Respuesta == no,
    aggregate_all(count, sub_string(Salida, _, _, _, "Se cumple?"), Preguntas),
    Preguntas == 2.

test(preguntar_sin_mas_entrada_responde_no_se) :-
    con_entrada("", preguntar(sin_red, Respuesta), _),
    Respuesta == no_se.

:- end_tests(dialogo).

:- begin_tests(confirmar_sintoma).

test(pregunta_y_confirma_con_si,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("si\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

test(no_pregunta_lo_que_ya_esta_registrado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    con_entrada("", confirmar_sintoma(sin_red), Salida),
    Salida == "".

test(falla_con_no_y_lo_recuerda,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ con_entrada("no\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no.

test(falla_con_no_se_y_lo_recuerda,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ con_entrada("no se\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no_se.

test(guarda_la_respuesta_aunque_la_primera_sea_invalida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("tal vez\nsi\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

test(no_vuelve_a_preguntar_lo_ya_respondido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("no\nsi\n",
                (   \+ confirmar_sintoma(sin_red),
                    \+ confirmar_sintoma(sin_red)
                ),
                Salida),
    aggregate_all(count, sub_string(Salida, _, _, _, "Se cumple?"), Preguntas),
    Preguntas == 1.

:- end_tests(confirmar_sintoma).

:- begin_tests(diagnostico_interactivo).

nombres(Resultados, Nombres) :-
    findall(Nombre,
            member(resultado(Nombre, _, _, _), Resultados),
            Nombres).

test(no_pregunta_lo_que_ya_se_sabe,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(bateria_baja, Descripcion_bateria),
    sintoma(sin_red, Descripcion_red),
    con_entrada("", diagnosticar_preguntando([bateria_baja, sin_red], Resultados), Salida),
    nombres(Resultados, Nombres),
    Nombres == [riesgo_corte_por_bateria_baja],
    \+ sub_string(Salida, _, _, _, Descripcion_bateria),
    \+ sub_string(Salida, _, _, _, Descripcion_red).

test(pregunta_solo_lo_que_falta_para_confirmar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(bateria_baja, Descripcion_bateria),
    sintoma(sin_red, Descripcion_red),
    con_entrada("si\n", diagnosticar_preguntando([bateria_baja], Resultados), Salida),
    nombres(Resultados, Nombres),
    Nombres == [riesgo_corte_por_bateria_baja],
    once(sub_string(Salida, _, _, _, Descripcion_red)),
    \+ sub_string(Salida, _, _, _, Descripcion_bateria).

test(un_no_corta_la_regla_sin_preguntar_el_resto,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(sin_red, Descripcion_red),
    con_entrada("no\n", diagnosticar_preguntando([], Resultados), Salida),
    Resultados == [],
    \+ sub_string(Salida, _, _, _, Descripcion_red),
    \+ respuesta_de(sin_red, _).

test(un_sintoma_usado_en_varias_reglas_se_pregunta_una_sola_vez,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(hay_sol, Descripcion),
    con_entrada("no\nsi\nno\nno\nno\nno\nno\nno\nno\nno\nno\nno\nno\n",
                diagnosticar_preguntando([], _),
                Salida),
    aggregate_all(count, sub_string(Salida, _, _, _, Descripcion), Veces),
    Veces == 1.

test(se_hace_una_pregunta_por_cada_sintoma_necesario,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("no\nsi\nno\nno\nno\nno\nno\nno\nno\nno\nno\nno\nno\n",
                diagnosticar_preguntando([], Resultados),
                Salida),
    Resultados == [],
    aggregate_all(count, sub_string(Salida, _, _, _, "Se cumple?"), Preguntas),
    Preguntas == 13,
    respuestas_actuales(Respuestas),
    length(Respuestas, 13).

test(diagnostica_con_las_respuestas_del_usuario,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("no\nsi\nno\nsi\nno\nno\nno\nno\nno\nno\nno\nno\nno\n",
                diagnosticar_preguntando([],
                                         [resultado(revisar_paneles_o_fusible_pv,
                                                    Gravedad, _, Prueba)]),
                _),
    Gravedad == advertencia,
    Prueba == regla(paneles_01, revisar_paneles_o_fusible_pv,
                    [hecho(hay_sol), hecho(sin_carga_solar)]).

test(un_no_se_no_confirma_pero_tampoco_se_repite,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(hay_sol, Descripcion),
    con_entrada("no\nno se\n", diagnosticar_preguntando([], _), Salida),
    respuesta_de(hay_sol, Respuesta),
    Respuesta == no_se,
    aggregate_all(count, sub_string(Salida, _, _, _, Descripcion), Veces),
    Veces == 1.

test(coincide_con_el_diagnostico_sin_preguntas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    forall(member(Sintomas,
                  [ [],
                    [bateria_baja, sin_red, bateria_caliente],
                    [hay_sol, bateria_no_sube, sin_carga_solar],
                    [tipo_bateria_no_coincide, voltaje_bateria_alto, bateria_no_sube]
                  ]),
           (   diagnosticar_con_pruebas(Sintomas, Esperados),
               con_entrada("", diagnosticar_preguntando(Sintomas, Obtenidos), _),
               Obtenidos == Esperados
           )).

:- end_tests(diagnostico_interactivo).
