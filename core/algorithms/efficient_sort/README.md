<!-- markdownlint-disable MD033 MD013 -->

# Efficient Sort (ordenamientos por comparación) — Lua

Implementación en **Lua** de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/), con código manual y minimalista y sin apoyo de `table.sort`.

**ES:** Cuatro ordenamientos por comparación sobre tablas de enteros 1-based: quick, merge, heap y árbol rojo-negro LLRB. Se ejecuta con Lua ≥ 5.3 y se prueba con Busted a través de `.busted`.

**EN:** Four comparison sorts over 1-based Lua tables of integers: quick, merge, heap, and a red-black LLRB tree. It runs on Lua ≥ 5.3 and is tested with Busted through `.busted`.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `src/efficient_sort.lua` | Código fuente principal / Main source code |
| `test/efficient_sort_tests.lua` | Pruebas unitarias / Unit tests |
| `.busted` | Configuración de Busted / Busted configuration |
| `efficient_sort-dev-1.rockspec` | Manifiesto LuaRocks / LuaRocks manifest |
| `.gitignore` | Artefactos locales excluidos (`lua_modules`, `.luarocks`…) / Ignored local artefacts |

**ES — Nota de desviación de ubicación:** la especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y un ejecutable `test/run_tests.ext`. Aquí el layout es `src/efficient_sort.lua`, `test/efficient_sort_tests.lua` (el patrón `_spec` de `.busted` no coincide con este nombre, así que lo descubre `_test`) y **no hay `run_tests`**: el runner es Busted, invocado con `busted` desde el directorio del módulo o con el script compartido `scripts/data/lua_test.sh`. El motivo es doble: el directorio de bases Lua del repositorio ya usa ese layout, y Busted descubre los grupos de `test/` y propaga el fallo al código de salida del proceso. Detalle en _Adaptaciones idiomáticas_.

**EN — Location deviation note:** the specification proposes `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, and a `test/run_tests.ext` executable. The actual layout is `src/efficient_sort.lua`, `test/efficient_sort_tests.lua` (`.busted`'s `_spec` pattern does not match this name, so `_test` discovers it), and there is **no `run_tests`**: the runner is Busted, invoked as `busted` from the module directory or through the shared script `scripts/data/lua_test.sh`. The reason is twofold: the repository's Lua reference bases already use this layout, and Busted discovers the groups under `test/` and propagates failures to the process exit code. Details under _Idiomatic adaptations_.

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El módulo se escribió a mano, sin andamiaje de `luarocks init`; el `.rockspec` solo declara el paquete y su dependencia de pruebas. Las pruebas cargan las fuentes con `package.path = "./src/?.lua;./src/?/init.lua;" .. package.path`, de modo que no hace falta instalar el módulo para ejecutar la suite. No se ejecutó ningún generador: `src/`, `test/`, `.busted` y el `.rockspec` se crearon directamente.

**EN:** The module was written by hand, without `luarocks init` scaffolding; the `.rockspec` only declares the package and its test dependency. Tests load the sources via `package.path = "./src/?.lua;./src/?/init.lua;" .. package.path`, so the module does not need to be installed to run the suite. No generator ran: `src/`, `test/`, `.busted`, and the `.rockspec` were created directly.

## 📄 Configuración clave / Key Configuration

**ES:**

- `efficient_sort-dev-1.rockspec` — `rockspec_format = "3.0"`, `package = "efficient_sort"`, `version = "dev-1"`, `dependencies = { "lua >= 5.3" }`, `test_dependencies = { "busted" }`. `build.type = "builtin"` con `build.modules = {}`: el manifiesto describe el paquete, y las pruebas acceden a `src/` por `package.path`, no por instalación. `homepage` y `license` siguen con los marcadores de plantilla del generador, sin rellenar.
- `.busted` — `ROOT = { "test" }` y `pattern = { "_test", "_spec" }`: el runner recorre `test/` y descubre `efficient_sort_tests.lua`.
- `.gitignore` — `/luarocks`, `/lua`, `/lua_modules`, `/.luarocks`: los envoltorios locales (`lua`, `luarocks`) y los árboles de LuaRocks no se versionan.
- Capacidades del lenguaje usadas de forma verificada: `//` (división entera, Lua ≥ 5.3), `#tabla`, tablas con metatabla y `setmetatable`. No hay dependencias en tiempo de ejecución.

**EN:**

