% Reglas de configuracion del inversor.
% regla(Id, Conclusion, Condiciones): la conclusion se cumple si se cumplen todas las
% condiciones. Cada condicion es un sintoma o la conclusion de otra regla. Varias reglas
% con la misma conclusion son causas alternativas.

% regla/3 esta repartida en varios archivos, uno por categoria.
:- multifile regla/3.

% configuracion_01: revisar_prioridad_de_salida se cumple si hay_sol y consume_red_con_bateria_cargada.
regla(configuracion_01, revisar_prioridad_de_salida, [hay_sol, consume_red_con_bateria_cargada]).
% configuracion_02: voltaje_de_corte_mal_configurado se cumple si apaga_con_bateria_aun_cargada.
regla(configuracion_02, voltaje_de_corte_mal_configurado, [apaga_con_bateria_aun_cargada]).
% configuracion_03: corriente_de_carga_limitada se cumple si bateria_carga_lenta.
regla(configuracion_03, corriente_de_carga_limitada, [bateria_carga_lenta]).
% configuracion_04: tipo_de_bateria_mal_configurado se cumple si tipo_bateria_no_coincide y voltaje_bateria_alto.
regla(configuracion_04, tipo_de_bateria_mal_configurado, [tipo_bateria_no_coincide, voltaje_bateria_alto]).
% configuracion_05: tipo_de_bateria_mal_configurado se cumple si tipo_bateria_no_coincide y bateria_no_sube.
regla(configuracion_05, tipo_de_bateria_mal_configurado, [tipo_bateria_no_coincide, bateria_no_sube]).
