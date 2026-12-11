:- encoding(utf8).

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