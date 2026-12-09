% Pruebas de los componentes: cobertura de sintomas y diagnosticos y conexiones.


:- use_module(library(plunit)).

% Unidad de pruebas: componentes.
:- begin_tests(componentes).

% Prueba: todo sintoma tiene un componente.
test(todo_sintoma_tiene_un_componente, true(Sin_componente == [])) :-
    findall(Sintoma,
            (   sintoma(Sintoma, _),
                \+ sintoma_en(Sintoma, _)
            ),
            Sin_componente).

% Prueba: cada sintoma pertenece a un solo componente.
test(cada_sintoma_pertenece_a_un_solo_componente) :-
    findall(Sintoma, sintoma_en(Sintoma, _), Sintomas),
    is_set(Sintomas).

% Prueba: todo diagnostico tiene un componente.
test(todo_diagnostico_tiene_un_componente, true(Sin_componente == [])) :-
    findall(Diagnostico,
            (   diagnostico(Diagnostico, _, _),
                \+ diagnostico_en(Diagnostico, _)
            ),
            Sin_componente).

% Prueba: cada diagnostico pertenece a un solo componente.
test(cada_diagnostico_pertenece_a_un_solo_componente) :-
    findall(Diagnostico, diagnostico_en(Diagnostico, _), Diagnosticos),
    is_set(Diagnosticos).

% Prueba: no hay componentes asignados a sintomas inexistentes.
test(no_hay_componentes_asignados_a_sintomas_inexistentes, true(Huerfanos == [])) :-
    findall(Sintoma,
            (   sintoma_en(Sintoma, _),
                \+ sintoma(Sintoma, _)
            ),
            Huerfanos).

% Prueba: no hay componentes asignados a diagnosticos inexistentes.
test(no_hay_componentes_asignados_a_diagnosticos_inexistentes, true(Huerfanos == [])) :-
    findall(Diagnostico,
            (   diagnostico_en(Diagnostico, _),
                \+ diagnostico(Diagnostico, _, _)
            ),
            Huerfanos).

% Prueba: los componentes asignados existen.
test(los_componentes_asignados_existen, true(Inexistentes == [])) :-
    findall(Componente,
            (   (   sintoma_en(_, Componente)
                ;   diagnostico_en(_, Componente)
                ),
                \+ componente(Componente, _)
            ),
            Lista),
    sort(Lista, Inexistentes).

% Prueba: todo componente tiene sintomas y diagnosticos.
test(todo_componente_tiene_sintomas_y_diagnosticos, true(Sin_uso == [])) :-
    findall(Componente,
            (   componente(Componente, _),
                (   \+ sintoma_en(_, Componente)
                ;   \+ diagnostico_en(_, Componente)
                )
            ),
            Sin_uso).

% Prueba: los componentes no se repiten y tienen nombre.
test(los_componentes_no_se_repiten_y_tienen_nombre, true(Invalidos == [])) :-
    findall(Componente, componente(Componente, _), Componentes),
    is_set(Componentes),
    findall(Componente,
            (   componente(Componente, Nombre),
                \+ (atom(Nombre), Nombre \== '')
            ),
            Invalidos).

% Prueba: las conexiones unen componentes que existen.
test(las_conexiones_unen_componentes_que_existen, true(Invalidas == [])) :-
    findall(Origen-Destino,
            (   conexion(Origen, Destino),
                (   \+ componente(Origen, _)
                ;   \+ componente(Destino, _)
                )
            ),
            Invalidas).

% Prueba: todo componente esta conectado con otro.
test(todo_componente_esta_conectado_con_otro, true(Aislados == [])) :-
    findall(Componente,
            (   componente(Componente, _),
                componentes_conectados(Componente, [])
            ),
            Aislados).

% Prueba: el inversor se conecta con todos los demas.
test(el_inversor_se_conecta_con_todos_los_demas) :-
    componentes_conectados(inversor, Conectados),
    Conectados == [carga, paneles, bateria, red, configuracion].

% Prueba: los paneles solo se conectan con el inversor.
test(los_paneles_solo_se_conectan_con_el_inversor) :-
    componentes_conectados(paneles, Conectados),
    Conectados == [inversor].

% Prueba: los componentes afectados siguen el orden de gravedad.
test(los_componentes_afectados_siguen_el_orden_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bornes_sulfatados, cortes_de_red_frecuentes,
                              descargas_al_tocar_equipos],
                             Resultados),
    componentes_afectados(Resultados, Componentes),
    Componentes == [red, bateria].

% Prueba: los componentes afectados no se repiten.
test(los_componentes_afectados_no_se_repiten,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, olor_acido_bateria], Resultados),
    length(Resultados, Cantidad),
    Cantidad == 2,
    componentes_afectados(Resultados, Componentes),
    Componentes == [bateria].

% Prueba: un dano en la bateria y otro en los paneles afectan a los dos.
test(un_dano_en_la_bateria_y_otro_en_los_paneles_afectan_a_los_dos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, cable_pv_danado], Resultados),
    componentes_afectados(Resultados, Componentes),
    Componentes == [bateria, paneles].

% Prueba: sin resultados no hay componentes afectados.
test(sin_resultados_no_hay_componentes_afectados) :-
    componentes_afectados([], Componentes),
    Componentes == [].

% Prueba: un diagnostico encadenado tambien tiene componente.
test(un_diagnostico_encadenado_tambien_tiene_componente) :-
    diagnostico_en(apagon_inminente, Componente),
    Componente == bateria.

:- end_tests(componentes).