- `efficient_sort-dev-1.rockspec` — `rockspec_format = "3.0"`, `package = "efficient_sort"`, `version = "dev-1"`, `dependencies = { "lua >= 5.3" }`, `test_dependencies = { "busted" }`. `build.type = "builtin"` with `build.modules = {}`: the manifest describes the package, and tests reach `src/` through `package.path`, not through installation. `homepage` and `license` keep the generator's template placeholders, unfilled.
- `.busted` — `ROOT = { "test" }` and `pattern = { "_test", "_spec" }`: the runner walks `test/` and discovers `efficient_sort_tests.lua`.
- `.gitignore` — `/luarocks`, `/lua`, `/lua_modules`, `/.luarocks`: local wrappers (`lua`, `luarocks`) and LuaRocks trees are not versioned.
- Verified language capabilities used: `//` (integer division, Lua ≥ 5.3), `#table`, metatable tables and `setmetatable`. No runtime dependencies.

## 🚀 Compilación y ejecución / Build & Run

```bash
luac -p src/efficient_sort.lua
luac -p test/efficient_sort_tests.lua
busted
bash ../../../../scripts/data/lua_test.sh
```

**Salida real / Actual output:**

```text
$ luac -p src/efficient_sort.lua
$ luac -p test/efficient_sort_tests.lua
$ busted
+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
71 successes / 0 failures / 0 errors / 0 pending : 0.016724 seconds

$ bash ../../../../scripts/data/lua_test.sh
+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
71 successes / 0 failures / 0 errors / 0 pending : 0.015929 seconds
Lua tests: 71 passed, 0 pending (71 total)
```

**ES:** `luac -p` solo analiza la sintaxis (no hay binario que producir ni paso de compilación aparte). La ejecución canónica del sprint es el script compartido; `busted` es el comando nativo equivalente. El acta de evidencia está en [`docs/evidence/algorithms/efficient_sort/lua.md`](../../../../docs/evidence/algorithms/efficient_sort/lua.md).

