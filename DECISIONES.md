# Decisiones de Arquitectura (ADR)

## D1. Copias y orden de las ternas

* **Redactó** Rossana Ilardo
* **Contexto** Una jugada puede buscar un mostro del mismo nombre que el de la mano si hay una copia en el mazo. Cada terna debe salir una sola vez y en orden 
* **Opciones**
  1. Expandir las cantidades de cartas en una lista con una entrada por copia.
  2. Consultar directamente `en_mazo/2` y reunir las jugadas por nombre.
* **Decisión** Se eligió la opción 2. `terna/3` comprueba que el puente y el buscado tienen copias disponibles. `mundo_chiquito/0` recoge las líneas con `findall/3` y las ordena con `sort/2`.
* **Consecuencias**
  * *Ganamos.* Varias copias permiten jugar con ese nombre sin multiplicar las ternas. Si hechos repetidos generan la misma jugada, `sort/2` deja una sola línea.
  * *Perdimos.* Hay que guardar todas las líneas en memoria antes de imprimirlas.

---

## D2. Búsqueda de la cadena mínima

* **Redactó** Rossana Ilardo
* **Contexto** Entre dos mostros puede haber varias rutas de distinta longitud. También puede haber ciclos.
* **Opciones**
  1. Buscar en profundidad y comparar la longitud de las rutas encontradas.
  2. Recorrer el catálogo en anchura con una cola de caminos y una lista de visitados.
* **Decisión** `cadena_minima/3` usa la opción 2. Los nuevos caminos se añaden al final de la cola y sus mostros se marcan como visitados en ese momento.
* **Consecuencias**
  * *Ganamos.* El primer camino que llega al destino es mínimo. Marcar los mostros al encolarlos evita repetirlos y hace que la búsqueda termine si no hay camino.
  * *Perdimos.* Se mantienen en memoria los caminos pendientes y la lista de visitados.

---

## D3. Recopilación de errores

* **Redactó** Rossana Ilardo
* **Contexto** El catálogo, el mazo y la mano pueden tener errores al mismo tiempo. Una carta desconocida puede aparecer en el mazo y en la mano.
* **Opciones**
  1. Detener la validación al encontrar el primer error.
  2. Definir una regla por tipo de error y reunir todos los resultados.
* **Decisión** Se eligió la opción 2. `errores_mazo/1` reúne con `findall/3` las soluciones de `error_mazo/1` y aplica `sort/2`. Para detectar una carta desconocida se obtiene primero su nombre y se comprueba `\+ carta_catalogo(Nombre)`.
* **Consecuencias**
  * *Ganamos.* Una consulta devuelve todos los errores en orden y sin duplicados. La negación comprueba un nombre concreto. Con la variable libre, fallaría con que hubiese cualquier carta en el catálogo.
  * *Perdimos.* La validación recorre todos los casos y reúne los errores antes de devolver la lista.

---

## D4. Precedencia de las consultas

* **Redactó** Rossana Ilardo
* **Contexto** La DCG tiene que producir el mismo término que recibe `cartas/2`. `no` liga más fuerte que `y`, y `y` más fuerte que `o`.
* **Opciones**
  1. Usar una regla para todas las expresiones y resolver la precedencia al construir el término.
  2. Separar la gramática en un nivel para cada operador.
* **Decisión** Se eligió la opción 2. Una disyunción reconoce conjunciones completas y una conjunción reconoce las negaciones. La recursión consume un operador antes de volver al mismo nivel.
* **Consecuencias**
  * *Ganamos.* «Nivel 1 o nivel 2 y atributo luz» se interpreta como `nivel = 1 o (nivel = 2 y atributo = luz)`. Se evita la recursión a la izquierda, que podría repetir una regla sin consumir ninguna palabra.
  * *Perdimos.* La gramática tiene más reglas y, si se añade otro conector, hay que ubicarlo en el nivel que le corresponda.

---

## D5. Guardado de mazos como hechos de Prolog

* **Redactó** Rossana Ilardo
* **Contexto** Al guardar y volver a cargar un mazo se deben recuperar sus hechos, incluidos los nombres que necesitan comillas.
* **Opciones**
  1. Construir la línea de salida de cada tipo de hecho con `format/3`.
  2. Recorrer los cuatro tipos de hechos y escribir cada término con `write_term/3`.
* **Decisión** `guardar_mazo/1` usa la opción 2 y reutiliza `hecho_permitido/1` para enumerar los hechos. `write_term/3` se encarga de las comillas, el punto y el salto de línea.
* **Consecuencias**
  * *Ganamos.* La misma rutina escribe el catálogo, el mazo y la mano. Los hechos se pueden cargar de nuevo con el mismo lector.
  * *Perdimos.* Se conserva el contenido del mazo. El archivo se genera de nuevo y se pierden los comentarios y el formato del original.
