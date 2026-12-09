% Reglas de red.
% regla(Id, Conclusion, Condiciones): la conclusion se cumple si se cumplen todas las
% condiciones. Cada condicion es un sintoma o la conclusion de otra regla. Varias reglas
% con la misma conclusion son causas alternativas.

% regla/3 esta repartida en varios archivos, uno por categoria.
:- multifile regla/3.

% red_01: revisar_prioridad_de_salida se cumple si bateria_no_carga_desde_red.
regla(red_01, revisar_prioridad_de_salida, [bateria_no_carga_desde_red]).
% red_02: revisar_conexion_a_la_red se cumple si red_presente_inversor_no_conecta.
regla(red_02, revisar_conexion_a_la_red, [red_presente_inversor_no_conecta]).
% red_03: voltaje_de_red_fuera_de_rango se cumple si voltaje_red_fuera_de_rango.
regla(red_03, voltaje_de_red_fuera_de_rango, [voltaje_red_fuera_de_rango]).
% red_04: frecuencia_de_red_fuera_de_rango se cumple si frecuencia_red_inestable.
regla(red_04, frecuencia_de_red_fuera_de_rango, [frecuencia_red_inestable]).
% red_05: tiempo_de_transferencia_alto se cumple si equipos_se_reinician_al_cambiar_de_fuente.
regla(red_05, tiempo_de_transferencia_alto, [equipos_se_reinician_al_cambiar_de_fuente]).
% red_06: falla_de_puesta_a_tierra se cumple si descargas_al_tocar_equipos.
regla(red_06, falla_de_puesta_a_tierra, [descargas_al_tocar_equipos]).
% red_07: red_electrica_inestable se cumple si cortes_de_red_frecuentes.
regla(red_07, red_electrica_inestable, [cortes_de_red_frecuentes]).
