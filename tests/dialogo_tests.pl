% Pruebas del dialogo: interpretacion de respuestas, preguntas y diagnostico interactivo.

:- use_module(library(plunit)).

% Unidad de pruebas: dialogo.
:- begin_tests(dialogo).

% Prueba: interpreta las respuestas validas.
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

% Prueba: interpreta como invalida una respuesta desconocida.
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

% Prueba: el fin de entrada se interpreta como no se.
test(el_fin_de_entrada_se_interpreta_como_no_se) :-
    interpretar_respuesta(end_of_file, Respuesta),
    Respuesta == no_se.

% Prueba: preguntar devuelve la respuesta del usuario.
test(preguntar_devuelve_la_respuesta_del_usuario) :-
    con_entrada("si\n", preguntar(sin_red, Respuesta), _),
    Respuesta == si.

% Prueba: preguntar acepta no se.
test(preguntar_acepta_no_se) :-
    con_entrada("no se\n", preguntar(sin_red, Respuesta), _),
    Respuesta == no_se.

% Prueba: preguntar muestra la descripcion del sintoma.
test(preguntar_muestra_la_descripcion_del_sintoma) :-
    sintoma(sin_red, Descripcion),
    con_entrada("si\n", preguntar(sin_red, _), Salida),
    once(sub_string(Salida, _, _, _, Descripcion)).

% Prueba: preguntar repite si la respuesta no es valida.
test(preguntar_repite_si_la_respuesta_no_es_valida) :-
    con_entrada("quizas\nno\n", preguntar(sin_red, Respuesta), Salida),
    Respuesta == no,
    aggregate_all(count, sub_string(Salida, _, _, _, "Se cumple?"), Preguntas),
    Preguntas == 2.

% Prueba: preguntar sin mas entrada responde no se.
test(preguntar_sin_mas_entrada_responde_no_se) :-
    con_entrada("", preguntar(sin_red, Respuesta), _),
    Respuesta == no_se.

:- end_tests(dialogo).

% Unidad de pruebas: confirmar_sintoma.
:- begin_tests(confirmar_sintoma).

% Prueba: pregunta y confirma con si.
test(pregunta_y_confirma_con_si,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("si\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

% Prueba: no pregunta lo que ya esta registrado.
test(no_pregunta_lo_que_ya_esta_registrado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    con_entrada("", confirmar_sintoma(sin_red), Salida),
    Salida == "".

% Prueba: falla con no y lo recuerda.
test(falla_con_no_y_lo_recuerda,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ con_entrada("no\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no.

% Prueba: falla con no se y lo recuerda.
test(falla_con_no_se_y_lo_recuerda,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ con_entrada("no se\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == no_se.

% Prueba: guarda la respuesta aunque la primera sea invalida.
test(guarda_la_respuesta_aunque_la_primera_sea_invalida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("tal vez\nsi\n", confirmar_sintoma(sin_red), _),
    respuesta_de(sin_red, Respuesta),
    Respuesta == si.

% Prueba: no vuelve a preguntar lo ya respondido.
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

% Unidad de pruebas: diagnostico_interactivo.
:- begin_tests(diagnostico_interactivo).

% nombres(+Resultados, -Nombres): nombres de los diagnosticos de una lista de resultados.
nombres(Resultados, Nombres) :-
    findall(Nombre,
            member(resultado(Nombre, _, _, _), Resultados),
            Nombres).

% Prueba: no pregunta lo que ya se sabe.
test(no_pregunta_lo_que_ya_se_sabe,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(bateria_baja, Descripcion_bateria),
    sintoma(sin_red, Descripcion_red),
    con_entrada("", diagnosticar_preguntando([bateria_baja, sin_red], Resultados), Salida),
    nombres(Resultados, Nombres),
    Nombres == [riesgo_corte_por_bateria_baja],
    \+ sub_string(Salida, _, _, _, Descripcion_bateria),
    \+ sub_string(Salida, _, _, _, Descripcion_red).

% Prueba: pregunta solo lo que falta para confirmar.
test(pregunta_solo_lo_que_falta_para_confirmar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(bateria_baja, Descripcion_bateria),
    sintoma(sin_red, Descripcion_red),
    con_entrada("si\n", diagnosticar_preguntando([bateria_baja], Resultados), Salida),
    nombres(Resultados, Nombres),
    Nombres == [riesgo_corte_por_bateria_baja],
    once(sub_string(Salida, _, _, _, Descripcion_red)),
    \+ sub_string(Salida, _, _, _, Descripcion_bateria).

% Prueba: un no corta la regla sin preguntar el resto.
test(un_no_corta_la_regla_sin_preguntar_el_resto,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(sin_red, Descripcion_red),
    con_entrada("no\n", diagnosticar_preguntando([], Resultados), Salida),
    Resultados == [],
    \+ sub_string(Salida, _, _, _, Descripcion_red),
    \+ respuesta_de(sin_red, _).

% Prueba: un sintoma usado en varias reglas se pregunta una sola vez.
test(un_sintoma_usado_en_varias_reglas_se_pregunta_una_sola_vez,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(hay_sol, Descripcion),
    lineas(80, no, Entrada),
    con_entrada(Entrada, diagnosticar_preguntando([], _), Salida),
    aggregate_all(count, sub_string(Salida, _, _, _, Descripcion), Veces),
    Veces == 1.

% Prueba: cada pregunta corresponde a un sintoma distinto.
test(cada_pregunta_corresponde_a_un_sintoma_distinto,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    lineas(80, no, Entrada),
    con_entrada(Entrada, diagnosticar_preguntando([], Resultados), Salida),
    Resultados == [],
    aggregate_all(count, sub_string(Salida, _, _, _, "Se cumple?"), Preguntas),
    respuestas_actuales(Respuestas),
    length(Respuestas, Respondidas),
    Preguntas == Respondidas,
    Preguntas > 0,
    \+ (   sintoma(_, Descripcion),
           aggregate_all(count, sub_string(Salida, _, _, _, Descripcion), Veces),
           Veces > 1
       ).

% Prueba: diagnostica con las respuestas del usuario.
test(diagnostica_con_las_respuestas_del_usuario,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("si\nsi\n",
                diagnosticar_preguntando([],
                                         [resultado(riesgo_corte_por_bateria_baja,
                                                    Gravedad, _, Prueba)]),
                _),
    Gravedad == critico,
    Prueba == regla(bateria_01, riesgo_corte_por_bateria_baja,
                    [hecho(bateria_baja), hecho(sin_red)]).

% Prueba: un no se no confirma pero tampoco se repite.
test(un_no_se_no_confirma_pero_tampoco_se_repite,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sintoma(hay_sol, Descripcion),
    lineas(80, 'no se', Entrada),
    con_entrada(Entrada, diagnosticar_preguntando([], _), Salida),
    respuesta_de(hay_sol, Respuesta),
    Respuesta == no_se,
    aggregate_all(count, sub_string(Salida, _, _, _, Descripcion), Veces),
    Veces == 1.

% Prueba: coincide con el diagnostico sin preguntas.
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