**EN:** `luac -p` only parses the syntax (there is no binary to produce and no separate build step). The sprint's canonical run is the shared script; `busted` is the equivalent native command. The evidence record is at [`docs/evidence/algorithms/efficient_sort/lua.md`](../../../../docs/evidence/algorithms/efficient_sort/lua.md).

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort(arr)` | `tabla \| nil → la misma tabla ordenada \| nil` | media $O(n\log n)$, peor $O(n^2)$; pila $O(\log n)$ | Hoare con pivote central; **in-place**, devuelve la identidad recibida, incluso vacío/singleton; inestable |
| `merge_sort(arr)` | `tabla \| nil → tabla nueva ordenada \| nil` | $O(n\log n)$ en todos los casos; buffer $O(n)$ | División por mitades y fusión estable (gana la izquierda); **no muta** la entrada y devuelve otro contenedor |
| `heap_sort(arr)` | `tabla \| nil → la misma tabla ordenada \| nil` | $O(n\log n)$ peor; $O(1)$ auxiliar | Max-heap plano construido bottom-up $O(n)$ con `sift_down` iterativo; **in-place**, devuelve la identidad; inestable |
| `red_black_tree_sort(arr)` | `tabla \| nil → tabla nueva ordenada \| nil` | construcción $O(n\log(d+1))$, emisión $\Theta(n)$; espacio $O(n)$ | LLRB 2-3 con contador por clave; **no muta** la entrada; devuelve otro contenedor |

**ES — Idea, invariante, terminación y coste.** Los cuatro algoritmos resuelven el mismo problema: ordenar una secuencia de enteros (negativos, cero y repetidos incluidos) conservando todas las repeticiones. La cota inferior $\Omega(n\log n)$ del modelo de comparaciones explica que ninguno baje de ahí en el caso medio; las diferencias están en el coste de almacenamiento y en la propiedad del contenedor.

- **Quick sort.** Idea: elegir un pivote y dejar a su izquierda valores menores o iguales y a su derecha mayores o iguales, para que ordenar cada lado por separado ordene el todo. Los pasos son de dos punteros que convergen (esquema de Hoare) y devuelven una frontera `j` con `low <= j < high`, **no** la posición definitiva del pivote; por eso la recursión es sobre `[low..j]` y `[j+1..high]`. Invariante: todo valor de `arr[low..i-1]` es `<= pivot` y todo valor de `arr[j+1..high]` es `>= pivot`; la frontera estrecha el rango en cada vuelta. Terminación: `i` crece y `j` decrece dentro de un rango finito, y la partición siempre deja ambos lados estrictamente menores que el rango original. Coste: cada nivel de partición recorre su rango, así que con pivote central el caso medio es $O(n\log n)$; una secuencia ya ordenada con pivote mal elegido degenera a $O(n^2)$. La pila es $O(\log n)$ porque `quick_sort_helper` **recurre solo la partición menor e itera la mayor**: la profundidad de recursión nunca supera $\log_2 n$ aun sin TCO garantizado en Lua.
- **Merge sort.** Idea: una secuencia de un elemento ya está ordenada; dividir a la mitad, ordenar cada mitad y fusionarlas produce la secuencia ordenada porque la fusión elige siempre el menor de los dos frentes. Pasos: `merge_sort_copy` copia las dos mitades y `merge` avanza dos índices escribiendo en una tabla nueva; `left[i] <= right[j]` hace la fusión **estable**. Invariante: en cada paso, `result[1..k-1]` ya contiene los `k-1` menores elementos de ambas entradas y `i`/`j` apuntan al siguiente candidato de cada lado. Terminación: cada llamada reduce la longitud a la mitad hasta 0 o 1, y en `merge` uno de los dos índices avanza en cada iteración. Coste: $\log n$ niveles que juntos recorren $n$ elementos, $O(n\log n)$ en el peor caso; el buffer de fusión es $O(n)$ y la entrada nunca se toca.
- **Heap sort.** Idea: un max-heap es una tabla donde cada padre es mayor o igual que sus hijos, de modo que la raíz es el máximo; extraerlo repetidamente produce la secuencia ordenada de mayor a menor y se escribe al final del arreglo para dejarla ascendente. Pasos: construcción bottom-up desde `n // 2` (las hojas ya son heaps), y luego `swap(arr[1], arr[last])` seguido de `sift_down_impl` sobre `arr[1..last-1]`. Invariante: `arr[1..n]` cumple padre ≥ hijos y `arr[n+1..#arr]` es el sufijo ya ordenado con todos sus valores ≥ los del prefijo. Terminación: `sift_down_impl` baja `root` a un hijo estrictamente mayor, así que el índice crece y está acotado por `n // 2`; el bucle externo decrementa `last` hasta 2. Coste: la construcción es $O(n)$ (no $O(n\log n)$) porque la mayoría de los nodos están cerca de las hojas; las $n-1$ extracciones con `sift_down` dan $O(n\log n)$, y todo ocurre sobre la misma tabla con $O(1)$ auxiliar.
- **Red-black tree sort.** Idea: un árbol LLRB 2-3 es un ABB con enlaces rojos que codifican los nodos 3 y 4; sus invariantes garantizan altura $O(\log n)$, así que insertar $n$ claves y recorrer in-order ordena en $O(n\log n)$. Pasos de reparación, en este orden: rotación izquierda si hay enlace rojo derecho sin hermano izquierdo rojo, rotación derecha ante dos rojos izquierdos encadenados, y cambio de color cuando ambos hijos son rojos; tras cada inserción se pinta la raíz de negro. `count` guarda la multiplicidad de la clave —**no** el tamaño del subárbol— y `append_in_order` emite `key` exactamente `count` veces: por eso la emisión es $\Theta(n)$ y no depende de `d`. Invariantes: raíz negra, sin enlace rojo-rojo, sin enlace rojo derecho (LLRB), igual altura negra en todos los caminos y suma de contadores igual al número de inserciones. Terminación: `insert_node` desciende por comparación hasta `nil`, y las tres reparaciones son reescrituras locales que no vuelven a descender. Coste: $O(\log d)$ por inserción con $d$ claves distintas, $O(n)$ de árbol y $O(n)$ de salida; la entrada permanece intacta.

**EN — Idea, invariant, termination, and cost.** All four algorithms solve the same problem: sorting an integer sequence (negatives, zero, and duplicates included) while preserving every repetition. The $\Omega(n\log n)$ lower bound of the comparison model explains why none goes below it on average; the differences lie in storage cost and container ownership.

