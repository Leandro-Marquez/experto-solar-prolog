:- multifile regla/3.

regla(carga_01, sobrecarga, [inversor_se_apaga_con_carga_alta, carga_supera_capacidad]).
regla(carga_02, picos_de_arranque_exceden_capacidad, [arranque_de_motores_apaga_inversor]).
regla(carga_03, picos_de_arranque_exceden_capacidad, [hay_motores_conectados, inversor_se_apaga_con_carga_alta]).
regla(carga_04, consumo_en_espera_alto, [bateria_se_descarga_sin_uso]).
regla(carga_05, sobrecalentamiento_del_inversor, [inversor_muy_caliente]).
regla(carga_06, riesgo_de_incendio_en_cableado_de_carga, [cables_de_carga_calientes]).
regla(carga_07, proteccion_de_salida_disparada, [breaker_de_salida_se_dispara]).
