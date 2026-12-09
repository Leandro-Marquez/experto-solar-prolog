% Pruebas de la validacion de los sintomas recibidos.

:- use_module(library(plunit)).

% Unidad de pruebas: validacion_de_sintomas.
:- begin_tests(validacion_de_sintomas).

% Prueba: diagnosticar rechaza un sintoma desconocido.
test(diagnosticar_rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, no_existe))]) :-
    diagnosticar([no_existe], _).

% Prueba: diagnosticar con pruebas rechaza un sintoma desconocido.
test(diagnosticar_con_pruebas_rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, no_existe))]) :-
    diagnosticar_con_pruebas([no_existe], _).

% Prueba: diagnosticar preguntando rechaza un sintoma desconocido.
test(diagnosticar_preguntando_rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, no_existe))]) :-
    diagnosticar_preguntando([no_existe], _).

% Prueba: el error nombra el primer sintoma desconocido.
test(el_error_nombra_el_primer_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(existence_error(sintoma, primero))]) :-
    diagnosticar([bateria_baja, primero, segundo], _).

% Prueba: un sintoma desconocido no toca la sesion.
test(un_sintoma_desconocido_no_toca_la_sesion,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    catch(diagnosticar([bateria_baja, no_existe], _),
          error(existence_error(sintoma, no_existe), _),
          true),
    hechos_actuales(Hechos),
    Hechos == [sin_red].

% Prueba: rechaza algo que no es una lista.
test(rechaza_algo_que_no_es_una_lista,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(type_error(list, bateria_baja))]) :-
    diagnosticar(bateria_baja, _).

% Prueba: rechaza una lista incompleta.
test(rechaza_una_lista_incompleta,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(instantiation_error)]) :-
    diagnosticar([bateria_baja|_], _).

% Prueba: rechaza una variable como sintoma.
test(rechaza_una_variable_como_sintoma,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(instantiation_error)]) :-
    diagnosticar([_], _).

% Prueba: rechaza un elemento que no es atomo.
test(rechaza_un_elemento_que_no_es_atomo,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion),
      error(type_error(atom, 123))]) :-
    diagnosticar([123], _).

% Prueba: la lista vacia es valida.
test(la_lista_vacia_es_valida,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([], Diagnosticos),
    Diagnosticos == [].

% Prueba: los sintomas conocidos siguen funcionando.
test(los_sintomas_conocidos_siguen_funcionando,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    diagnosticar([bateria_baja, sin_red], Diagnosticos),
    Diagnosticos == [riesgo_corte_por_bateria_baja].

% Prueba: registrar hecho sigue fallando con un sintoma desconocido.
test(registrar_hecho_sigue_fallando_con_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_hecho(no_existe).

:- end_tests(validacion_de_sintomas).
