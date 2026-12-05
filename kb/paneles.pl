:- multifile regla/3.

regla(paneles_01, revisar_paneles_o_fusible_pv, [hay_sol, sin_carga_solar]).
regla(paneles_02, perdidas_por_sombra, [hay_sol, produccion_baja_con_sol, sombra_sobre_paneles]).
regla(paneles_03, limpieza_de_paneles_necesaria, [hay_sol, produccion_baja_con_sol, paneles_sucios]).
regla(paneles_04, panel_danado, [panel_con_vidrio_roto]).
regla(paneles_05, cable_pv_en_mal_estado, [cable_pv_danado]).
regla(paneles_06, conector_pv_defectuoso, [conector_pv_danado]).
regla(paneles_07, string_de_paneles_incompleto, [hay_sol, voltaje_pv_bajo]).
regla(paneles_08, fuga_a_tierra_en_el_campo_pv, [error_aislamiento_pv]).
regla(paneles_09, revisar_paneles_o_fusible_pv, [fusible_pv_disparado]).