- **Quick sort.** Idea: pick a pivot and put values less than or equal to it on its left and greater than or equal to it on its right, so sorting each side separately sorts the whole. The steps are two converging pointers (Hoare scheme) returning a boundary `j` with `low <= j < high`, **not** the pivot's final position; recursion therefore covers `[low..j]` and `[j+1..high]`. Invariant: every value in `arr[low..i-1]` is `<= pivot` and every value in `arr[j+1..high]` is `>= pivot`; the boundary shrinks the range each round. Termination: `i` grows and `j` shrinks inside a finite range, and the partition always leaves both sides strictly smaller than the original range. Cost: each partition level walks its range, so with a central pivot the average case is $O(n\log n)$; an already sorted sequence with a poorly chosen pivot degenerates to $O(n^2)$. Stack depth is $O(\log n)$ because `quick_sort_helper` **recurses only on the smaller partition and iterates the larger**: recursion depth never exceeds $\log_2 n$ even though Lua does not guarantee TCO.
- **Merge sort.** Idea: a one-element sequence is already sorted; halving, sorting each half, and merging yields the sorted sequence because the merge always takes the smaller of the two fronts. Steps: `merge_sort_copy` copies both halves and `merge` advances two indices writing into a new table; `left[i] <= right[j]` makes the merge **stable**. Invariant: at each step `result[1..k-1]` already holds the `k-1` smallest elements of both inputs and `i`/`j` point at each side's next candidate. Termination: every call halves the length down to 0 or 1, and inside `merge` one of the two indices advances per iteration. Cost: $\log n$ levels together walking $n$ elements, $O(n\log n)$ worst case; the merge buffer is $O(n)$ and the input is never touched.
- **Heap sort.** Idea: a max-heap is a table where every parent is greater than or equal to its children, so the root is the maximum; extracting it repeatedly yields descending order, written to the tail so the array ends up ascending. Steps: bottom-up build from `n // 2` (leaves are already heaps), then `swap(arr[1], arr[last])` followed by `sift_down_impl` over `arr[1..last-1]`. Invariant: `arr[1..n]` satisfies parent ≥ children and `arr[n+1..#arr]` is the sorted suffix whose values are all ≥ those of the prefix. Termination: `sift_down_impl` moves `root` to a strictly larger child, so the index grows and is bounded by `n // 2`; the outer loop decrements `last` down to 2. Cost: the build is $O(n)$ (not $O(n\log n)$) because most nodes sit near the leaves; the $n-1$ extractions with `sift_down` give $O(n\log n)$, all in place with $O(1)$ auxiliary space.
- **Red-black tree sort.** Idea: an LLRB 2-3 tree is a BST whose red links encode 3- and 4-nodes; its invariants guarantee $O(\log n)$ height, so inserting $n$ keys and traversing in-order sorts in $O(n\log n)$. Repair steps, in this order: left rotation for a red right link without a red left sibling, right rotation for two consecutive left reds, and color flip when both children are red; after each insertion the root is painted black. `count` stores the key's multiplicity —**not** the subtree size— and `append_in_order` emits `key` exactly `count` times, hence the $\Theta(n)$ emission independent of `d`. Invariants: black root, no red-red link, no right-leaning red link (LLRB), equal black height on every path, and counter sum equal to the number of insertions. Termination: `insert_node` descends by comparison until `nil`, and the three repairs are local rewrites that never descend again. Cost: $O(\log d)$ per insertion with $d$ distinct keys, $O(n)$ for the tree and $O(n)$ for the output; the input stays intact.

**Ejemplos razonados / Worked examples.**

**ES:**

- **Quick** con `[2, 3, 1]`: pivote `3`; `i` se detiene en `3` (`i < high` es falso en el último índice) y `j` baja hasta el `1` de la posición 2; como `i >= j`, la frontera es `j = 2` y la partición es `[2, 1 | 3]`. Se recurre el lado izquierdo `[2, 1]` (pivote `2`, frontera `1`, queda `[1 | 2]`) y el `3` ya está en su lugar; el resultado es `[1, 2, 3]`.
- **Merge** con `[4, 1, 3, 2]`: `mid = 2`, quedan `[4, 1]` y `[3, 2]`; cada mitad se ordena en `[1, 4]` y `[2, 3]`; la fusión compara `1 <= 2` (toma `1`), `4 <= 2` es falso (toma `2`), `4 <= 3` es falso (toma `3`) y agota la izquierda con `4`: `[1, 2, 3, 4]`. `merge_sort` devuelve una tabla nueva y `[4, 1, 3, 2]` sigue intacta.
- **Heap** con `[2, 1, 3]`: `n // 2 = 1`, un solo `sift_down` en la raíz elige el hijo mayor `3` y lo sube: heap `[3, 1, 2]`. Extracción: se intercambian raíz y último (`[2, 1, 3]` con sufijo `3`) y `sift_down` sobre `[2, 1]` deja `[2, 1 | 3]`; la siguiente extracción deja `[1 | 2, 3]` y la tabla final es `[1, 2, 3]`.
- **LLRB** con `1, 2`: al insertar `1` la raíz es negra `1`; al insertar `2` aparece un enlace rojo derecho, la rotación izquierda deja la raíz `2` con hijo izquierdo rojo `1` (aún permitido). Insertar `3` produce un enlace rojo derecho bajo `2`, se rota a la izquierda y luego, con dos hijos rojos, se cambia el color: raíz `2` negra con hijos `1` y `3` negros. Reinsertar `2` no crea nodo: incrementa `count`; el recorrido in-order emite `1, 2, 2, 3`.

