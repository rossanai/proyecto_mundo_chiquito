:- encoding(utf8).

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

cargar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, read, Entrada, [encoding(utf8)]),
        transaction((limpiar_mazo, leer_hechos(Entrada))),
        close(Entrada)
    ).

limpiar_mazo :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

leer_hechos(Entrada) :-
    read(Entrada, Termino),
    (   Termino == end_of_file
    ->  true
    ;   ground(Termino),
        hecho_permitido(Termino),
        assertz(Termino),
        leer_hechos(Entrada)
    ).

hecho_permitido(mostro(_, _, _, _)).
hecho_permitido(conjuro(_)).
hecho_permitido(en_mazo(_, _)).
hecho_permitido(en_mano(_)).

guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Salida, [encoding(utf8)]),
        forall(
            (hecho_permitido(Hecho), call(Hecho)),
            write_term(Salida, Hecho, [quoted(true), fullstop(true), nl(true)])
        ),
        close(Salida)
    ).

compatibles(A, B) :-
    mostro(A, NivelA, AtributoA, PoderA),
    mostro(B, NivelB, AtributoB, PoderB),
    A \== B,
    Rasgos = [NivelA-NivelB, AtributoA-AtributoB, PoderA-PoderB],
    findall(Valor, member(Valor-Valor, Rasgos), [_]).

% el mostro de la mano puede ser el buscado si hay una copia en el mazo
terna(Mano, Puente, Buscado) :-
    en_mano(Mano),
    disponible(Puente),
    compatibles(Mano, Puente),
    disponible(Buscado),
    compatibles(Puente, Buscado).

disponible(Nombre) :-
    en_mazo(Nombre, Copias),
    integer(Copias),
    Copias > 0.

mundo_chiquito :-
    findall(Linea,
            (terna(Mano, Puente, Buscado),
             format(string(Linea), '~a ~a ~a', [Mano, Puente, Buscado])),
            Lineas),
    sort(Lineas, Ordenadas),
    forall(member(Linea, Ordenadas), writeln(Linea)).

puentes(Mano, Buscado, Puentes) :-
    findall(Puente, terna(Mano, Puente, Buscado), Candidatos),
    sort(Candidatos, Puentes).

cadena_minima(Origen, Destino, Cadena) :-
    nombre_mostro(Origen),
    nombre_mostro(Destino),
    buscar_anchura([[Origen]], Destino, [Origen], Cadena).

nombre_mostro(Nombre) :-
    (   var(Nombre)
    ->  setof(N, Nivel^Atributo^Poder^mostro(N, Nivel, Atributo, Poder), Nombres),
        member(Nombre, Nombres)
    ;   once(mostro(Nombre, _, _, _))
    ).

% cada camino se guarda al revés, marcamos los vecinos al encolarlos
buscar_anchura([Camino | Pendientes], Destino, Visitados, Cadena) :-
    Camino = [Actual | _],
    (   Actual == Destino
    ->  reverse(Camino, Cadena)
    ;   findall(Vecino,
                (compatibles(Actual, Vecino), \+ memberchk(Vecino, Visitados)),
                Candidatos),
        sort(Candidatos, Vecinos),
        maplist(agregar_al_camino(Camino), Vecinos, NuevosCaminos),
        append(Pendientes, NuevosCaminos, Cola),
        append(Vecinos, Visitados, NuevosVisitados),
        buscar_anchura(Cola, Destino, NuevosVisitados, Cadena)
    ).

agregar_al_camino(Camino, Vecino, [Vecino | Camino]).

errores_mazo(Errores) :-
    findall(Error, error_mazo(Error), Detectados),
    sort(Detectados, Errores).

mazo_valido :-
    errores_mazo([]).

error_mazo(copias_invalidas(Nombre, Copias)) :-
    en_mazo(Nombre, Copias),
    \+ entero_en_rango(Copias, 1, 3).
error_mazo(repetida_en_mazo(Nombre)) :-
    en_mazo(Nombre, _),
    findall(Copias, en_mazo(Nombre, Copias), [_, _ | _]).
error_mazo(desconocida(Nombre)) :-
    (en_mazo(Nombre, _) ; en_mano(Nombre)),
    \+ carta_catalogo(Nombre).
error_mazo(mano_no_mostro(Nombre)) :-
    en_mano(Nombre),
    conjuro(Nombre).
error_mazo(duplicada(Nombre)) :-
    carta_catalogo(Nombre),
    findall(Nombre, carta_catalogo(Nombre), [_, _ | _]).
error_mazo(nivel_invalido(Nombre, Nivel)) :-
    mostro(Nombre, Nivel, _, _),
    \+ entero_en_rango(Nivel, 1, 12).
