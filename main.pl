% Experto Solar: sistema experto para diagnosticar fallas en instalaciones solares
% con inversor, baterias, paneles y conexion a la red.
%
% Punto de entrada: carga la base de conocimientos y los modulos del sistema.
% No ejecuta nada al cargarse, para poder usarlo tambien desde las pruebas.
%
% Menu interactivo:   swipl -s main.pl -g iniciar -t halt
% Pruebas:            swipl tests/correr.pl

% Base de conocimientos: sintomas, diagnosticos, reglas por categoria,
% conclusiones intermedias y componentes.
:- ensure_loaded('kb/sintomas').
:- ensure_loaded('kb/diagnosticos').
:- ensure_loaded('kb/bateria').
:- ensure_loaded('kb/paneles').
:- ensure_loaded('kb/red').
:- ensure_loaded('kb/carga').
:- ensure_loaded('kb/configuracion').
:- ensure_loaded('kb/inferencias').
:- ensure_loaded('kb/componentes').
% Motor de inferencia, sesion con las respuestas, explicaciones,
% presentacion de resultados y menu.
:- ensure_loaded('motor').
:- ensure_loaded('sesion').
:- ensure_loaded('explicaciones').
:- ensure_loaded('presentacion').
:- ensure_loaded('menu').

% listar_reglas: imprime todas las reglas, una por linea, con el formato
% Id: Conclusion <- [Condiciones]. Lo usa la opcion 4 del menu.
listar_reglas :-
    forall(regla(Id, Conclusion, Condiciones),
           format("~w: ~w <- ~w~n", [Id, Conclusion, Condiciones])).
