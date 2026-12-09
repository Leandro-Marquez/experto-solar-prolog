% Motor de inferencia del sistema experto.
%
% Es un meta-interprete con encadenamiento hacia atras: para demostrar un objetivo busca
% un hecho que lo confirme o una regla regla(Id, Conclusion, Condiciones) que lo
% concluya, y demuestra sus condiciones. Cada demostracion construye un arbol de prueba
% con dos formas:
%
%   hecho(Sintoma)                         un sintoma confirmado por el usuario
%   regla(Id, Conclusion, [Pruebas...])    una regla cuyas condiciones se demostraron
%
% Ese arbol es lo que usan las explicaciones "como" y "por que".

% hecho(Sintoma): sintomas confirmados en la sesion actual.
% Los registra y los borra sesion.pl.
:- dynamic hecho/1.

% demostrar(+Objetivo): verdadero si el objetivo se puede demostrar.
% Es demostrar/2 sin conservar el arbol de prueba.
demostrar(Objetivo) :-
    demostrar(Objetivo, _).

% demostrar(+Objetivo, -Prueba): demuestra el objetivo y devuelve su arbol de prueba.
% Un objetivo se demuestra si es un hecho confirmado (caso 1) o si alguna regla lo
% concluye y se demuestran todas sus condiciones, en orden (caso 2). Si una regla
% falla, el retroceso (backtracking) prueba la siguiente regla del mismo objetivo.
%
% Caso 1: el sintoma esta confirmado. Prueba: hecho(Sintoma).
demostrar(Objetivo, hecho(Objetivo)) :-
    hecho(Objetivo).
% Caso 2: una regla concluye el objetivo. Prueba: regla(Id, Conclusion, Pruebas),
% con una prueba por cada condicion. Las condiciones pueden ser sintomas o
% conclusiones de otras reglas, asi que el arbol puede tener varios niveles.
demostrar(Objetivo, regla(Id, Objetivo, Pruebas)) :-
    regla(Id, Objetivo, Condiciones),
    demostrar_todas(Condiciones, Pruebas).

% demostrar_todas(+Condiciones): demuestra todas las condiciones de una lista.
demostrar_todas(Condiciones) :-
    demostrar_todas(Condiciones, _).

% demostrar_todas(+Condiciones, -Pruebas): demuestra las condiciones en orden y
% devuelve una prueba por cada una. La lista vacia se cumple siempre.
demostrar_todas([], []).
demostrar_todas([Condicion|Resto], [Prueba|Pruebas]) :-
    demostrar(Condicion, Prueba),
    demostrar_todas(Resto, Pruebas).

% demostrar_preguntando(+Objetivo, -Prueba): como demostrar/2, pero cuando llega a un
% sintoma que todavia no tiene respuesta se lo pregunta al usuario (ver sesion.pl).
% Solo se pregunta lo que hace falta: si una condicion de una regla falla, no se
% preguntan las que le siguen.
demostrar_preguntando(Objetivo, Prueba) :-
    demostrar_preguntando(Objetivo, Prueba, []).

% El tercer argumento es el contexto: la pila de reglas que se estan comprobando, la
% mas interna primero. Sirve para explicar al usuario por que se le hace una pregunta.
%
% Si el objetivo es un sintoma se confirma con la sesion o preguntando.
demostrar_preguntando(Objetivo, hecho(Objetivo), Contexto) :-
    sintoma(Objetivo, _),
    !,
    confirmar_sintoma(Objetivo, Contexto).
% Si no es un sintoma, se busca una regla y se demuestran sus condiciones con esa
% regla anadida al contexto.
demostrar_preguntando(Objetivo, regla(Id, Objetivo, Pruebas), Contexto) :-
    regla(Id, Objetivo, Condiciones),
    demostrar_todas_preguntando(Condiciones, Pruebas,
                                [regla(Id, Objetivo, Condiciones)|Contexto]).

% demostrar_todas_preguntando(+Condiciones, -Pruebas, +Contexto): igual que
% demostrar_todas/2, preguntando lo que falte.
demostrar_todas_preguntando([], [], _).
demostrar_todas_preguntando([Condicion|Resto], [Prueba|Pruebas], Contexto) :-
    demostrar_preguntando(Condicion, Prueba, Contexto),
    demostrar_todas_preguntando(Resto, Pruebas, Contexto).

