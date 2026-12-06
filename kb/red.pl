:- multifile regla/3.

regla(red_01, revisar_prioridad_de_salida, [bateria_no_carga_desde_red]).
regla(red_02, revisar_conexion_a_la_red, [red_presente_inversor_no_conecta]).
regla(red_03, voltaje_de_red_fuera_de_rango, [voltaje_red_fuera_de_rango]).
regla(red_04, frecuencia_de_red_fuera_de_rango, [frecuencia_red_inestable]).
regla(red_05, tiempo_de_transferencia_alto, [equipos_se_reinician_al_cambiar_de_fuente]).
regla(red_06, falla_de_puesta_a_tierra, [descargas_al_tocar_equipos]).
regla(red_07, red_electrica_inestable, [cortes_de_red_frecuentes]).
