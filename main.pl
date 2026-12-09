:- ensure_loaded('kb/sintomas').
:- ensure_loaded('kb/diagnosticos').
:- ensure_loaded('kb/bateria').
:- ensure_loaded('kb/paneles').
:- ensure_loaded('kb/red').
:- ensure_loaded('kb/carga').
:- ensure_loaded('kb/configuracion').
:- ensure_loaded('kb/inferencias').
:- ensure_loaded('kb/componentes').
:- ensure_loaded('motor').
:- ensure_loaded('sesion').
:- ensure_loaded('explicaciones').
:- ensure_loaded('presentacion').
:- ensure_loaded('menu').

listar_reglas :-
    forall(regla(Id, Conclusion, Condiciones),
           format("~w: ~w <- ~w~n", [Id, Conclusion, Condiciones])).
