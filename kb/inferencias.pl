:- multifile regla/3.

regla(inferencia_01, sin_generacion_solar, [es_de_noche]).
regla(inferencia_02, sin_generacion_solar, [hay_sol, sin_carga_solar]).
regla(inferencia_03, sin_generacion_solar, [fusible_pv_disparado]).
regla(inferencia_04, sin_fuentes_de_energia, [sin_red, sin_generacion_solar]).
regla(inferencia_05, apagon_inminente, [bateria_baja, sin_fuentes_de_energia]).
regla(inferencia_06, inversor_sobrecargado, [carga_supera_capacidad]).
regla(inferencia_07, inversor_sobrecargado, [inversor_se_apaga_con_carga_alta, inversor_muy_caliente]).
regla(inferencia_08, riesgo_de_incendio_por_sobrecarga, [inversor_sobrecargado, cables_de_carga_calientes]).
regla(inferencia_09, red_no_confiable, [cortes_de_red_frecuentes]).
regla(inferencia_10, red_no_confiable, [voltaje_red_fuera_de_rango]).
regla(inferencia_11, red_no_confiable, [frecuencia_red_inestable]).
regla(inferencia_12, bateria_con_poca_autonomia, [bateria_antigua, bateria_se_descarga_rapido]).
regla(inferencia_13, bateria_con_poca_autonomia, [corte_nocturno_frecuente, consumo_nocturno_alto]).
regla(inferencia_14, autonomia_insuficiente_con_red_inestable, [red_no_confiable, bateria_con_poca_autonomia]).
