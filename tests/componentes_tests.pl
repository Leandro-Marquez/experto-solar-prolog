
:- use_module(library(plunit)).

:- begin_tests(componentes).

test(todo_sintoma_tiene_un_componente, true(Sin_componente == [])) :-
    findall(Sintoma,
            (   sintoma(Sintoma, _),
                \+ sintoma_en(Sintoma, _)
            ),
            Sin_componente).

test(cada_sintoma_pertenece_a_un_solo_componente) :-
    findall(Sintoma, sintoma_en(Sintoma, _), Sintomas),
    is_set(Sintomas).

test(todo_diagnostico_tiene_un_componente, true(Sin_componente == [])) :-
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, _),
                \+ diagnostico_en(Diagnostico, _)
            ),
            Sin_componente).

test(cada_diagnostico_pertenece_a_un_solo_componente) :-
    findall(Diagnostico, diagnostico_en(Diagnostico, _), Diagnosticos),
    is_set(Diagnosticos).

test(no_hay_componentes_asignados_a_sintomas_inexistentes, true(Huerfanos == [])) :-
    findall(Sintoma,
            (   sintoma_en(Sintoma, _),
                \+ sintoma(Sintoma, _)
            ),
            Huerfanos).

test(no_hay_componentes_asignados_a_diagnosticos_inexistentes, true(Huerfanos == [])) :-
    findall(Diagnostico,
            (   diagnostico_en(Diagnostico, _),
                \+ diagnostico(Diagnostico, _, _)
            ),
            Huerfanos).

test(los_componentes_asignados_existen, true(Inexistentes == [])) :-
    findall(Componente,
            (   (   sintoma_en(_, Componente)
                ;   diagnostico_en(_, Componente)
                ),
                \+ componente(Componente, _)
            ),
            Lista),
    sort(Lista, Inexistentes).

test(todo_componente_tiene_sintomas_y_diagnosticos, true(Sin_uso == [])) :-
    findall(Componente,
            (   componente(Componente, _),
                (   \+ sintoma_en(_, Componente)
                ;   \+ diagnostico_en(_, Componente)
                )
            ),
            Sin_uso).

test(los_componentes_no_se_repiten_y_tienen_nombre, true(Invalidos == [])) :-
    findall(Componente, componente(Componente, _), Componentes),
    is_set(Componentes),
    findall(Componente,
            (   componente(Componente, Nombre),
                \+ (atom(Nombre), Nombre \== '')
            ),
            Invalidos).

test(las_conexiones_unen_componentes_que_existen, true(Invalidas == [])) :-
    findall(Origen-Destino,
            (   conexion(Origen, Destino),
                (   \+ componente(Origen, _)
                ;   \+ componente(Destino, _)
                )
            ),
            Invalidas).

test(todo_componente_esta_conectado_con_otro, true(Aislados == [])) :-
    findall(Componente,
            (   componente(Componente, _),
                componentes_conectados(Componente, [])
            ),
            Aislados).

test(el_inversor_se_conecta_con_todos_los_demas) :-
    componentes_conectados(inversor, Conectados),
    Conectados == [carga, paneles, bateria, red, configuracion].

test(los_paneles_solo_se_conectan_con_el_inversor) :-
    componentes_conectados(paneles, Conectados),
    Conectados == [inversor].

test(los_componentes_afectados_siguen_el_orden_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bornes_sulfatados, cortes_de_red_frecuentes,
                              descargas_al_tocar_equipos],
                             Resultados),
    componentes_afectados(Resultados, Componentes),
    Componentes == [red, bateria].

test(los_componentes_afectados_no_se_repiten,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, olor_acido_bateria], Resultados),
    length(Resultados, Cantidad),
    Cantidad == 2,
    componentes_afectados(Resultados, Componentes),
    Componentes == [bateria].

test(un_dano_en_la_bateria_y_otro_en_los_paneles_afectan_a_los_dos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, cable_pv_danado], Resultados),
    componentes_afectados(Resultados, Componentes),
    Componentes == [bateria, paneles].

test(sin_resultados_no_hay_componentes_afectados) :-
    componentes_afectados([], Componentes),
    Componentes == [].

test(un_diagnostico_encadenado_tambien_tiene_componente) :-
    diagnostico_en(apagon_inminente, Componente),
    Componente == bateria.

:- end_tests(componentes).
