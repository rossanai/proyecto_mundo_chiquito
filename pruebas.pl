:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(filesex)).
:- ['mundo_chiquito.pl'].

% Mazo mínimo del ejemplo: tres mostros en la mano y en el mazo.
mazo_minimo :-
    limpiar_mazo,
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    assertz(mostro(tres, 7, viento, 2500)),
    assertz(en_mazo(uno, 1)),
    assertz(en_mazo(dos, 1)),
    assertz(en_mazo(tres, 1)),
    assertz(en_mano(uno)),
    assertz(en_mano(dos)),
    assertz(en_mano(tres)).

% Catálogo con pares que comparten una, dos y tres características.
catalogo_compatibles :-
    limpiar_mazo,
    assertz(mostro(a, 5, luz, 2100)),
    assertz(mostro(b, 7, luz, 2400)),
    assertz(mostro(c, 5, luz, 2100)),
    assertz(mostro(d, 5, fuego, 2100)).

:- begin_tests(mundo_chiquito).

test(compatibles_exige_exactamente_una_caracteristica,
     [setup(catalogo_compatibles)]) :-
    once(compatibles(a, b)),
    \+ compatibles(a, a),
    \+ compatibles(a, c),
    \+ compatibles(a, d).

test(terna_incluye_las_seis_jugadas_del_ejemplo,
     [setup(mazo_minimo)]) :-
    findall(t(M, P, B), terna(M, P, B), Ternas0),
    sort(Ternas0, Ternas),
    Ternas == [t(dos, tres, dos),
               t(dos, uno, dos),
               t(tres, dos, tres),
               t(tres, dos, uno),
               t(uno, dos, tres),
               t(uno, dos, uno)].

test(mundo_chiquito_imprime_las_ternas_ordenadas,
     [setup(mazo_minimo)]) :-
    with_output_to(string(Salida), mundo_chiquito),
    Salida == "dos tres dos\ndos uno dos\ntres dos tres\ntres dos uno\nuno dos tres\nuno dos uno\n".

test(errores_mazo_reporta_los_nueve_errores,
     [setup(cargar_mazo('mazos/invalido_validacion.pl'))]) :-
    sort([copias_invalidas(kyubey, 4),
          copias_invalidas(homura, 0),
          desconocida(sayaka),
          repetida_en_mazo(mami),
          duplicada(madoka),
          nivel_invalido(walpurgis, 13),
          poder_invalido(kyubey, 75),
          atributo_invalido(homura, tiempo),
          mano_no_mostro(contrato)],
         Esperados),
    errores_mazo(Errores),
    Errores == Esperados.

test(cartas_y_leer_consulta_coinciden,
     [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    cartas(nivel > 5 y no atributo = oscuridad, Cartas),
    Cartas == [kyoko, madoka, mami, oktavia, sayaka],
    leer_consulta("cartas con nivel 1 o nivel 2 y atributo luz", Consulta1),
    Consulta1 == cartas(nivel = 1 o (nivel = 2 y atributo = luz)),
    leer_consulta("CUÁNTAS cartas con atributo luz o atributo agua", Consulta2),
    Consulta2 == cuantas(atributo = luz o atributo = agua).

test(puentes_ordena_y_elimina_repetidos,
     [setup(mazo_minimo)]) :-
    puentes(dos, dos, Puentes),
    Puentes == [tres, uno],
    puentes(uno, dos, SinPuente),
    SinPuente == [].

test(cadena_minima_es_la_mas_corta_y_falla_sin_camino,
     [setup(catalogo_compatibles)]) :-
    cadena_minima(a, c, Cadena),
    Cadena == [a, b, c],
    cadena_minima(b, b, [b]),
    \+ cadena_minima(a, d, _).

test(cargar_mazo_borra_la_base_anterior, []) :-
    cargar_mazo('mazos/mitakihara.pl'),
    once(mostro(sayaka, _, _, _)),
    once(en_mazo(kyoko, 3)),
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mostro(sayaka, _, _, _),
    \+ en_mazo(kyoko, _),
    mostro(homura, 7, tiempo, 2400).

test(guardar_mazo_conserva_los_hechos, []) :-
    cargar_mazo('mazos/mitakihara.pl'),
    findall(Hecho, (hecho_permitido(Hecho), call(Hecho)), Original0),
    msort(Original0, Original),
    tmp_file(mc_roundtrip, Archivo),
    setup_call_cleanup(
        true,
        ( guardar_mazo(Archivo),
          limpiar_mazo,
          cargar_mazo(Archivo),
          findall(Hecho2, (hecho_permitido(Hecho2), call(Hecho2)), Recargado0),
          msort(Recargado0, Recargado),
          Recargado == Original,
          memberchk(en_mazo('semilla_de_aflicción', 2), Recargado0)
        ),
        catch(delete_file(Archivo), _, true)
    ).

test(mazo_valido_distingue_un_mazo_valido_de_uno_invalido, []) :-
    cargar_mazo('mazos/mitakihara.pl'),
    mazo_valido,
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mazo_valido.

:- end_tests(mundo_chiquito).
