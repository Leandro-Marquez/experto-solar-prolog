% Comprobaciones de estructura: archivos, carga de la base de conocimientos y predicados publicos.


:- use_module(library(plunit)).

% Unidad de pruebas: estructura.
:- begin_tests(estructura).

% Prueba: existen los archivos del sistema.
test(existen_los_archivos_del_sistema, true(Faltan == [])) :-
    findall(Archivo,
            (   member(Archivo,
                       ['main.pl', 'motor.pl', 'sesion.pl', 'explicaciones.pl',
                        'presentacion.pl', 'menu.pl', 'README.md',
                        'kb/sintomas.pl', 'kb/diagnosticos.pl', 'kb/componentes.pl',
                        'kb/bateria.pl', 'kb/paneles.pl', 'kb/red.pl', 'kb/carga.pl',
                        'kb/configuracion.pl', 'kb/inferencias.pl']),
                \+ exists_file(Archivo)
            ),
            Faltan).

% Prueba: main carga todos los archivos de la kb.
test(main_carga_todos_los_archivos_de_la_kb, true(Sin_cargar == [])) :-
    read_file_to_terms('main.pl', Terminos, []),
    findall(Archivo, member((:- ensure_loaded(Archivo)), Terminos), Cargados),
    directory_files(kb, Entradas),
    findall(Ruta,
            (   member(Entrada, Entradas),
                file_name_extension(Base, pl, Entrada),
                atom_concat('kb/', Base, Ruta),
                \+ memberchk(Ruta, Cargados)
            ),
            Sin_cargar).

% Prueba: estan cargados los predicados publicos.
test(estan_cargados_los_predicados_publicos, true(Faltan == [])) :-
    findall(Nombre/Aridad,
            (   member(Nombre/Aridad,
                       [ diagnosticar/2, diagnosticar_con_pruebas/2,
                         diagnosticar_preguntando/2, demostrar/1, demostrar/2,
                         ordenar_por_gravedad/2, componentes_afectados/2,
                         componentes_conectados/2, registrar_hecho/1,
                         registrar_respuesta/2, respuesta_de/2, reiniciar_sesion/0,
                         preguntar/3, confirmar_sintoma/2, explicar_como/1,
                         explicar_por_que/2, mostrar_resultados/1, iniciar/0,
                         listar_reglas/0 ]),
                \+ current_predicate(user:Nombre/Aridad)
            ),
            Faltan).

% Prueba: los archivos de pruebas siguen el patron.
test(los_archivos_de_pruebas_siguen_el_patron, true(Fuera_de_patron == [])) :-
    directory_files(tests, Entradas),
    findall(Entrada,
            (   member(Entrada, Entradas),
                file_name_extension(_, pl, Entrada),
                \+ memberchk(Entrada, ['correr.pl', 'ayudas.pl']),
                \+ sub_atom(Entrada, _, _, 0, '_tests.pl')
            ),
            Fuera_de_patron).

:- end_tests(estructura).
