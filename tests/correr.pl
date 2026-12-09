% Ejecutor de las pruebas.  Uso, desde la raiz del repositorio:  swipl tests/correr.pl

:- use_module(library(plunit)).

:- initialization(ejecutar, main).

% Carga el sistema y las utilidades, carga todos los tests/*_tests.pl y los ejecuta. Si
% alguna prueba falla el programa termina con codigo 1.
ejecutar :-
    consult('main.pl'),
    consult('tests/ayudas.pl'),
    expand_file_name('tests/*_tests.pl', Archivos),
    forall(member(Archivo, Archivos), load_files(Archivo, [silent(true)])),
    (   run_tests
    ->  true
    ;   halt(1)
    ).
