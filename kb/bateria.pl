:- multifile regla/3.

regla(bateria_01, riesgo_corte_por_bateria_baja, [bateria_baja, sin_red]).
regla(bateria_02, bateria_no_carga, [hay_sol, bateria_no_sube]).
