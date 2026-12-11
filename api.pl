% API HTTP del sistema. Convierte las solicitudes JSON en llamadas al motor Prolog y
% serializa sintomas, componentes, reglas, diagnosticos y pasos de la entrevista.
% La entrevista utiliza una unica sesion activa, por lo que la aplicacion esta pensada
% para un usuario a la vez.

:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(error)).

% Rutas publicas de consulta y diagnostico.
:- http_handler(root(api/health), api_health, [method(get)]).
:- http_handler(root(api/sintomas), api_sintomas, [method(get)]).
:- http_handler(root(api/componentes), api_componentes, [method(get)]).
:- http_handler(root(api/reglas), api_reglas, [method(get)]).
:- http_handler(root(api/diagnostico), api_diagnostico, [method(post)]).
:- http_handler(root(api/entrevista/iniciar), api_entrevista_iniciar, [method(post)]).
:- http_handler(root(api/entrevista/responder), api_entrevista_responder, [method(post)]).
:- http_handler(root(api/entrevista/por_que), api_entrevista_por_que, [method(get)]).

% GET /api/health: informa si el servidor y el motor estan disponibles.
api_health(_Request) :-
    reply_json_dict(_{
        estado: "conectado",
        sistema: "Experto Solar",
        motor: "SWI-Prolog"
    }).

% GET /api/sintomas: devuelve el catalogo de sintomas de la base de conocimientos.
api_sintomas(_Request) :-
    findall(_{
        id: IdTexto,
        descripcion: Descripcion
    },
    (
        sintoma(Id, Descripcion),
        atom_string(Id, IdTexto)
    ),
    Sintomas),
    reply_json_dict(_{sintomas: Sintomas}).

% GET /api/componentes: agrupa sintomas, diagnosticos y conexiones por componente.
api_componentes(_Request) :-
    findall(ComponenteJson,
            (   componente(Id, Nombre),
                componente_a_json(Id, Nombre, ComponenteJson)
            ),
            Componentes),
    reply_json_dict(_{componentes: Componentes}).

% GET /api/reglas: expone las reglas y clasifica sus conclusiones.
api_reglas(_Request) :-
    findall(ReglaJson,
            (   regla(Id, Conclusion, Condiciones),
                regla_a_json(Id, Conclusion, Condiciones, ReglaJson)
            ),
            Reglas),
    reply_json_dict(_{reglas: Reglas}).

% regla_a_json/4: convierte una regla Prolog al formato consumido por el explorador.
regla_a_json(Id, Conclusion, Condiciones, _{
    id: IdTexto,
    conclusion: ConclusionTexto,
    tipo_conclusion: TipoConclusion,
    condiciones: CondicionesJson
}) :-
    atom_string(Id, IdTexto),
    atom_string(Conclusion, ConclusionTexto),
    (   diagnostico(Conclusion, _, _)
    ->  TipoConclusion = "diagnostico"
    ;   TipoConclusion = "inferencia"
    ),
    maplist(condicion_a_json, Condiciones, CondicionesJson).

% condicion_a_json/2: describe una condicion y distingue sintomas e inferencias.
condicion_a_json(Condicion, _{
    id: CondicionTexto,
    descripcion: Descripcion,
    tipo: Tipo
}) :-
    atom_string(Condicion, CondicionTexto),
    (   sintoma(Condicion, Descripcion)
    ->  Tipo = "sintoma"
    ;   diagnostico(Condicion, _, _)
    ->  Tipo = "diagnostico"
    ;   humanizar_identificador(Condicion, Descripcion),
        Tipo = "inferencia"
    ).

% humanizar_identificador/2: convierte un identificador con guiones bajos en texto legible.
humanizar_identificador(Identificador, Descripcion) :-
    atomic_list_concat(Palabras, '_', Identificador),
    atomic_list_concat(Palabras, ' ', Texto),
    atom_string(Texto, Descripcion).

% componente_a_json/3: serializa un componente y sus relaciones con la base de conocimiento.
componente_a_json(Id, Nombre, _{
    id: IdTexto,
    nombre: Nombre,
    sintomas: SintomasJson,
    diagnosticos: DiagnosticosJson,
    conexiones: ConexionesJson
}) :-
    atom_string(Id, IdTexto),
    findall(_{
        id: SintomaTexto,
        descripcion: Descripcion
    },
    (   sintoma_en(Sintoma, Id),
        sintoma(Sintoma, Descripcion),
        atom_string(Sintoma, SintomaTexto)
    ), SintomasJson),
    findall(_{
        id: DiagnosticoTexto,
        gravedad: GravedadTexto,
        recomendacion: Recomendacion
    },
    (   diagnostico_en(Diagnostico, Id),
        diagnostico(Diagnostico, Gravedad, Recomendacion),
        atom_string(Diagnostico, DiagnosticoTexto),
        atom_string(Gravedad, GravedadTexto)
    ), DiagnosticosJson),
    componentes_conectados(Id, Conexiones),
    maplist(atom_string, Conexiones, ConexionesJson).

% POST /api/diagnostico: valida los sintomas recibidos y devuelve resultados detallados.
api_diagnostico(Request) :-
    catch(
        (
            http_read_json_dict(Request, Datos),
            (get_dict(sintomas, Datos, SintomasJson)
            -> true
            ; throw(error(existence_error(key, sintomas), _))),
            must_be(list, SintomasJson),
            maplist(json_a_atomo, SintomasJson, Sintomas),
            diagnosticar_con_pruebas(Sintomas, Resultados),
            maplist(resultado_a_json, Resultados, ResultadosJson),
            componentes_afectados(Resultados, Componentes),
            maplist(atom_string, Componentes, ComponentesJson),
            maplist(atom_string, Sintomas, SintomasJson),
            reply_json_dict(_{
                resultados: ResultadosJson,
                componentes_afectados: ComponentesJson,
                sintomas_confirmados: SintomasJson
            })
        ),
        Error,
        responder_error(Error)
    ).


