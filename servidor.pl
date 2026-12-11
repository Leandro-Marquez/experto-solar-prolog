% Servidor de produccion: carga el motor y la API, sirve frontend/dist y escucha
% las solicitudes HTTP en el puerto 8080. El frontend debe compilarse antes de iniciarlo.


:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(error)).
:- ensure_loaded('main').
:- ensure_loaded('api').

:- http_handler(root(.), http_reply_from_files('frontend/dist', [not_found(404)]), [prefix]).

:- initialization(main, main).

main :-
    http_server(http_dispatch, [port(8080)]),
    format('~n========================================~n'),
    format('       EXPERTO SOLAR PROLOG~n'),
    format('========================================~n'),
    format('Aplicacion disponible en http://localhost:8080~n'),
    format('Presiona Ctrl+C para detener el servidor.~n'),
    thread_get_message(_).
