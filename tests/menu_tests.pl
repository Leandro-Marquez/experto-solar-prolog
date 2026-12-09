% Pruebas del menu interactivo con entradas simuladas.


:- use_module(library(plunit)).

% Unidad de pruebas: menu.
:- begin_tests(menu).

% Prueba: muestra el titulo el menu y se despide al elegir salir.
test(muestra_el_titulo_el_menu_y_se_despide_al_elegir_salir,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("5\n", iniciar, Salida),
    igual_a_lineas(Salida, [ '',
                    'Experto Solar: diagnostico de fallas en instalaciones solares',
                    '',
                    'Que desea hacer?',
                    '  1. Diagnosticar respondiendo preguntas',
                    '  2. Diagnosticar indicando los sintomas conocidos',
                    '  3. Ver los componentes y sus sintomas',
                    '  4. Ver las reglas',
                    '  5. Salir',
                    'Opcion: ',
                    'Hasta luego.'
                  ]).

% Prueba: al acabarse la entrada sale sin quedarse en un bucle.
test(al_acabarse_la_entrada_sale_sin_quedarse_en_un_bucle,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("5\n", iniciar, Con_salir),
    con_entrada("", iniciar, Sin_entrada),
    Con_salir == Sin_entrada.

% Prueba: acepta la palabra salir en mayusculas y con espacios.
test(acepta_la_palabra_salir_en_mayusculas_y_con_espacios,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("   SALIR  \n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Hasta luego.")).

% Prueba: una opcion no valida se avisa y vuelve al menu.
test(una_opcion_no_valida_se_avisa_y_vuelve_al_menu,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("9\n5\n", iniciar, Salida),
    cuenta(Salida, "Opcion no valida.", Avisos),
    Avisos == 1,
    cuenta(Salida, "Que desea hacer?", Menus),
    Menus == 2.

% Prueba: muestra los componentes con sus conexiones y sintomas.
test(muestra_los_componentes_con_sus_conexiones_y_sintomas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("3\n5\n", iniciar, Salida),
    contiene_lineas(Salida, [ '',
                    'Inversor (inversor)',
                    '  Conectado con: Cargas conectadas, Paneles solares, Banco de baterias, Conexion a la red electrica, Configuracion del inversor',
                    '  - inversor_se_apaga_con_carga_alta: El inversor se apaga al encender equipos de mucho consumo',
                    '  - equipos_se_reinician_al_cambiar_de_fuente: Los equipos sensibles se reinician al cambiar entre la red y la bateria',
                    '  - inversor_muy_caliente: El inversor esta muy caliente o se apaga por temperatura',
                    '  - breaker_de_salida_se_dispara: El breaker de salida del inversor se dispara con frecuencia'
                  ]),
    once(sub_string(Salida, _, _, _, "Paneles solares (paneles)")),
    once(sub_string(Salida, _, _, _, "Configuracion del inversor (configuracion)")).

% Prueba: lista una linea por cada regla.
test(lista_una_linea_por_cada_regla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("4\n5\n", iniciar, Salida),
    cuenta(Salida, " <- ", Lineas),
    aggregate_all(count, regla(_, _, _), Reglas),
    Lineas == Reglas,
    Reglas == 53.

% Prueba: diagnostica con los sintomas indicados y explica la causa elegida.
test(diagnostica_con_los_sintomas_indicados_y_explica_la_causa_elegida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n1\n\n5\n", iniciar, Salida),
    contiene_lineas(Salida, [ 'Causas probables (1), de mayor a menor gravedad:',
                    '',
                    '1. riesgo_corte_por_bateria_baja [CRITICO]',
                    '   Componente: Banco de baterias',
                    '   Recomendacion: Desconectar las cargas no esenciales hasta recuperar la red o el sol',
                    '',
                    'Resumen por gravedad: critico 1, advertencia 0, informativo 0.',
                    'Componentes a revisar: Banco de baterias'
                  ]),
    contiene_lineas(Salida, [ 'Como se llego a riesgo_corte_por_bateria_baja:',
                    '  Regla bateria_01: riesgo_corte_por_bateria_baja se cumple porque:',
                    '    - El voltaje de la bateria esta por debajo del minimo recomendado: confirmado',
                    '    - No hay suministro de la red electrica: confirmado'
                  ]),
    once(sub_string(Salida, _, _, _, "Hasta luego.")).

% Prueba: si el numero no es valido vuelve al menu sin explicar.
test(si_el_numero_no_es_valido_vuelve_al_menu_sin_explicar,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, sin_red\n7\n5\n", iniciar, Salida),
    \+ sub_string(Salida, _, _, _, "Como se llego a"),
    cuenta(Salida, "Que desea hacer?", Menus),
    Menus == 2.

% Prueba: avisa de un sintoma desconocido y sigue.
test(avisa_de_un_sintoma_desconocido_y_sigue,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\nbateria_baja, no_existe\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "Sintoma desconocido: no_existe")),
    \+ sub_string(Salida, _, _, _, "Causas probables"),
    cuenta(Salida, "Que desea hacer?", Menus),
    Menus == 2.

% Prueba: avisa si no se indica ningun sintoma.
test(avisa_si_no_se_indica_ningun_sintoma,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("2\n\n5\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _, "No indico ningun sintoma.")).

% Prueba: diagnostica respondiendo preguntas.
test(diagnostica_respondiendo_preguntas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("1\nsi\nsi\n", iniciar, Salida),
    contiene_lineas(Salida, [ 'Causas probables (1), de mayor a menor gravedad:',
                    '',
                    '1. riesgo_corte_por_bateria_baja [CRITICO]',
                    '   Componente: Banco de baterias',
                    '   Recomendacion: Desconectar las cargas no esenciales hasta recuperar la red o el sol',
                    '',
                    'Resumen por gravedad: critico 1, advertencia 0, informativo 0.',
                    'Componentes a revisar: Banco de baterias'
                  ]),
    once(sub_string(Salida, _, _, _, "Escriba el numero de una causa (1-1)")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")).

% Prueba: sin respuestas el diagnostico no encuentra causas.
test(sin_respuestas_el_diagnostico_no_encuentra_causas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("1\n", iniciar, Salida),
    once(sub_string(Salida, _, _, _,
                    "No se encontro ninguna causa con los sintomas indicados.")),
    once(sub_string(Salida, _, _, _, "Hasta luego.")).

:- end_tests(menu).