**EN:**

- **Quick** with `[2, 3, 1]`: pivot `3`; `i` stops at `3` (`i < high` is false at the last index) and `j` descends to the `1` at position 2; since `i >= j`, the boundary is `j = 2` and the partition is `[2, 1 | 3]`. The left side `[2, 1]` is recursed (pivot `2`, boundary `1`, giving `[1 | 2]`) and `3` is already in place; the result is `[1, 2, 3]`.
- **Merge** with `[4, 1, 3, 2]`: `mid = 2` leaves `[4, 1]` and `[3, 2]`; each half sorts to `[1, 4]` and `[2, 3]`; the merge compares `1 <= 2` (takes `1`), `4 <= 2` is false (takes `2`), `4 <= 3` is false (takes `3`), then drains the left with `4`: `[1, 2, 3, 4]`. `merge_sort` returns a new table and `[4, 1, 3, 2]` stays intact.
- **Heap** with `[2, 1, 3]`: `n // 2 = 1`, a single `sift_down` at the root picks the larger child `3` and raises it: heap `[3, 1, 2]`. Extraction: root and last swap (`[2, 1, 3]` with suffix `3`) and `sift_down` over `[2, 1]` leaves `[2, 1 | 3]`; the next extraction leaves `[1 | 2, 3]` and the final table is `[1, 2, 3]`.
- **LLRB** with `1, 2`: inserting `1` makes it the black root; inserting `2` creates a red right link, the left rotation leaves root `2` with a red left child `1` (still allowed). Inserting `3` creates a red right link under `2`, which is left-rotated and then, with two red children, color-flipped: black root `2` with black children `1` and `3`. Re-inserting `2` creates no node: it increments `count`, and the in-order traversal emits `1, 2, 2, 3`.

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Tablas 1-based como secuencia | Arrays 0-based emulados con desplazamiento | Las tablas de Lua indexan desde 1; documentar el cambio evita offsets manuales y deja `#arr`, `ipairs` y el bucle de las pruebas alineados. El heap usa `2*root` y `2*root+1` sobre `arr[1..n]`, con el máximo en la raíz `1`. |
| Heap plano sobre la propia tabla | Árbol binario enlazado | El heap plano da $O(1)$ auxiliar y no asigna nodos: la construcción bottom-up y las extracciones se escriben sobre la entrada mutable, justo el coste que la especificación pide para heap sort. |
| `sift_down` iterativo | `sift_down` recursivo | Evita una llamada por nivel, de modo que la cota $O(1)$ auxiliar es real y no depende de que Lua optimice la recursión de cola. |
| Merge top-down con copia de mitades | Merge bottom-up o in-place | La copia de mitades deja `merge` con dos índices simples y una comparación `<=` que fija el orden estable; la entrada queda intacta y el buffer es exactamente $O(n)$. |
| LLRB mutable con `count` en el nodo | Árbol inmutable estilo Okasaki | Con `d` claves distintas, el nodo con `count` construye en $O(n\log(d+1))$ y emite en $\Theta(n)$ (recorre `d` nodos y escribe `n` valores) sin reconstruir caminos. |
| Superficie `efficient_sort._test` (`heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence`, `rb_snapshot`) | Solo la API de cuatro funciones | La especificación exige verificar invariantes internas del heap y del árbol desde `test/`; con encapsulación estricta (`Vía B`) declara helpers mínimos de paso y snapshots. `rb_snapshot` devuelve una copia desacoplada para que la suite no dependa de la estructura viva. No es API de dominio. |
| Una sola suite en `test/`, con un `describe` por tema | Suites separadas por algoritmo | Un archivo con grupos (`sorting and ownership`, `heap`, `red-black tree`) mantiene los casos de ordenamiento compartidos entre los cuatro contratos y deja las invariantes en sus propios grupos; el runner ejecuta todos y propaga fallos. |

