% Reglas de bateria.
% regla(Id, Conclusion, Condiciones): la conclusion se cumple si se cumplen todas las
% condiciones. Cada condicion es un sintoma o la conclusion de otra regla. Varias reglas
% con la misma conclusion son causas alternativas.

% regla/3 esta repartida en varios archivos, uno por categoria.
:- multifile regla/3.

% bateria_01: riesgo_corte_por_bateria_baja se cumple si bateria_baja y sin_red.
regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red]).
% bateria_02: bateria_no_carga se cumple si hay_sol y bateria_no_sube.
regla(bateria_02, bateria_no_carga, [hay_sol, bateria_no_sube]).
% bateria_03: riesgo_sobrecalentamiento_bateria se cumple si bateria_caliente.
regla(bateria_03, riesgo_sobrecalentamiento_bateria, [bateria_caliente]).
% bateria_04: posible_degradacion_de_bateria se cumple si bateria_se_descarga_rapido.
regla(bateria_04, posible_degradacion_de_bateria, [bateria_se_descarga_rapido]).
% bateria_05: sobrecarga_de_bateria se cumple si voltaje_bateria_alto y hay_sol.
regla(bateria_05, sobrecarga_de_bateria, [voltaje_bateria_alto, hay_sol]).
% bateria_06: bateria_danada_fisicamente se cumple si bateria_hinchada.
regla(bateria_06, bateria_danada_fisicamente, [bateria_hinchada]).
% bateria_07: posible_fuga_o_gasificacion_de_bateria se cumple si olor_acido_bateria.
regla(bateria_07, posible_fuga_o_gasificacion_de_bateria, [olor_acido_bateria]).
% bateria_08: bornes_en_mal_estado se cumple si bornes_sulfatados.
regla(bateria_08, bornes_en_mal_estado, [bornes_sulfatados]).
% bateria_09: fin_de_vida_util_de_bateria se cumple si bateria_antigua y bateria_se_descarga_rapido.
regla(bateria_09, fin_de_vida_util_de_bateria, [bateria_antigua, bateria_se_descarga_rapido]).
% bateria_10: banco_de_baterias_desbalanceado se cumple si diferencia_voltaje_entre_baterias.
regla(bateria_10, banco_de_baterias_desbalanceado, [diferencia_voltaje_entre_baterias]).
% bateria_11: capacidad_insuficiente_del_banco se cumple si corte_nocturno_frecuente y consumo_nocturno_alto.
regla(bateria_11, capacidad_insuficiente_del_banco, [corte_nocturno_frecuente, consumo_nocturno_alto]).
