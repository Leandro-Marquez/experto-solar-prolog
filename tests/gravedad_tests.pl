% Pruebas del orden de los resultados por gravedad.

:- use_module(library(plunit)).

% Unidad de pruebas: gravedad.
:- begin_tests(gravedad).

% nombres(+Resultados, -Nombres): nombres de los diagnosticos de una lista de resultados.
nombres(Resultados, Nombres) :-
    findall(Nombre,
            member(resultado(Nombre, _, _, _), Resultados),
            Nombres).

% Prueba: los niveles van de mayor a menor gravedad.
test(los_niveles_van_de_mayor_a_menor_gravedad) :-
    nivel_gravedad(critico, Critico),
    nivel_gravedad(advertencia, Advertencia),
    nivel_gravedad(informativo, Informativo),
    Critico < Advertencia,
    Advertencia < Informativo.

% Prueba: cada gravedad tiene un nivel distinto.
test(cada_gravedad_tiene_un_nivel_distinto) :-
    findall(Nivel, nivel_gravedad(_, Nivel), Niveles),
    is_set(Niveles).

% Prueba: ordenar una lista vacia.
test(ordenar_una_lista_vacia) :-
    ordenar_por_gravedad([], Ordenados),
    Ordenados == [].

% Prueba: ordena de critico a informativo.
test(ordena_de_critico_a_informativo) :-
    ordenar_por_gravedad([resultado(a, informativo, ra, pa),
                          resultado(b, critico, rb, pb),
                          resultado(c, advertencia, rc, pc)],
                         Ordenados),
    Ordenados == [resultado(b, critico, rb, pb),
                  resultado(c, advertencia, rc, pc),
                  resultado(a, informativo, ra, pa)].

% Prueba: a igual gravedad conserva el orden original.
test(a_igual_gravedad_conserva_el_orden_original) :-
    ordenar_por_gravedad([resultado(a, advertencia, ra, pa),
                          resultado(b, advertencia, rb, pb),
                          resultado(c, critico, rc, pc),
                          resultado(d, advertencia, rd, pd)],
                         Ordenados),
    nombres(Ordenados, Nombres),
    Nombres == [c, a, b, d].

% Prueba: una gravedad desconocida va al final.
test(una_gravedad_desconocida_va_al_final) :-
    ordenar_por_gravedad([resultado(x, rara, rx, px),
                          resultado(y, informativo, ry, py),
                          resultado(z, critico, rz, pz)],
                         Ordenados),
    nombres(Ordenados, Nombres),
    Nombres == [z, y, x].

% Prueba: ordenar no pierde ni altera resultados.
test(ordenar_no_pierde_ni_altera_resultados) :-
    Entrada = [resultado(a, informativo, ra, pa),
               resultado(b, critico, rb, pb),
               resultado(c, advertencia, rc, pc)],
    ordenar_por_gravedad(Entrada, Ordenados),
    msort(Entrada, Esperados),
    msort(Ordenados, Obtenidos),
    Obtenidos == Esperados.

% Prueba: ordenar dos veces da lo mismo.
test(ordenar_dos_veces_da_lo_mismo) :-
    ordenar_por_gravedad([resultado(a, informativo, ra, pa),
                          resultado(b, critico, rb, pb),
                          resultado(c, advertencia, rc, pc)],
                         Una_vez),
    ordenar_por_gravedad(Una_vez, Dos_veces),
    Una_vez == Dos_veces.

% Prueba: diagnosticar pone lo critico primero.
test(diagnosticar_pone_lo_critico_primero,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([hay_sol, bateria_no_sube, bateria_caliente], Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria, bateria_no_carga].

% Prueba: diagnosticar ordena los tres niveles.
test(diagnosticar_ordena_los_tres_niveles,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_no_carga_desde_red, hay_sol,
                  bateria_no_sube, bateria_caliente],
                 Diagnosticos),
    Diagnosticos == [riesgo_sobrecalentamiento_bateria,
                     bateria_no_carga,
                     revisar_prioridad_de_salida].

% Prueba: los resultados con pruebas salen por gravedad.
test(los_resultados_con_pruebas_salen_por_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([bateria_no_carga_desde_red, hay_sol,
                              bateria_no_sube, bateria_caliente],
                             Resultados),
    findall(Gravedad,
            member(resultado(_, Gravedad, _, _), Resultados),
            Gravedades),
    Gravedades == [critico, advertencia, informativo].

% Prueba: el orden por gravedad no cambia las pruebas.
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

% Prueba: el modo interactivo tambien ordena.
test(el_modo_interactivo_tambien_ordena,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    con_entrada("",
                diagnosticar_preguntando([hay_sol, bateria_no_sube, bateria_caliente],
                                         Resultados),
                _),
    nombres(Resultados, Nombres),
    Nombres == [riesgo_sobrecalentamiento_bateria, bateria_no_carga].

:- end_tests(gravedad).
