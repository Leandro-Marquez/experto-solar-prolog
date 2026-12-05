:- multifile regla/3.

regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red]).
regla(bateria_02, bateria_no_carga, [hay_sol, bateria_no_sube]).
regla(bateria_03, riesgo_sobrecalentamiento_bateria, [bateria_caliente]).
regla(bateria_04, posible_degradacion_de_bateria, [bateria_se_descarga_rapido]).
regla(bateria_05, sobrecarga_de_bateria, [voltaje_bateria_alto, hay_sol]).
regla(bateria_06, bateria_danada_fisicamente, [bateria_hinchada]).
regla(bateria_07, posible_fuga_o_gasificacion_de_bateria, [olor_acido_bateria]).
regla(bateria_08, bornes_en_mal_estado, [bornes_sulfatados]).
regla(bateria_09, fin_de_vida_util_de_bateria, [bateria_antigua, bateria_se_descarga_rapido]).
regla(bateria_10, banco_de_baterias_desbalanceado, [diferencia_voltaje_entre_baterias]).
regla(bateria_11, capacidad_insuficiente_del_banco, [corte_nocturno_frecuente, consumo_nocturno_alto]).
