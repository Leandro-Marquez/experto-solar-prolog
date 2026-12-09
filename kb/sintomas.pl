% Sintomas observables de la instalacion.
% sintoma(Id, Descripcion): Id es el nombre que usan las reglas y Descripcion el texto que
% se muestra al usuario cuando se le pregunta.

% Sintomas iniciales de bateria, paneles, red y carga.
sintoma(bateria_baja, 'El voltaje de la bateria esta por debajo del minimo recomendado').
sintoma(bateria_no_sube, 'El voltaje de la bateria no sube durante el dia').
sintoma(sin_red, 'No hay suministro de la red electrica').
sintoma(hay_sol, 'Hay radiacion solar suficiente').
sintoma(sin_carga_solar, 'El inversor no muestra carga desde los paneles').
sintoma(inversor_se_apaga_con_carga_alta, 'El inversor se apaga al encender equipos de mucho consumo').
sintoma(carga_supera_capacidad, 'La potencia conectada supera la capacidad del inversor').
sintoma(bateria_no_carga_desde_red, 'Con red disponible la bateria no se carga').
sintoma(bateria_caliente, 'La bateria o sus cables estan anormalmente calientes').
sintoma(bateria_se_descarga_rapido, 'La bateria se descarga mucho mas rapido de lo normal').
sintoma(voltaje_bateria_alto, 'El voltaje de la bateria supera el maximo de carga recomendado').
% Sintomas de configuracion del inversor.
sintoma(consume_red_con_bateria_cargada, 'El inversor toma energia de la red aunque la bateria tiene carga suficiente').
sintoma(apaga_con_bateria_aun_cargada, 'El inversor se apaga o pasa a la red aunque la bateria todavia tiene carga').
sintoma(bateria_carga_lenta, 'La bateria tarda mucho mas de lo normal en cargarse').
sintoma(tipo_bateria_no_coincide, 'El tipo de bateria configurado en el inversor no coincide con la bateria instalada').
% Sintomas de bateria: danos fisicos, bornes, antiguedad, banco y consumo nocturno.
sintoma(bateria_hinchada, 'La bateria esta hinchada o deformada').
sintoma(olor_acido_bateria, 'Se percibe olor a acido o a huevo podrido cerca de la bateria').
sintoma(bornes_sulfatados, 'Los bornes de la bateria tienen sulfatacion o corrosion visible').
sintoma(bateria_antigua, 'La bateria ya supero su vida util estimada').
sintoma(diferencia_voltaje_entre_baterias, 'Hay mucha diferencia de voltaje entre las baterias del banco').
sintoma(corte_nocturno_frecuente, 'El inversor corta por bateria baja casi todas las noches').
sintoma(consumo_nocturno_alto, 'El consumo durante la noche es alto').
% Sintomas de paneles: sombras, suciedad, produccion, danos y riesgos electricos.
sintoma(sombra_sobre_paneles, 'Hay sombras sobre los paneles en las horas de mayor sol').
sintoma(paneles_sucios, 'Los paneles estan cubiertos de polvo, hojas o suciedad').
sintoma(produccion_baja_con_sol, 'La produccion solar es mucho menor de la esperada aunque hay sol').
sintoma(panel_con_vidrio_roto, 'Algun panel tiene el vidrio roto, grietas o quemaduras').
sintoma(cable_pv_danado, 'Hay cables de los paneles pelados, rotos o con marcas de quemadura').
sintoma(conector_pv_danado, 'Hay conectores de los paneles flojos, derretidos o con chispas').
sintoma(voltaje_pv_bajo, 'El voltaje que llega de los paneles es mucho menor del esperado').
sintoma(error_aislamiento_pv, 'El inversor muestra un error de aislamiento o fuga a tierra').
sintoma(fusible_pv_disparado, 'El fusible o el breaker del lado de los paneles esta disparado o quemado').
% Sintomas de la red y del inversor: conexion, rango, tierra y cortes.
sintoma(red_presente_inversor_no_conecta, 'Hay red electrica pero el inversor no pasa a trabajar con ella').
sintoma(voltaje_red_fuera_de_rango, 'El voltaje de la red esta fuera del rango admitido por el inversor').
sintoma(frecuencia_red_inestable, 'La frecuencia de la red varia o el inversor reporta falla de frecuencia').
sintoma(equipos_se_reinician_al_cambiar_de_fuente, 'Los equipos sensibles se reinician al cambiar entre la red y la bateria').
sintoma(descargas_al_tocar_equipos, 'Se siente corriente al tocar el chasis de equipos o del inversor').
sintoma(cortes_de_red_frecuentes, 'La red se corta o parpadea con frecuencia').
% Sintomas de las cargas: motores, calor, cableado y protecciones.
sintoma(arranque_de_motores_apaga_inversor, 'El inversor se apaga o da error al arrancar motores como bombas o refrigeradores').
sintoma(hay_motores_conectados, 'Entre las cargas hay motores como bomba, refrigerador o aire acondicionado').
sintoma(bateria_se_descarga_sin_uso, 'La bateria se descarga de noche aunque casi no se usan equipos').
sintoma(inversor_muy_caliente, 'El inversor esta muy caliente o se apaga por temperatura').
sintoma(cables_de_carga_calientes, 'Los cables o las tomas de las cargas estan calientes o huelen a quemado').
sintoma(breaker_de_salida_se_dispara, 'El breaker de salida del inversor se dispara con frecuencia').
% Sintoma que usan las conclusiones intermedias (kb/inferencias.pl).
sintoma(es_de_noche, 'Es de noche o el dia esta muy nublado').
