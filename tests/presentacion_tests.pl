
:- use_module(library(plunit)).

:- begin_tests(presentacion).

igual_a_lineas(Salida, Lineas) :-
    atomic_list_concat(Lineas, '\n', Texto),
    atom_concat(Texto, '\n', Esperado),
    atom_string(Esperado, Salida).

cuenta(Salida, Texto, Veces) :-
    aggregate_all(count, sub_string(Salida, _, _, _, Texto), Veces).

test(sin_resultados_avisa_de_que_no_hay_causas) :-
    with_output_to(string(Salida), mostrar_resultados([])),
    igual_a_lineas(Salida, [ 'No se encontro ninguna causa con los sintomas indicados.'
                  ]).

test(muestra_una_causa_con_gravedad_componente_y_recomendacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    igual_a_lineas(Salida, [ 'Causas probables (1), de mayor a menor gravedad:',
                    '',
                    '1. riesgo_corte_por_bateria_baja [CRITICO]',
                    '   Componente: Banco de baterias',
                    '   Recomendacion: Desconectar las cargas no esenciales hasta recuperar la red o el sol',
                    '',
                    'Resumen por gravedad: critico 1, advertencia 0, informativo 0.',
                    'Componentes a revisar: Banco de baterias'
                  ]).

test(muestra_varias_causas_numeradas_de_mayor_a_menor_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([cortes_de_red_frecuentes, voltaje_red_fuera_de_rango,
                              descargas_al_tocar_equipos],
                             Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    igual_a_lineas(Salida, [ 'Causas probables (3), de mayor a menor gravedad:',
                    '',
                    '1. falla_de_puesta_a_tierra [CRITICO]',
                    '   Componente: Conexion a la red electrica',
                    '   Recomendacion: Desconectar los equipos, no tocarlos y avisar a un tecnico para revisar la puesta a tierra y el neutro',
                    '',
                    '2. voltaje_de_red_fuera_de_rango [ADVERTENCIA]',
                    '   Componente: Conexion a la red electrica',
                    '   Recomendacion: Medir el voltaje de la red y, si es inestable, usar un estabilizador o ampliar el rango de entrada del inversor segun el fabricante',
                    '',
                    '3. red_electrica_inestable [INFORMATIVO]',
                    '   Componente: Conexion a la red electrica',
                    '   Recomendacion: Registrar los cortes de la red y valorar ampliar el banco de baterias o anadir un generador de respaldo',
                    '',
                    'Resumen por gravedad: critico 1, advertencia 1, informativo 1.',
                    'Componentes a revisar: Conexion a la red electrica'
                  ]).

test(las_gravedades_salen_en_orden_en_la_pantalla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([cortes_de_red_frecuentes, voltaje_red_fuera_de_rango,
                              descargas_al_tocar_equipos],
                             Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    sub_string(Salida, Critico, _, _, "[CRITICO]"),
    sub_string(Salida, Advertencia, _, _, "[ADVERTENCIA]"),
    sub_string(Salida, Informativo, _, _, "[INFORMATIVO]"),
    Critico < Advertencia,
    Advertencia < Informativo.

test(el_resumen_cuenta_cada_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, cable_pv_danado, bornes_sulfatados],
                             Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    once(sub_string(Salida, _, _, _,
                    "Resumen por gravedad: critico 2, advertencia 1, informativo 0.")).

test(los_componentes_a_revisar_no_se_repiten,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, cable_pv_danado, bornes_sulfatados],
                             Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    once(sub_string(Salida, _, _, _,
                    "Componentes a revisar: Banco de baterias, Paneles solares\n")),
    cuenta(Salida, "Componentes a revisar:", Veces),
    Veces == 1.

test(muestra_el_nombre_legible_del_componente_y_no_su_identificador,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    once(sub_string(Salida, _, _, _, "Componente: Banco de baterias")),
    \+ sub_string(Salida, _, _, _, "Componente: bateria").

test(la_numeracion_es_consecutiva,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_hinchada, cable_pv_danado, bornes_sulfatados],
                             Resultados),
    with_output_to(string(Salida), mostrar_resultados(Resultados)),
    once(sub_string(Salida, _, _, _, "\n1. ")),
    once(sub_string(Salida, _, _, _, "\n2. ")),
    once(sub_string(Salida, _, _, _, "\n3. ")),
    \+ sub_string(Salida, _, _, _, "\n4. ").

test(no_cambia_la_sesion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_baja, sin_red], Resultados),
    hechos_actuales(Antes),
    with_output_to(string(_), mostrar_resultados(Resultados)),
    hechos_actuales(Despues),
    Antes == Despues.

:- end_tests(presentacion).
