% Componentes de la instalacion, como se conectan y a cual pertenece cada sintoma y
% cada diagnostico.

% componente(Id, Nombre): componentes de la instalacion. configuracion no es una pieza
% fisica, sino la configuracion del inversor.
componente(paneles, 'Paneles solares').
componente(bateria, 'Banco de baterias').
componente(inversor, 'Inversor').
componente(red, 'Conexion a la red electrica').
componente(carga, 'Cargas conectadas').
componente(configuracion, 'Configuracion del inversor').

% sintoma_en(Sintoma, Componente): componente al que pertenece cada sintoma.
sintoma_en(bateria_baja, bateria).
sintoma_en(bateria_no_sube, bateria).
sintoma_en(sin_red, red).
sintoma_en(hay_sol, paneles).
sintoma_en(sin_carga_solar, paneles).
sintoma_en(inversor_se_apaga_con_carga_alta, inversor).
sintoma_en(carga_supera_capacidad, carga).
sintoma_en(bateria_no_carga_desde_red, red).
sintoma_en(bateria_caliente, bateria).
sintoma_en(bateria_se_descarga_rapido, bateria).
sintoma_en(voltaje_bateria_alto, bateria).
sintoma_en(consume_red_con_bateria_cargada, configuracion).
sintoma_en(apaga_con_bateria_aun_cargada, configuracion).
sintoma_en(bateria_carga_lenta, configuracion).
sintoma_en(tipo_bateria_no_coincide, configuracion).
sintoma_en(bateria_hinchada, bateria).
sintoma_en(olor_acido_bateria, bateria).
sintoma_en(bornes_sulfatados, bateria).
sintoma_en(bateria_antigua, bateria).
sintoma_en(diferencia_voltaje_entre_baterias, bateria).
sintoma_en(corte_nocturno_frecuente, bateria).
sintoma_en(consumo_nocturno_alto, carga).
sintoma_en(sombra_sobre_paneles, paneles).
sintoma_en(paneles_sucios, paneles).
sintoma_en(produccion_baja_con_sol, paneles).
sintoma_en(panel_con_vidrio_roto, paneles).
sintoma_en(cable_pv_danado, paneles).
sintoma_en(conector_pv_danado, paneles).
sintoma_en(voltaje_pv_bajo, paneles).
sintoma_en(error_aislamiento_pv, paneles).
sintoma_en(fusible_pv_disparado, paneles).
sintoma_en(red_presente_inversor_no_conecta, red).
sintoma_en(voltaje_red_fuera_de_rango, red).
sintoma_en(frecuencia_red_inestable, red).
sintoma_en(equipos_se_reinician_al_cambiar_de_fuente, inversor).
sintoma_en(descargas_al_tocar_equipos, red).
sintoma_en(cortes_de_red_frecuentes, red).
sintoma_en(arranque_de_motores_apaga_inversor, carga).
sintoma_en(hay_motores_conectados, carga).
sintoma_en(bateria_se_descarga_sin_uso, carga).
sintoma_en(inversor_muy_caliente, inversor).
sintoma_en(cables_de_carga_calientes, carga).
sintoma_en(breaker_de_salida_se_dispara, inversor).
sintoma_en(es_de_noche, paneles).

% diagnostico_en(Diagnostico, Componente): componente al que afecta cada diagnostico.
diagnostico_en(riesgo_corte_por_bateria_baja, bateria).
diagnostico_en(bateria_no_carga, bateria).
diagnostico_en(revisar_paneles_o_fusible_pv, paneles).
diagnostico_en(sobrecarga, carga).
diagnostico_en(revisar_prioridad_de_salida, configuracion).
diagnostico_en(riesgo_sobrecalentamiento_bateria, bateria).
diagnostico_en(posible_degradacion_de_bateria, bateria).
diagnostico_en(sobrecarga_de_bateria, bateria).
diagnostico_en(voltaje_de_corte_mal_configurado, configuracion).
diagnostico_en(corriente_de_carga_limitada, configuracion).
diagnostico_en(tipo_de_bateria_mal_configurado, configuracion).
diagnostico_en(bateria_danada_fisicamente, bateria).
diagnostico_en(posible_fuga_o_gasificacion_de_bateria, bateria).
diagnostico_en(bornes_en_mal_estado, bateria).
diagnostico_en(fin_de_vida_util_de_bateria, bateria).
diagnostico_en(banco_de_baterias_desbalanceado, bateria).
diagnostico_en(capacidad_insuficiente_del_banco, bateria).
diagnostico_en(perdidas_por_sombra, paneles).
diagnostico_en(limpieza_de_paneles_necesaria, paneles).
diagnostico_en(panel_danado, paneles).
diagnostico_en(cable_pv_en_mal_estado, paneles).
diagnostico_en(conector_pv_defectuoso, paneles).
diagnostico_en(string_de_paneles_incompleto, paneles).
diagnostico_en(fuga_a_tierra_en_el_campo_pv, paneles).
diagnostico_en(revisar_conexion_a_la_red, red).
diagnostico_en(voltaje_de_red_fuera_de_rango, red).
diagnostico_en(frecuencia_de_red_fuera_de_rango, red).
diagnostico_en(tiempo_de_transferencia_alto, inversor).
diagnostico_en(falla_de_puesta_a_tierra, red).
diagnostico_en(red_electrica_inestable, red).
diagnostico_en(picos_de_arranque_exceden_capacidad, carga).
diagnostico_en(consumo_en_espera_alto, carga).
diagnostico_en(sobrecalentamiento_del_inversor, inversor).
diagnostico_en(riesgo_de_incendio_en_cableado_de_carga, carga).
diagnostico_en(proteccion_de_salida_disparada, inversor).
diagnostico_en(apagon_inminente, bateria).
diagnostico_en(riesgo_de_incendio_por_sobrecarga, carga).
diagnostico_en(autonomia_insuficiente_con_red_inestable, red).

% conexion(A, B): A y B estan unidos. Los paneles, la bateria, la red y la configuracion
% llegan al inversor, y el inversor alimenta las cargas. componentes_conectados/2
% la usa sin importar el sentido.
conexion(paneles, inversor).
conexion(bateria, inversor).
conexion(red, inversor).
conexion(inversor, carga).
conexion(configuracion, inversor).
