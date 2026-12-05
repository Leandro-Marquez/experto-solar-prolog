diagnostico(riesgo_corte_por_bateria_baja, critico, 'Desconectar las cargas no esenciales hasta recuperar la red o el sol').
diagnostico(bateria_no_carga, advertencia, 'Revisar conexiones de la bateria y del controlador solar').
diagnostico(revisar_paneles_o_fusible_pv, advertencia, 'Inspeccionar paneles, cableado y fusible del lado fotovoltaico').
diagnostico(sobrecarga, critico, 'Reducir la potencia conectada o repartir las cargas').
diagnostico(revisar_prioridad_de_salida, informativo, 'Revisar el modo de prioridad de salida y la corriente maxima de carga').
diagnostico(riesgo_sobrecalentamiento_bateria, critico, 'Suspender la carga, desconectar las cargas y revisar bornes, cables y ventilacion').
diagnostico(posible_degradacion_de_bateria, advertencia, 'Medir la capacidad real de la bateria y revisar el estado de las celdas').
diagnostico(sobrecarga_de_bateria, advertencia, 'Revisar los parametros de voltaje de carga del controlador o del inversor').
diagnostico(voltaje_de_corte_mal_configurado, advertencia, 'Ajustar el voltaje de corte por bateria baja y el voltaje de retorno a la bateria segun el tipo de bateria instalada').
diagnostico(corriente_de_carga_limitada, informativo, 'Aumentar la corriente maxima de carga sin superar el limite indicado por el fabricante de la bateria').
diagnostico(tipo_de_bateria_mal_configurado, advertencia, 'Configurar en el inversor el tipo de bateria instalada (plomo-acido, gel o litio) y revisar los voltajes de carga').
diagnostico(bateria_danada_fisicamente, critico, 'Dejar de usar la bateria, desconectarla con precaucion y sustituirla; no manipularla si hay calor o fuga').
diagnostico(posible_fuga_o_gasificacion_de_bateria, critico, 'Apagar el sistema, ventilar el area y evitar fuego o chispas; revisar la bateria y los voltajes de carga').
diagnostico(bornes_en_mal_estado, advertencia, 'Limpiar los bornes, apretar las conexiones y protegerlos contra la corrosion').
diagnostico(fin_de_vida_util_de_bateria, advertencia, 'Medir la capacidad real de la bateria y planificar su reemplazo').
diagnostico(banco_de_baterias_desbalanceado, advertencia, 'Igualar la carga de las baterias, revisar las conexiones y no mezclar baterias de distinta edad o marca').
diagnostico(capacidad_insuficiente_del_banco, informativo, 'Reducir el consumo nocturno o ampliar la capacidad del banco de baterias').

nivel_gravedad(critico, 1).
nivel_gravedad(advertencia, 2).
nivel_gravedad(informativo, 3).
