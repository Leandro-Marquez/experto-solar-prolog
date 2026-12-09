% Pruebas de las reglas de red (kb/red.pl).

:- use_module(library(plunit)).

% Unidad de pruebas: reglas_de_red.
:- begin_tests(reglas_de_red).

% Prueba: red presente sin conexion indica revisar la conexion.
test(red_presente_sin_conexion_indica_revisar_la_conexion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([red_presente_inversor_no_conecta], Diagnosticos),
    Diagnosticos == [revisar_conexion_a_la_red].

% Prueba: voltaje fuera de rango indica red fuera de rango.
test(voltaje_fuera_de_rango_indica_red_fuera_de_rango,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([voltaje_red_fuera_de_rango], Diagnosticos),
    Diagnosticos == [voltaje_de_red_fuera_de_rango].

% Prueba: frecuencia inestable indica frecuencia fuera de rango.
test(frecuencia_inestable_indica_frecuencia_fuera_de_rango,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([frecuencia_red_inestable], Diagnosticos),
    Diagnosticos == [frecuencia_de_red_fuera_de_rango].

% Prueba: equipos que se reinician indican transferencia lenta.
test(equipos_que_se_reinician_indican_transferencia_lenta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([equipos_se_reinician_al_cambiar_de_fuente], Diagnosticos),
    Diagnosticos == [tiempo_de_transferencia_alto].

% Prueba: descargas al tocar equipos indican falla de tierra.
test(descargas_al_tocar_equipos_indican_falla_de_tierra,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([descargas_al_tocar_equipos], Diagnosticos),
    Diagnosticos == [falla_de_puesta_a_tierra].

% Prueba: cortes frecuentes indican red inestable.
test(cortes_frecuentes_indican_red_inestable,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([cortes_de_red_frecuentes], Diagnosticos),
    Diagnosticos == [red_electrica_inestable].

% Prueba: voltaje y frecuencia dan dos diagnosticos.
test(voltaje_y_frecuencia_dan_dos_diagnosticos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([voltaje_red_fuera_de_rango, frecuencia_red_inestable], Diagnosticos),
    Diagnosticos == [voltaje_de_red_fuera_de_rango, frecuencia_de_red_fuera_de_rango].

% Prueba: ordena los tres niveles de gravedad.
test(ordena_los_tres_niveles_de_gravedad,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([cortes_de_red_frecuentes, voltaje_red_fuera_de_rango,
                  descargas_al_tocar_equipos],
                 Diagnosticos),
    Diagnosticos == [falla_de_puesta_a_tierra,
                     voltaje_de_red_fuera_de_rango,
                     red_electrica_inestable].

% Prueba: se combina con la regla anterior de red.
test(se_combina_con_la_regla_anterior_de_red,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_no_carga_desde_red, red_presente_inversor_no_conecta],
                 Diagnosticos),
    Diagnosticos == [revisar_conexion_a_la_red, revisar_prioridad_de_salida].

% Prueba: se combina con las reglas de bateria.
test(se_combina_con_las_reglas_de_bateria,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([descargas_al_tocar_equipos, bateria_hinchada], Diagnosticos),
    Diagnosticos == [bateria_danada_fisicamente, falla_de_puesta_a_tierra].

% Prueba: la prueba de la falla de tierra usa su regla.
test(la_prueba_de_la_falla_de_tierra_usa_su_regla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([descargas_al_tocar_equipos],
                             [resultado(falla_de_puesta_a_tierra,
                                        critico, _, Prueba)]),
    Prueba == regla(red_06, falla_de_puesta_a_tierra,
                    [hecho(descargas_al_tocar_equipos)]).

% Prueba: la falla de tierra trae su recomendacion.
test(la_falla_de_tierra_trae_su_recomendacion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar_con_pruebas([descargas_al_tocar_equipos],
                             [resultado(falla_de_puesta_a_tierra,
                                        Gravedad, Recomendacion, _)]),
    Gravedad == critico,
    diagnostico(falla_de_puesta_a_tierra, Gravedad, Recomendacion).

% Prueba: las reglas anteriores siguen funcionando.
test(las_reglas_anteriores_siguen_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

:- end_tests(reglas_de_red).
