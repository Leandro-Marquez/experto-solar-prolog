% Reglas de paneles.
% regla(Id, Conclusion, Condiciones): la conclusion se cumple si se cumplen todas las
% condiciones. Cada condicion es un sintoma o la conclusion de otra regla. Varias reglas
% con la misma conclusion son causas alternativas.

% regla/3 esta repartida en varios archivos, uno por categoria.
:- multifile regla/3.

% paneles_01: revisar_paneles_o_fusible_pv se cumple si hay_sol y sin_carga_solar.
regla(paneles_01, revisar_paneles_o_fusible_pv, [hay_sol, sin_carga_solar]).
% paneles_02: perdidas_por_sombra se cumple si hay_sol y produccion_baja_con_sol y sombra_sobre_paneles.
regla(paneles_02, perdidas_por_sombra, [hay_sol, produccion_baja_con_sol, sombra_sobre_paneles]).
% paneles_03: limpieza_de_paneles_necesaria se cumple si hay_sol y produccion_baja_con_sol y paneles_sucios.
regla(paneles_03, limpieza_de_paneles_necesaria, [hay_sol, produccion_baja_con_sol, paneles_sucios]).
% paneles_04: panel_danado se cumple si panel_con_vidrio_roto.
regla(paneles_04, panel_danado, [panel_con_vidrio_roto]).
% paneles_05: cable_pv_en_mal_estado se cumple si cable_pv_danado.
regla(paneles_05, cable_pv_en_mal_estado, [cable_pv_danado]).
% paneles_06: conector_pv_defectuoso se cumple si conector_pv_danado.
regla(paneles_06, conector_pv_defectuoso, [conector_pv_danado]).
% paneles_07: string_de_paneles_incompleto se cumple si hay_sol y voltaje_pv_bajo.
regla(paneles_07, string_de_paneles_incompleto, [hay_sol, voltaje_pv_bajo]).
% paneles_08: fuga_a_tierra_en_el_campo_pv se cumple si error_aislamiento_pv.
regla(paneles_08, fuga_a_tierra_en_el_campo_pv, [error_aislamiento_pv]).
% paneles_09: revisar_paneles_o_fusible_pv se cumple si fusible_pv_disparado.
regla(paneles_09, revisar_paneles_o_fusible_pv, [fusible_pv_disparado]).
