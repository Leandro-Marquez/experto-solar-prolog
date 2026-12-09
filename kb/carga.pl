% Reglas de carga.
% regla(Id, Conclusion, Condiciones): la conclusion se cumple si se cumplen todas las
% condiciones. Cada condicion es un sintoma o la conclusion de otra regla. Varias reglas
% con la misma conclusion son causas alternativas.

% regla/3 esta repartida en varios archivos, uno por categoria.
:- multifile regla/3.

% carga_01: sobrecarga se cumple si inversor_se_apaga_con_carga_alta y carga_supera_capacidad.
regla(carga_01, sobrecarga, [inversor_se_apaga_con_carga_alta, carga_supera_capacidad]).
% carga_02: picos_de_arranque_exceden_capacidad se cumple si arranque_de_motores_apaga_inversor.
regla(carga_02, picos_de_arranque_exceden_capacidad, [arranque_de_motores_apaga_inversor]).
% carga_03: picos_de_arranque_exceden_capacidad se cumple si hay_motores_conectados y inversor_se_apaga_con_carga_alta.
regla(carga_03, picos_de_arranque_exceden_capacidad, [hay_motores_conectados, inversor_se_apaga_con_carga_alta]).
% carga_04: consumo_en_espera_alto se cumple si bateria_se_descarga_sin_uso.
regla(carga_04, consumo_en_espera_alto, [bateria_se_descarga_sin_uso]).
% carga_05: sobrecalentamiento_del_inversor se cumple si inversor_muy_caliente.
regla(carga_05, sobrecalentamiento_del_inversor, [inversor_muy_caliente]).
% carga_06: riesgo_de_incendio_en_cableado_de_carga se cumple si cables_de_carga_calientes.
regla(carga_06, riesgo_de_incendio_en_cableado_de_carga, [cables_de_carga_calientes]).
% carga_07: proteccion_de_salida_disparada se cumple si breaker_de_salida_se_dispara.
regla(carga_07, proteccion_de_salida_disparada, [breaker_de_salida_se_dispara]).