error_mazo(poder_invalido(Nombre, Poder)) :-
    mostro(Nombre, _, _, Poder),
    \+ poder_valido(Poder).
error_mazo(atributo_invalido(Nombre, Atributo)) :-
    mostro(Nombre, _, Atributo, _),
    \+ memberchk(Atributo, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

carta_catalogo(Nombre) :- mostro(Nombre, _, _, _).
carta_catalogo(Nombre) :- conjuro(Nombre).

entero_en_rango(Valor, Minimo, Maximo) :-
    integer(Valor),
    between(Minimo, Maximo, Valor).

poder_valido(Poder) :-
    integer(Poder),
    Poder >= 0,
    Poder mod 50 =:= 0.

cartas(Condicion, Lista) :-
    ground(Condicion),
    once(condicion_valida(Condicion)),
    findall(Nombre,
            (mostro(Nombre, Nivel, Atributo, Poder),
             Valores = [nivel-Nivel, atributo-Atributo, poder-Poder],
             once(cumple(Condicion, Valores))),
            Coincidencias),
    sort(Coincidencias, Lista).

% validamos antes de evaluar para que "no" tampoco acepte comparaciones inválidas
condicion_valida(no Condicion) :-
    condicion_valida(Condicion).
condicion_valida(Izquierda y Derecha) :-
    condicion_valida(Izquierda),
    condicion_valida(Derecha).
condicion_valida(Izquierda o Derecha) :-
    condicion_valida(Izquierda),
    condicion_valida(Derecha).
condicion_valida(Condicion) :-
    comparacion(Condicion, Operador, Campo, Valor),
    valor_del_campo(Campo, Valor),
    (   Campo == atributo
    ->  memberchk(Operador, [=, \=])
    ;   true
    ).

comparacion(Condicion, Operador, Campo, Valor) :-
    Condicion =.. [Operador, Campo, Valor],
    memberchk(Operador, [=, \=, <, >, =<, >=]).

valor_del_campo(nivel, Valor) :- number(Valor).
valor_del_campo(atributo, Valor) :- atom(Valor).
valor_del_campo(poder, Valor) :- number(Valor).

cumple(no Condicion, Valores) :-
    \+ cumple(Condicion, Valores).
cumple(Izquierda y Derecha, Valores) :-
    cumple(Izquierda, Valores),
    cumple(Derecha, Valores).
cumple(Izquierda o Derecha, Valores) :-
    (cumple(Izquierda, Valores) ; cumple(Derecha, Valores)).
cumple(Condicion, Valores) :-
    comparacion(Condicion, Operador, Campo, Valor),
    memberchk(Campo-Dato, Valores),
    valor_del_campo(Campo, Dato),
    call(Operador, Dato, Valor).

leer_consulta(Texto, Consulta) :-
    string(Texto),
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r", " \t\n\r", Palabras),
    maplist(atom_string, Tokens, Palabras),
    once(phrase(consulta(Consulta), Tokens)).

consulta(ternas(Nombre)) --> [ternas, con, Nombre].
consulta(puentes(Origen, Destino)) --> [puentes, de, Origen, a, Destino].
consulta(cadena(Origen, Destino)) --> [cadena, de, Origen, a, Destino].
consulta(cartas(Condicion)) --> [cartas, con], disyuncion(Condicion).
consulta(cuantas(Condicion)) --> palabra_cuantas, [cartas, con], disyuncion(Condicion).

palabra_cuantas --> [cuantas].
palabra_cuantas --> [cuántas].

% cada nivel de la gramática recoge un operador, de menor a mayor precedencia 
disyuncion(Condicion) --> conjuncion(Primera), resto_o(Primera, Condicion).
resto_o(Primera, Primera o Segunda) --> [o], disyuncion(Segunda).
resto_o(Condicion, Condicion) --> [].

conjuncion(Condicion) --> negacion(Primera), resto_y(Primera, Condicion).
resto_y(Primera, Primera y Segunda) --> [y], conjuncion(Segunda).
resto_y(Condicion, Condicion) --> [].

negacion(no Condicion) --> [no], negacion(Condicion).
negacion(Condicion) --> condicion_simple(Condicion).

condicion_simple(Condicion) -->
    [Campo], operador_texto(Operador), [Token],
    { valor_texto(Campo, Token, Valor),
      Condicion =.. [Operador, Campo, Valor]
    }.

operador_texto(>) --> [mayor, que].
operador_texto(<) --> [menor, que].
operador_texto(=) --> [].

valor_texto(atributo, Token, Token).
valor_texto(nivel, Token, Valor) :- atom_number(Token, Valor).
valor_texto(poder, Token, Valor) :- atom_number(Token, Valor).
