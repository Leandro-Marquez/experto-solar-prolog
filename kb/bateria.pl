:- multifile regla/3.

regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red]).
regla(bateria_02, bateria_no_carga, [hay_sol, bateria_no_sube]).
regla(bateria_03, riesgo_sobrecalentamiento_bateria, [bateria_caliente]).
regla(bateria_04, posible_degradacion_de_bateria, [bateria_se_descarga_rapido]).
regla(bateria_05, sobrecarga_de_bateria, [voltaje_bateria_alto, hay_sol]).
