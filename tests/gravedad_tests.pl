:- use_module(library(plunit)).

:- begin_tests(gravedad).

sin_entrada(Objetivo) :-
    setup_call_cleanup(
        (   open_string("", Flujo),
            set_stream(Flujo, eof_action(eof_code)),
            current_input(Anterior),
            set_input(Flujo)
        ),
        with_output_to(string(_), Objetivo),
        (   set_input(Anterior),
            close(Flujo)
        )).

nombres(Resultados, Nombres) :-
    findall(Nombre,
            member(resultado(Nombre, _, _, _), Resultados),
            Nombres).

test(los_niveles_van_de_mayor_a_menor_gravedad) :-
    nivel_gravedad(critico, Critico),
    nivel_gravedad(advertencia, Advertencia),
    nivel_gravedad(informativo, Informativo),
    Critico < Advertencia,
    Advertencia < Informativo.

test(cada_gravedad_tiene_un_nivel_distinto) :-
    findall(Nivel, nivel_gravedad(_, Nivel), Niveles),
    is_set(Niveles).

test(ordenar_una_lista_vacia) :-
    ordenar_por_gravedad([], Ordenados),
    Ordenados == [].

test(ordena_de_critico_a_informativo) :-
    ordenar_por_gravedad([resultado(a, informativo, ra, pa),
                          resultado(b, critico, rb, pb),
                          resultado(c, advertencia, rc, pc)],
                         Ordenados),
    Ordenados == [resultado(b, critico, rb, pb),
                  resultado(c, advertencia, rc, pc),
                  resultado(a, informativo, ra, pa)].

test(a_igual_gravedad_conserva_el_orden_original) :-
    ordenar_por_gravedad([resultado(a, advertencia, ra, pa),
                          resultado(b, advertencia, rb, pb),
                          resultado(c, critico, rc, pc),
                          resultado(d, advertencia, rd, pd)],
                         Ordenados),
    nombres(Ordenados, Nombres),
    Nombres == [c, a, b, d].

test(una_gravedad_desconocida_va_al_final) :-
    ordenar_por_gravedad([resultado(x, rara, rx, px),
                          resultado(y, informativo, ry, py),
                          resultado(z, critico, rz, pz)],
                         Ordenados),
    nombres(Ordenados, Nombres),
    Nombres == [z, y, x].

test(ordenar_no_pierde_ni_altera_resultados) :-
    Entrada = [resultado(a, informativo, ra, pa),
               resultado(b, critico, rb, pb),
               resultado(c, advertencia, rc, pc)],
    ordenar_por_gravedad(Entrada, Ordenados),
    msort(Entrada, Esperados),
    msort(Ordenados, Obtenidos),
    Obtenidos == Esperados.

test(ordenar_dos_veces_da_lo_mismo) :-
    ordenar_por_gravedad([resultado(a, informativo, ra, pa),
                          resultado(b, critico, rb, pb),
                          resultado(c, advertencia, rc, pc)],
                         Una_vez),
    ordenar_por_gravedad(Una_vez, Dos_veces),
    Una_vez == Dos_veces.

test(diagnosticar_pone_lo_critico_primero,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, bateria_no_sube, bateria_caliente], Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria, bateria_no_carga].

test(diagnosticar_ordena_los_tres_niveles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_no_carga_desde_red, hay_sol,
                  bateria_no_sube, bateria_caliente],
                 Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria,
                     bateria_no_carga,
                     revisar_prioridad_de_salida].

test(los_resultados_con_pruebas_salen_por_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_no_carga_desde_red, hay_sol,
                              bateria_no_sube, bateria_caliente],
                             Resultados),
    findall(Gravedad,
            member(resultado(_, Gravedad, _, _), Resultados),
            Gravedades),
    Gravedades == [critico, advertencia, informativo].

test(el_orden_por_gravedad_no_cambia_las_pruebas,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([hay_sol, bateria_no_sube, bateria_caliente],
                             [resultado(riesgo_sobrecalentamiento_bateria,
                                        critico, _, Prueba_critica),
                              resultado(bateria_no_carga,
                                        advertencia, _, Prueba_advertencia)]),
    Prueba_critica == regla(bateria_03, riesgo_sobrecalentamiento_bateria,
                            [hecho(bateria_caliente)]),
    Prueba_advertencia == regla(bateria_02, bateria_no_carga,
                                [hecho(hay_sol), hecho(bateria_no_sube)]).

test(el_modo_interactivo_tambien_ordena,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    sin_entrada(diagnosticar_preguntando([hay_sol, bateria_no_sube, bateria_caliente],
                                         Resultados)),
    nombres(Resultados, Nombres),
    Nombres == [riesgo_sobrecalentamiento_bateria, bateria_no_carga].

:- end_tests(gravedad).
