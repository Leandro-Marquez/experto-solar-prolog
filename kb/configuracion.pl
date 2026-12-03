:- multifile regla/3.

regla(configuracion_01, revisar_prioridad_de_salida, [hay_sol, consume_red_con_bateria_cargada]).
regla(configuracion_02, voltaje_de_corte_mal_configurado, [apaga_con_bateria_aun_cargada]).
regla(configuracion_03, corriente_de_carga_limitada, [bateria_carga_lenta]).
regla(configuracion_04, tipo_de_bateria_mal_configurado, [tipo_bateria_no_coincide, voltaje_bateria_alto]).
regla(configuracion_05, tipo_de_bateria_mal_configurado, [tipo_bateria_no_coincide, bateria_no_sube]).