**ES:** Solo se listan donde había más de un camino razonable. **EN:** Only decisions with more than one reasonable path are listed.

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| Secuencias 0-based, `slice(arr, begin, end)` con extremo exclusivo | Tablas 1-based; las mitades se copian a tablas nuevas con bucles `1..mid` y `mid+1..#arr` | Lua indexa desde 1; `slice` se sustituye por copias explícitas de coste $O(n)$, equivalente al `slice` de la especificación. |
| `div` sobre índices 0-based | `//` con índices 1-based: `n // 2`, `2*root`, `2*root+1`, `(high-low)//2` | `//` es la división entera de Lua ≥ 5.3; el pivote central queda en `low + ((high - low) // 2)` y el heap activo en `arr[1..n]` con la raíz `1` en lugar de la `0`. |
| `absent` como valor conceptual, distinto de `[]`, `[0]` y `[-1]` | `nil` | En Lua la ausencia de tabla es `nil` y no colisiona con ninguna secuencia válida, así que no hace falta `Option`/`Maybe` ni representación etiquetada. Las cuatro funciones devuelven `nil` solo para `nil`. |
| Nodo con `key`, `count`, `color`, `left`, `right`; `color` es `RED`/`BLACK` | Tabla con metatabla `RedBlackNode` y `color` como `"red"`/`"black"` (comparado por cadena) | Lua no tiene registros ni enumeraciones; la metatabla da un constructor (`RedBlackNode.new`) y `nil` hace de hoja negra conceptual (`is_red` lo trata como falso sin leer campos). |
| `NIL` explícito como hoja | `nil` en `left`/`right` y en la raíz de un árbol vacío | `nil` es el final de tabla de Lua; el árbol vacío es `{ root = nil }` y `rb_snapshot` devuelve `nil` para él. |
| `test/run_tests.ext` y `test/{modulo}_test.ext` | `busted` + `.busted` y `test/efficient_sort_tests.lua` | Busted descubre los grupos por patrón y devuelve código de salida distinto de 0 si algún caso falla; no se necesita ejecutable propio. |
| Entrada ausente como caso de prueba | Se prueba `nil` frente a `[]`, `[0]` y `[-1]` para cada algoritmo | `nil` sí es representable en Lua, así que el caso se cubre en lugar de omitirse. |

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort(arr)` | Entrada ausente | `nil` | `quick_sort(nil) == nil` |
| `quick_sort(arr)` | Secuencia vacía | Tabla vacía presente (no es fallo) | `quick_sort({})` → `{}` con identidad propia |
| `merge_sort(arr)` | Entrada ausente | `nil` | `merge_sort(nil) == nil` |
| `merge_sort(arr)` | Secuencia vacía | Tabla vacía nueva (no es fallo) | `merge_sort({})` → `{}`, otra tabla |
| `heap_sort(arr)` | Entrada ausente | `nil` | `heap_sort(nil) == nil` |
| `heap_sort(arr)` | Secuencia vacía | Tabla vacía presente (no es fallo) | `heap_sort({})` → `{}` con identidad propia |
| `red_black_tree_sort(arr)` | Entrada ausente | `nil` | `red_black_tree_sort(nil) == nil` |
| `red_black_tree_sort(arr)` | Secuencia vacía | Tabla vacía nueva (no es fallo) | `red_black_tree_sort({})` → `{}`, otra tabla |
| Caso ausente / `absent` | Comparación con valores válidos | `nil`, distinto de `{}`, `[0]` y `[-1]` | `{ 0 }` y `{ -1 }` se devuelven como secuencias, nunca como `nil` |
| `_test.sift_down(arr, n, root)` | `nil`, `n <= 0`, `n > #arr`, `root < 1` o `root > n` | `nil`, sin mutar la secuencia | `sift_down(nil, 0, 1) == nil` |
| `_test.heap_build(arr)` | Entrada ausente | `nil` | `heap_build(nil) == nil` |
| `_test.rb_insert(tree, value)` / `_test.rb_to_sequence(tree)` | Árbol ausente | `nil` | `rb_insert(nil, 1) == nil` |
| `_test.rb_snapshot(tree)` | Árbol ausente o vacío | `nil` | `rb_snapshot(rb_empty()) == nil` |

