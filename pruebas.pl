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

% Mazo con un conjuro en la mano y una carta con cero copias.
mazo_restricciones :-
    limpiar_mazo,
    assertz(mostro(a, 5, luz, 2100)),
    assertz(mostro(b, 7, luz, 2400)),
    assertz(conjuro(hechizo)),
    assertz(en_mazo(a, 1)),
    assertz(en_mazo(b, 0)),
    assertz(en_mazo(hechizo, 1)),
    assertz(en_mano(a)),
    assertz(en_mano(hechizo)).

% a está en la mano pero no en el mazo; b está en la mano y en el mazo.
mazo_mano_sin_copia :-
    limpiar_mazo,
    assertz(mostro(a, 5, luz, 2100)),
    assertz(mostro(b, 7, luz, 2400)),
    assertz(mostro(c, 6, luz, 2000)),
    assertz(en_mazo(b, 1)),
    assertz(en_mazo(c, 1)),
    assertz(en_mano(a)),
    assertz(en_mano(b)).

% Tres mostros compatibles entre sí: hay camino directo y camino de dos aristas.
mazo_triangulo :-
    limpiar_mazo,
    assertz(mostro(a, 1, luz, 100)),
    assertz(mostro(b, 2, luz, 150)),
    assertz(mostro(c, 3, luz, 200)).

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

test(mazo_propio_es_valido_y_tiene_al_menos_seis_ternas,
     [setup(cargar_mazo('mazos/centinelas.pl'))]) :-
    mazo_valido,
    findall(t(M, P, B), terna(M, P, B), Ternas0),
    sort(Ternas0, Ternas),
    length(Ternas, Cantidad),
    Cantidad >= 6.

test(terna_excluye_conjuros_y_copias_cero,
     [setup(mazo_restricciones)]) :-
    \+ terna(hechizo, _, _),
    \+ terna(_, hechizo, _),
    \+ terna(_, _, hechizo),
    \+ terna(_, b, _),
    \+ terna(_, _, b).

test(terna_permite_b_igual_a_m_solo_si_esta_en_el_mazo,
     [setup(mazo_mano_sin_copia)]) :-
    once(terna(b, c, b)),
    \+ terna(a, _, a).

test(mundo_chiquito_no_duplica_ternas_por_copias,
     [setup(mazo_minimo)]) :-
    forall(member(Nombre, [uno, dos, tres]),
           ( retractall(en_mazo(Nombre, _)),
             assertz(en_mazo(Nombre, 3)) )),
    with_output_to(string(Salida), mundo_chiquito),
    Salida == "dos tres dos\ndos uno dos\ntres dos tres\ntres dos uno\nuno dos tres\nuno dos uno\n".

test(cadena_minima_prefiere_el_camino_directo,
     [setup(mazo_triangulo)]) :-
    cadena_minima(a, c, Cadena),
    Cadena == [a, c].

test(cargar_mazo_carga_valores_invalidos, []) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    mostro(walpurgis, 13, oscuridad, 4000),
    en_mazo(kyubey, 4).

test(guardar_mazo_conserva_hechos_duplicados, []) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    findall(Hecho, (hecho_permitido(Hecho), call(Hecho)), Original0),
    msort(Original0, Original),
    tmp_file(mc_roundtrip_invalido, Archivo),
    setup_call_cleanup(
        true,
        ( guardar_mazo(Archivo),
          limpiar_mazo,
          cargar_mazo(Archivo),
          findall(Hecho2, (hecho_permitido(Hecho2), call(Hecho2)), Recargado0),
          msort(Recargado0, Recargado),
          Recargado == Original,
          memberchk(en_mazo(mami, 2), Recargado0),
          memberchk(en_mazo(mami, 1), Recargado0)
        ),
        catch(delete_file(Archivo), _, true)
    ).

test(cartas_rechaza_comparaciones_invalidas,
     [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    \+ cartas(atributo > luz, _),
    \+ cartas(nivel > foo, _),
    \+ cartas(nombre = madoka, _).

test(cartas_respeta_comparaciones_y_negacion,
     [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    cartas(poder >= 2500, Poder),
    Poder == [madoka, oktavia, walpurgis],
    cartas(nivel =< 3, Niveles),
    Niveles == [kyubey, nagisa],
    cartas(atributo \= luz, NoLuz),
    \+ memberchk(madoka, NoLuz),
    memberchk(homura, NoLuz).

test(leer_consulta_traduce_los_cinco_ejemplos, []) :-
    leer_consulta("ternas con kyubey", ternas(kyubey)),
    leer_consulta("puentes de madoka a homura", puentes(madoka, homura)),
    leer_consulta("cadena de kyubey a walpurgis", cadena(kyubey, walpurgis)),
    leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad",
                  cartas(nivel > 5 y no atributo = oscuridad)),
    leer_consulta("cuántas cartas con atributo luz o atributo agua",
                  cuantas(atributo = luz o atributo = agua)).

test(leer_consulta_ignora_mayusculas_tildes_y_espacios, []) :-
    leer_consulta("  TERNAS   CON   KYUBEY  ", ternas(kyubey)),
    leer_consulta("CUANTAS cartas con nivel menor que 4", cuantas(nivel < 4)),
    leer_consulta("cartas con no atributo oscuridad", cartas(no atributo = oscuridad)).

test(operadores_tienen_la_precedencia_exigida, []) :-
    current_op(900, fy, no),
    current_op(950, xfy, y),
    current_op(960, xfy, o).

:- end_tests(mundo_chiquito).
