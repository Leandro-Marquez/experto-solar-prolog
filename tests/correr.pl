:- use_module(library(plunit)).

:- initialization(ejecutar, main).

ejecutar :-
    consult('main.pl'),
    consult('tests/ayudas.pl'),
    expand_file_name('tests/*_tests.pl', Archivos),
    forall(member(Archivo, Archivos), load_files(Archivo, [silent(true)])),
    (   run_tests
    ->  true
    ;   halt(1)
    ).