% POST /api/entrevista/iniciar: reinicia la sesion y obtiene la primera pregunta necesaria.
api_entrevista_iniciar(_Request) :-
    catch(
        (   reiniciar_sesion,
            assertz(entrevista_api_activa),
            avanzar_entrevista(Respuesta),
            reply_json_dict(Respuesta)
        ),
        Error,
        responder_error(Error)
    ).

% POST /api/entrevista/responder: registra la respuesta y avanza hasta otra pregunta o resultados.
api_entrevista_responder(Request) :-
    catch(
        (
            http_read_json_dict(Request, Datos),
            (   pregunta_api_actual(Sintoma, _)
            ->  true
            ;   throw(error(existence_error(pregunta, actual), _))
            ),
            (   get_dict(respuesta, Datos, RespuestaJson)
            ->  true
            ;   throw(error(existence_error(key, respuesta), _))
            ),
            json_a_atomo(RespuestaJson, Respuesta),
            (   memberchk(Respuesta, [si, no, no_se])
            ->  true
            ;   throw(error(domain_error(respuesta, Respuesta), _))
            ),
            registrar_respuesta(Sintoma, Respuesta),
            retractall(pregunta_api_actual(_, _)),
            avanzar_entrevista(RespuestaSiguiente),
            reply_json_dict(RespuestaSiguiente)
        ),
        Error,
        responder_error(Error)
    ).

% GET /api/entrevista/por_que: explica la razon de la pregunta que esta pendiente.
api_entrevista_por_que(_Request) :-
    catch(
        (
            (   pregunta_api_actual(Sintoma, Contexto)
            ->  with_output_to(string(Explicacion),
                               explicar_por_que(Sintoma, Contexto)),
                reply_json_dict(_{explicacion: Explicacion})
            ;   throw(error(existence_error(pregunta, actual), _))
            )
        ),
        Error,
        responder_error(Error)
    ).

% avanzar_entrevista/1: continua la inferencia hasta completar el diagnostico o pedir un dato.
% Al completar, limpia el estado temporal de la entrevista y conserva sus hechos confirmados.
avanzar_entrevista(Respuesta) :-
    catch(
        (   findall(resultado(Diagnostico, Gravedad, Recomendacion, Prueba),
                    (   diagnostico(Diagnostico, Gravedad, Recomendacion),
                        once(demostrar_preguntando(Diagnostico, Prueba))
                    ),
                    Encontrados),
            ordenar_por_gravedad(Encontrados, Resultados),
            retractall(entrevista_api_activa),
            retractall(pregunta_api_actual(_, _)),
            maplist(resultado_a_json, Resultados, ResultadosJson),
            componentes_afectados(Resultados, Componentes),
            maplist(atom_string, Componentes, ComponentesJson),
            hechos_actuales(Hechos),
            maplist(atom_string, Hechos, HechosJson),
            Respuesta = _{
                estado: "completado",
                resultados: ResultadosJson,
                componentes_afectados: ComponentesJson,
                sintomas_confirmados: HechosJson
            }
        ),
        error(pregunta_pendiente(Sintoma, Contexto), _),
        (   assertz(pregunta_api_actual(Sintoma, Contexto)),
            sintoma(Sintoma, Descripcion),
            atom_string(Sintoma, SintomaTexto),
            Respuesta = _{
                estado: "pregunta",
                pregunta: _{id: SintomaTexto, descripcion: Descripcion}
            }
        )
    ).

% json_a_atomo/2: normaliza un identificador recibido como texto JSON.
json_a_atomo(Valor, Atomo) :-
    (   string(Valor)
    ->  atom_string(Atomo, Valor)
    ;   atom(Valor)
    ->  Atomo = Valor
    ;   throw(error(type_error(string, Valor), _))
    ).

% resultado_a_json/2: incluye gravedad, recomendacion, arbol de prueba y explicacion textual.
resultado_a_json(
    resultado(Id, Gravedad, Recomendacion, Prueba),
    _{
        id: IdTexto,
        gravedad: GravedadTexto,
        recomendacion: Recomendacion,
        prueba: PruebaJson,
        explicacion_como: ExplicacionComo
    }
) :-
    atom_string(Id, IdTexto),
    atom_string(Gravedad, GravedadTexto),
    prueba_a_json(Prueba, PruebaJson),
    with_output_to(string(ExplicacionComo),
                   explicar_como(resultado(Id, Gravedad, Recomendacion, Prueba))).

% prueba_a_json/2: serializa recursivamente los nodos del arbol de prueba.
prueba_a_json(hecho(Sintoma), _{
    tipo: "hecho",
    sintoma: SintomaTexto
}) :-
    atom_string(Sintoma, SintomaTexto).

prueba_a_json(regla(Id, Conclusion, Condiciones), _{
    tipo: "regla",
    id: IdTexto,
    conclusion: ConclusionTexto,
    condiciones: CondicionesJson
}) :-
    atom_string(Id, IdTexto),
    atom_string(Conclusion, ConclusionTexto),
    maplist(prueba_a_json, Condiciones, CondicionesJson).

% responder_error/1: transforma errores de validacion o del motor en respuestas HTTP 400.
responder_error(Error) :-
    message_to_string(Error, Mensaje),
    reply_json_dict(_{error: Mensaje}, [status(400)]).