**ES:** No se usan excepciones para validar entradas ni códigos numéricos de éxito/fallo: el éxito devuelve siempre la secuencia. **EN:** No exceptions are used to validate inputs and no numeric success/failure codes: success always returns the sequence.

## ✅ Cobertura de pruebas / Test coverage

**ES:** Mapa `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`. Las 11 filas de casos de la especificación se aplican a las **cuatro** operaciones (mismo contrato de ordenamiento); cada caso genera un `it` por algoritmo más un `it` de ausencia por algoritmo. Las invariantes del heap y del árbol tienen grupos propios. Suite: `test/efficient_sort_tests.lua`; runner: `busted` / `scripts/data/lua_test.sh`. Total: 71 pruebas.

**EN:** Map `unit/variant → applicable cases → logical group → file/suite → runner`. The 11 specification case rows apply to **all four** operations (same sorting contract); each case yields one `it` per algorithm plus one absence `it` per algorithm. Heap and tree invariants have their own groups. Suite: `test/efficient_sort_tests.lua`; runner: `busted` / `scripts/data/lua_test.sh`. Total: 71 tests.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `test/efficient_sort_tests.lua:109` (`sortCases` → `unordered sequence`) | 4 algoritmos × 1 `it`: orden, longitud, frecuencias, identidad/propiedad |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `:109` (`sequence with duplicates`) | incluye repeticiones dentro de la misma entrada |
| Todos iguales / All equal | Sí / Yes | `:109` (`all equal`) | caso de pivote y de fusión con igualdad |
| Ascendente / Ascending | Sí / Yes | `:109` (`ascending`) | entrada ya ordenada |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | `:109` (`reverse-ordered sequence`) | entrada en orden descendente |
| Secuencia de tamaño impar y par / Odd and even sized sequences | Sí / Yes | `:109` (`odd size`, `even size`) | dos filas de `sortCases`, una prueba por cada una |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `:109` (`sequence with negatives`) | `[0, -5, 7, -2, 3]` |
| Dos elementos / Two elements | Sí / Yes | `:109` (`two elements swapped`, `two elements ordered`, `two equal elements`) | tres subcasos, una prueba por subcaso |
| Negativos repetidos / Repeated negatives | Sí / Yes | `:109` (`repeated negatives`) | `[-1, 0, -1]` |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `:109` (`single element`, `empty sequence`) | dos subcasos; vacía/ singleton verifican además identidad (in-place) o contenedor nuevo (copia) |
| Entrada ausente / Absent input | Sí / Yes | `:124` (`absent input should return absent, distinct from present sequences`) | `nil` distinto de `{}`, `[0]` y `[-1]`, para cada algoritmo |
| Heap: propiedad tras construir y tras cada extracción, sufijo ordenado, prefijo ≤ sufijo | Sí / Yes | `:143` (grupo `efficient_sort: heap`) | 4 tamaños: impar, par, nodo con solo hijo izquierdo, negativos y duplicados |
| Heap: ausencia en `heap_build`/`sift_down` | Sí / Yes | `:170` | `nil` para entrada ausente y para llamada inválida |
| Árbol: orden ABB con cotas de ancestros, raíz negra, sin rojo-rojo, igual altura negra, contadores, sin enlace rojo derecho | Sí / Yes | `:211` (grupo `efficient_sort: red-black tree`) | 6 casos: `[1,2]`, `[3,2,1]`, `[3,1,2]`, `[1..7]`, inversa y `[2,2,1,3,2]`; invariantes tras **cada** inserción |

**ES:** `checkNode` (`:179`) recorre el snapshot e impone las invariantes; `rb_to_sequence` comprueba in-order con duplicados al final de cada caso. Las pruebas de propiedad usan `assert.are.equal(input, result)` para quick/heap y `assert.are_not.equal` + `assert.are.same(case.input, input)` para merge/árbol.

**EN:** `checkNode` (`:179`) walks the snapshot and enforces the invariants; `rb_to_sequence` checks in-order with duplicates at the end of each case. Ownership assertions use `assert.are.equal(input, result)` for quick/heap and `assert.are_not.equal` + `assert.are.same(case.input, input)` for merge/tree.

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Ninguna conocida / None known | — | Los cuatro contratos cumplen la especificación con las 71 pruebas en verde y el acta de evidencia en `verde`. |