% diagnosticar(+Sintomas, -Diagnosticos): nombres de las causas probables para esos
% sintomas, de mayor a menor gravedad. No pregunta nada: solo usa los sintomas dados.
% Lanza un error si algun sintoma no existe.
diagnosticar(Sintomas, Diagnosticos) :-
    diagnosticar_con_pruebas(Sintomas, Resultados),
    findall(Diagnostico,
            member(resultado(Diagnostico, _, _, _), Resultados),
            Diagnosticos).

% diagnosticar_con_pruebas(+Sintomas, -Resultados): como diagnosticar/2 pero devuelve
% resultado(Diagnostico, Gravedad, Recomendacion, Prueba) por cada causa, ordenados
% por gravedad. Para cada diagnostico se busca una sola prueba (once/1).
diagnosticar_con_pruebas(Sintomas, Resultados) :-
    iniciar_sesion_con(Sintomas),
    findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
            (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                once(demostrar(Diagnostico, Prueba))
            ),
            Encontrados),
    ordenar_por_gravedad(Encontrados, Resultados).

% diagnosticar_preguntando(+Sintomas, -Resultados): como el anterior, pero los sintomas
% dados se toman como confirmados y los demas se preguntan al usuario cuando hacen
% falta. Las preguntas siguen el orden de la base de conocimientos.
diagnosticar_preguntando(Sintomas, Resultados) :-
    iniciar_sesion_con(Sintomas),
    findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
            (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                once(demostrar_preguntando(Diagnostico, Prueba))
            ),
            Encontrados),
    ordenar_por_gravedad(Encontrados, Resultados).

% Prepara una consulta: valida los sintomas, reinicia la sesion y registra los dados
% como confirmados. Valida antes de reiniciar: si hay un error, la sesion anterior
% no se pierde.
iniciar_sesion_con(Sintomas) :-
    validar_sintomas(Sintomas),
    reiniciar_sesion,
    forall(member(Sintoma, Sintomas), registrar_hecho(Sintoma)).

% Exige una lista de sintomas existentes; si no, lanza el error correspondiente.
validar_sintomas(Sintomas) :-
    must_be(list, Sintomas),
    forall(member(Sintoma, Sintomas), validar_sintoma(Sintoma)).

% Un sintoma debe ser un atomo y existir en la base de conocimientos; si no existe se
% lanza error(existence_error(sintoma, Sintoma), _).
validar_sintoma(Sintoma) :-
    must_be(atom, Sintoma),
    (   sintoma(Sintoma, _)
    ->  true
    ;   throw(error(existence_error(sintoma, Sintoma), _))
    ).

% ordenar_por_gravedad(+Resultados, -Ordenados): de mayor a menor gravedad.
% keysort/2 es estable, asi que a igual gravedad se conserva el orden de la base de
% conocimientos.
ordenar_por_gravedad(Resultados, Ordenados) :-
    findall(Nivel-Resultado,
            (   member(Resultado, Resultados),
                arg(2, Resultado, Gravedad),
                nivel_de(Gravedad, Nivel)
            ),
            Pares),
    keysort(Pares, Pares_ordenados),
    pairs_values(Pares_ordenados, Ordenados).

% Nivel numerico de una gravedad (nivel_gravedad/2); una gravedad desconocida va al
% final con el nivel 99, para no perder el resultado.
nivel_de(Gravedad, Nivel) :-
    (   nivel_gravedad(Gravedad, Nivel)
    ->  true
    ;   Nivel = 99
    ).

% componentes_afectados(+Resultados, -Componentes): componentes de los diagnosticos
% obtenidos, sin repetir y en el orden en que aparecen.
componentes_afectados(Resultados, Componentes) :-
    findall(Componente,
            (   member(resultado(Diagnostico, _, _, _), Resultados),
                diagnostico_en(Diagnostico, Componente)
            ),
            Lista),
    list_to_set(Lista, Componentes).

% componentes_conectados(+Componente, -Conectados): componentes unidos al dado, sin
% importar el sentido de la conexion.
componentes_conectados(Componente, Conectados) :-
    findall(Otro,
            (   conexion(Componente, Otro)
            ;   conexion(Otro, Componente)
            ),
            Lista),
    list_to_set(Lista, Conectados).
