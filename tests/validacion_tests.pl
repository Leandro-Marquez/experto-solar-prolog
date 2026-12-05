:- use_module(library(plunit)).

:- begin_tests(validacion_de_sintomas).

test(diagnosticar_rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, no_existe))]) :-
    diagnosticar([no_existe], _).

test(diagnosticar_con_pruebas_rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, no_existe))]) :-
    diagnosticar_con_pruebas([no_existe], _).

test(diagnosticar_preguntando_rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, no_existe))]) :-
    diagnosticar_preguntando([no_existe], _).

test(el_error_nombra_el_primer_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, primero))]) :-
    diagnosticar([bateria_baja, primero, segundo], _).

test(un_sintoma_desconocido_no_toca_la_sesion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    catch(diagnosticar([bateria_baja, no_existe], _),
          error(existence_error(sintoma, no_existe), _),
          true),
    hechos_actuales(Hechos),
    Hechos == [sin_red].

test(rechaza_algo_que_no_es_una_lista,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(type_error(list, bateria_baja))]) :-
    diagnosticar(bateria_baja, _).

test(rechaza_una_lista_incompleta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(instantiation_error)]) :-
    diagnosticar([bateria_baja|_], _).

test(rechaza_una_variable_como_sintoma,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(instantiation_error)]) :-
    diagnosticar([_], _).

test(rechaza_un_elemento_que_no_es_atomo,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(type_error(atom, 123))]) :-
    diagnosticar([123], _).

test(la_lista_vacia_es_valida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([], Diagnosticos),
    Diagnosticos == [].

test(los_sintomas_conocidos_siguen_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

test(registrar_hecho_sigue_fallando_con_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_hecho(no_existe).

:- end_tests(validacion_de_sintomas).
