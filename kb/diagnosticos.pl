% Causas posibles de una falla.
% diagnostico(Id, Gravedad, Recomendacion): la gravedad es critico (riesgo para las
% personas o la instalacion), advertencia (puede empeorar) o informativo (a revisar con
% calma). La recomendacion es la accion que se propone.

% Diagnosticos iniciales de bateria, paneles, red y carga.
diagnostico(riesgo_corte_por_bateria_baja, critico, 'Desconectar las cargas no esenciales hasta recuperar la red o el sol').
diagnostico(bateria_no_carga, advertencia, 'Revisar conexiones de la bateria y del controlador solar').
diagnostico(revisar_paneles_o_fusible_pv, advertencia, 'Inspeccionar paneles, cableado y fusible del lado fotovoltaico').
diagnostico(sobrecarga, critico, 'Reducir la potencia conectada o repartir las cargas').
diagnostico(revisar_prioridad_de_salida, informativo, 'Revisar el modo de prioridad de salida y la corriente maxima de carga').
diagnostico(riesgo_sobrecalentamiento_bateria, critico, 'Suspender la carga, desconectar las cargas y revisar bornes, cables y ventilacion').
diagnostico(posible_degradacion_de_bateria, advertencia, 'Medir la capacidad real de la bateria y revisar el estado de las celdas').
diagnostico(sobrecarga_de_bateria, advertencia, 'Revisar los parametros de voltaje de carga del controlador o del inversor').
% Diagnosticos de configuracion del inversor.
diagnostico(voltaje_de_corte_mal_configurado, advertencia, 'Ajustar el voltaje de corte por bateria baja y el voltaje de retorno a la bateria segun el tipo de bateria instalada').
diagnostico(corriente_de_carga_limitada, informativo, 'Aumentar la corriente maxima de carga sin superar el limite indicado por el fabricante de la bateria').
diagnostico(tipo_de_bateria_mal_configurado, advertencia, 'Configurar en el inversor el tipo de bateria instalada (plomo-acido, gel o litio) y revisar los voltajes de carga').
% Diagnosticos de bateria.
diagnostico(bateria_danada_fisicamente, critico, 'Dejar de usar la bateria, desconectarla con precaucion y sustituirla; no manipularla si hay calor o fuga').
diagnostico(posible_fuga_o_gasificacion_de_bateria, critico, 'Apagar el sistema, ventilar el area y evitar fuego o chispas; revisar la bateria y los voltajes de carga').
diagnostico(bornes_en_mal_estado, advertencia, 'Limpiar los bornes, apretar las conexiones y protegerlos contra la corrosion').
diagnostico(fin_de_vida_util_de_bateria, advertencia, 'Medir la capacidad real de la bateria y planificar su reemplazo').
diagnostico(banco_de_baterias_desbalanceado, advertencia, 'Igualar la carga de las baterias, revisar las conexiones y no mezclar baterias de distinta edad o marca').
diagnostico(capacidad_insuficiente_del_banco, informativo, 'Reducir el consumo nocturno o ampliar la capacidad del banco de baterias').
% Diagnosticos de paneles.
diagnostico(perdidas_por_sombra, informativo, 'Retirar o podar lo que da sombra o reubicar los paneles; revisar si estan conectados en serie').
diagnostico(limpieza_de_paneles_necesaria, informativo, 'Limpiar los paneles con agua y un pano suave, sin productos abrasivos y fuera de las horas de mas sol').
diagnostico(panel_danado, advertencia, 'Inspeccionar el panel afectado y sustituirlo si el vidrio o las celdas estan danados').
diagnostico(cable_pv_en_mal_estado, critico, 'Desconectar el campo fotovoltaico, reparar o sustituir el cable y aislar la zona antes de reconectar').
diagnostico(conector_pv_defectuoso, critico, 'Desconectar el campo fotovoltaico y sustituir los conectores danados por riesgo de arco electrico').
diagnostico(string_de_paneles_incompleto, advertencia, 'Revisar la conexion de cada string y medir su voltaje para encontrar paneles desconectados').
diagnostico(fuga_a_tierra_en_el_campo_pv, critico, 'Apagar el inversor, desconectar los paneles y revisar el aislamiento de cables y paneles antes de reconectar').
% Diagnosticos de red e inversor.
diagnostico(revisar_conexion_a_la_red, advertencia, 'Revisar el breaker de entrada de la red, el cableado y el voltaje de la acometida').
diagnostico(voltaje_de_red_fuera_de_rango, advertencia, 'Medir el voltaje de la red y, si es inestable, usar un estabilizador o ampliar el rango de entrada del inversor segun el fabricante').
diagnostico(frecuencia_de_red_fuera_de_rango, advertencia, 'Medir la frecuencia de la red y revisar el rango de frecuencia configurado en el inversor').
diagnostico(tiempo_de_transferencia_alto, informativo, 'Configurar el modo de salida para una transferencia mas rapida o proteger los equipos sensibles con un UPS').
diagnostico(falla_de_puesta_a_tierra, critico, 'Desconectar los equipos, no tocarlos y avisar a un tecnico para revisar la puesta a tierra y el neutro').
diagnostico(red_electrica_inestable, informativo, 'Registrar los cortes de la red y valorar ampliar el banco de baterias o anadir un generador de respaldo').
% Diagnosticos de carga.
diagnostico(picos_de_arranque_exceden_capacidad, advertencia, 'Usar arranque suave o un inversor con mayor capacidad de pico, y no arrancar varios motores a la vez').
diagnostico(consumo_en_espera_alto, informativo, 'Desconectar los equipos en espera y medir el consumo base de la instalacion').
diagnostico(sobrecalentamiento_del_inversor, advertencia, 'Mejorar la ventilacion, limpiar los filtros y reducir la carga conectada').
diagnostico(riesgo_de_incendio_en_cableado_de_carga, critico, 'Desconectar la carga afectada y revisar el calibre de los cables, las tomas y las protecciones antes de volver a usarla').
diagnostico(proteccion_de_salida_disparada, advertencia, 'Buscar cortocircuitos o sobrecarga en los circuitos y comprobar el calibre de la proteccion').
% Diagnosticos que se obtienen con conclusiones intermedias.
diagnostico(apagon_inminente, critico, 'Apagar todo lo que no sea esencial, conservar la bateria y conseguir una fuente alternativa antes de que el inversor se corte').
diagnostico(riesgo_de_incendio_por_sobrecarga, critico, 'Reducir la carga de inmediato, desconectar los circuitos con cables calientes y revisar calibres y protecciones').
diagnostico(autonomia_insuficiente_con_red_inestable, advertencia, 'Ampliar el banco de baterias o anadir un generador de respaldo, y registrar los cortes de la red').

% nivel_gravedad(Gravedad, Nivel): prioridad de cada gravedad; 1 es la mas grave. Los
% resultados se ordenan por este nivel.
nivel_gravedad(critico, 1).
nivel_gravedad(advertencia, 2).
nivel_gravedad(informativo, 3).
