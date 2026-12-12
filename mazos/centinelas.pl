% Mazo propio: Centinelas del Alba (CI-3661, Proyecto 2).

% Catálogo
mostro(alba,       4,  luz,       1500).
mostro(cenit,      6,  luz,       1900).
mostro(equinoccio, 6,  viento,    2000).
mostro(marea,      3,  agua,      1200).
mostro(brasa,      5,  fuego,     1700).
mostro(duna,       5,  tierra,    1800).
mostro(ocaso,      7,  oscuridad, 2100).
mostro(aurora,     9,  divino,    3000).
mostro(brisa,      2,  viento,    1000).
mostro(relampago,  8,  fuego,     2600).
mostro(niebla,     4,  agua,      1600).
mostro(sol,        10, luz,       3200).

conjuro(eclipse).
conjuro(marejada).
conjuro(solsticio).

% Mazo
en_mazo(alba,       3).
en_mazo(cenit,      3).
en_mazo(equinoccio, 3).
en_mazo(marea,      3).
en_mazo(brasa,      3).
en_mazo(duna,       3).
en_mazo(ocaso,      2).
en_mazo(aurora,     2).
en_mazo(brisa,      2).
en_mazo(relampago,  3).
en_mazo(niebla,     2).
en_mazo(sol,        3).
en_mazo(eclipse,    3).
en_mazo(marejada,   2).
en_mazo(solsticio,  3).

% Mano
en_mano(alba).
en_mano(cenit).
en_mano(equinoccio).
