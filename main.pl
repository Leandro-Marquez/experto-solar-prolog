:- ensure_loaded('kb/sintomas').
:- ensure_loaded('kb/diagnosticos').
:- ensure_loaded('kb/bateria').
:- ensure_loaded('kb/paneles').
:- ensure_loaded('kb/red').
:- ensure_loaded('kb/carga').

listar_reglas :-
    forall(regla(Id, Conclusion, Condiciones),
           format("~w: ~w <- ~w~n", [Id, Conclusion, Condiciones])).
