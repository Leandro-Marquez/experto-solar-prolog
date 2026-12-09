% Reglas de conclusiones intermedias encadenadas.
% regla(Id, Conclusion, Condiciones): la conclusion se cumple si se cumplen todas las
% condiciones. Cada condicion es un sintoma o la conclusion de otra regla. Varias reglas
% con la misma conclusion son causas alternativas.

% regla/3 esta repartida en varios archivos, uno por categoria.
:- multifile regla/3.

% inferencia_01: sin_generacion_solar (conclusion intermedia) se cumple si es_de_noche.
regla(inferencia_01, sin_generacion_solar, [es_de_noche]).
% inferencia_02: sin_generacion_solar (conclusion intermedia) se cumple si hay_sol y sin_carga_solar.
regla(inferencia_02, sin_generacion_solar, [hay_sol, sin_carga_solar]).
% inferencia_03: sin_generacion_solar (conclusion intermedia) se cumple si fusible_pv_disparado.
regla(inferencia_03, sin_generacion_solar, [fusible_pv_disparado]).
% inferencia_04: sin_fuentes_de_energia (conclusion intermedia) se cumple si sin_red y sin_generacion_solar.
regla(inferencia_04, sin_fuentes_de_energia, [sin_red, sin_generacion_solar]).
% inferencia_05: apagon_inminente se cumple si bateria_baja y sin_fuentes_de_energia.
regla(inferencia_05, apagon_inminente, [bateria_baja, sin_fuentes_de_energia]).
% inferencia_06: inversor_sobrecargado (conclusion intermedia) se cumple si carga_supera_capacidad.
regla(inferencia_06, inversor_sobrecargado, [carga_supera_capacidad]).
% inferencia_07: inversor_sobrecargado (conclusion intermedia) se cumple si inversor_se_apaga_con_carga_alta y inversor_muy_caliente.
regla(inferencia_07, inversor_sobrecargado, [inversor_se_apaga_con_carga_alta, inversor_muy_caliente]).
% inferencia_08: riesgo_de_incendio_por_sobrecarga se cumple si inversor_sobrecargado y cables_de_carga_calientes.
regla(inferencia_08, riesgo_de_incendio_por_sobrecarga, [inversor_sobrecargado, cables_de_carga_calientes]).
% inferencia_09: red_no_confiable (conclusion intermedia) se cumple si cortes_de_red_frecuentes.
regla(inferencia_09, red_no_confiable, [cortes_de_red_frecuentes]).
% inferencia_10: red_no_confiable (conclusion intermedia) se cumple si voltaje_red_fuera_de_rango.
regla(inferencia_10, red_no_confiable, [voltaje_red_fuera_de_rango]).
% inferencia_11: red_no_confiable (conclusion intermedia) se cumple si frecuencia_red_inestable.
regla(inferencia_11, red_no_confiable, [frecuencia_red_inestable]).
% inferencia_12: bateria_con_poca_autonomia (conclusion intermedia) se cumple si bateria_antigua y bateria_se_descarga_rapido.
regla(inferencia_12, bateria_con_poca_autonomia, [bateria_antigua, bateria_se_descarga_rapido]).
% inferencia_13: bateria_con_poca_autonomia (conclusion intermedia) se cumple si corte_nocturno_frecuente y consumo_nocturno_alto.
regla(inferencia_13, bateria_con_poca_autonomia, [corte_nocturno_frecuente, consumo_nocturno_alto]).
% inferencia_14: autonomia_insuficiente_con_red_inestable se cumple si red_no_confiable y bateria_con_poca_autonomia.
regla(inferencia_14, autonomia_insuficiente_con_red_inestable, [red_no_confiable, bateria_con_poca_autonomia]).
