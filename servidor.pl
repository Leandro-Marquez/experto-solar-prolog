:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(error)).
:- ensure_loaded('main').
:- ensure_loaded('api').

:- initialization(main, main).

main :-
    http_server(http_dispatch, [port(8080)]),
    format('~nExperto Solar API disponible en http://localhost:8080~n'),
    format('Presiona Ctrl+C para detener el servidor.~n'),
    thread_get_message(_).
