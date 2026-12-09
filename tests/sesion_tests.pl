% Pruebas de los sintomas confirmados de la sesion.

:- use_module(library(plunit)).

% Unidad de pruebas: sesion.
:- begin_tests(sesion).

% Prueba: registra un sintoma conocido.
test(registra_un_sintoma_conocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    hecho(sin_red).

% Prueba: no duplica un sintoma ya registrado.
test(no_duplica_un_sintoma_ya_registrado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(sin_red),
    hechos_actuales(Hechos),
    Hechos == [sin_red].

% Prueba: rechaza un sintoma desconocido.
test(rechaza_un_sintoma_desconocido,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    \+ registrar_hecho(sintoma_que_no_existe),
    hechos_actuales(Hechos),
    Hechos == [].

% Prueba: conserva el orden de registro.
test(conserva_el_orden_de_registro,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(bateria_baja),
    hechos_actuales(Hechos),
    Hechos == [sin_red, bateria_baja].

% Prueba: retira solo el sintoma indicado.
test(retira_solo_el_sintoma_indicado,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(hay_sol),
    retirar_hecho(sin_red),
    hechos_actuales(Hechos),
    Hechos == [hay_sol].

% Prueba: retirar un sintoma ausente no falla.
test(retirar_un_sintoma_ausente_no_falla,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    retirar_hecho(sin_red),
    hechos_actuales(Hechos),
    Hechos == [].

% Prueba: reiniciar borra todos los hechos.
test(reiniciar_borra_todos_los_hechos,
     [setup(reiniciar_sesion), cleanup(reiniciar_sesion)]) :-
    registrar_hecho(sin_red),
    registrar_hecho(hay_sol),
    reiniciar_sesion,
    hechos_actuales(Hechos),
    Hechos == [].

:- end_tests(sesion).