**ES:** Ausencia de limitaciones acotada a lo verificado: comparaciones y escrituras de coste constante sobre tablas planas. **EN:** The absence of limitations is bounded by what was verified: constant-time comparisons and writes over flat tables.

## 📝 Notas de implementación / Implementation Notes

**ES:**

- **Recursión y TCO.** Lua no garantiza eliminación de la llamada de cola. Quick sort no depende de ella: `quick_sort_helper` recurre solo la partición menor, así que la pila queda acotada por $O(\log n)$. Merge desciende $\log n$ niveles y `insert_node` desciende $O(\log d)$: ambos acotados por la altura, no por $n$. `sift_down_impl` es iterativo precisamente para que la cota $O(1)$ auxiliar del heap sea real.
- **Propiedad y copias.** `quick_sort` y `heap_sort` devuelven la **misma** tabla recibida (y también para vacío y singleton); `merge_sort` y `red_black_tree_sort` devuelven una tabla **nueva** y no tocan la entrada, también para vacío y singleton. `copy_sequence` y las copias de mitades son superficiales, correcto porque los elementos son enteros.
- **Ausencia.** `nil` es `absent`; no hay excepciones ni códigos numéricos. Se distingue de `{}`, `{ 0 }` y `{ -1 }`.
- **Memoria.** No hay gestión manual: Lua recolecta las tablas intermedias (mitades de merge, nodos del árbol). `rb_snapshot` copia el árbol en profundidad y desacopla la prueba de la estructura viva.
- **Helpers de inspección.** `efficient_sort._test` expone `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence` y `rb_snapshot` como superficie de prueba autorizada por la especificación (Vía B), no como API pública de ordenamiento. `sift_down` valida `1 <= root <= n <= #arr` y devuelve `nil` sin mutar ante una llamada inválida.
- **Organización de las pruebas.** Un archivo con tres grupos: `sorting and ownership` (los 11 casos × 4 algoritmos + ausencia), `heap` (invariantes de construcción y extracción) y `red-black tree` (invariantes por inserción). Estado aislado por caso: cada `it` copia su entrada.
- **Sin `table.sort`.** Ningún algoritmo delega en la biblioteca; `table.sort` solo aparece en las pruebas para construir la secuencia esperada del grupo del heap y del árbol.

**EN:**

- **Recursion and TCO.** Lua does not guarantee tail-call elimination. Quick sort does not rely on it: `quick_sort_helper` recurses only on the smaller partition, so the stack is bounded by $O(\log n)$. Merge descends $\log n$ levels and `insert_node` descends $O(\log d)$: both bounded by height, not by $n$. `sift_down_impl` is iterative precisely so the heap's $O(1)$ auxiliary bound holds.
- **Ownership and copies.** `quick_sort` and `heap_sort` return the **same** table received (including empty and singleton); `merge_sort` and `red_black_tree_sort` return a **new** table and leave the input untouched, also for empty and singleton. `copy_sequence` and the half copies are shallow, which is correct because elements are integers.
- **Absence.** `nil` is `absent`; no exceptions and no numeric codes. It is distinct from `{}`, `{ 0 }`, and `{ -1 }`.
- **Memory.** No manual management: Lua collects intermediate tables (merge halves, tree nodes). `rb_snapshot` deep-copies the tree and decouples the test from the live structure.
- **Inspection helpers.** `efficient_sort._test` exposes `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence`, and `rb_snapshot` as a test surface authorised by the specification (Path B), not as a public sorting API. `sift_down` validates `1 <= root <= n <= #arr` and returns `nil` without mutating on an invalid call.
- **Test organisation.** One file with three groups: `sorting and ownership` (the 11 cases × 4 algorithms + absence), `heap` (build and extraction invariants), and `red-black tree` (per-insertion invariants). Isolated state per case: each `it` copies its input.
- **No `table.sort`.** No algorithm delegates to the library; `table.sort` appears only in tests to build the expected sequence for the heap and tree groups.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Acta de evidencia / Evidence record | [`lua.md`](../../../../docs/evidence/algorithms/efficient_sort/lua.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/`](../data_structures_basics/) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/`](../../foundations/numbers/) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](https://yorche3.github.io/programming_languages/core/00_Project_Initialization_Guide/) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [`Lua 5.5 Reference Manual`](https://www.lua.org/manual/5.5/) |
