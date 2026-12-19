-- Ordenamientos por comparación del módulo 08. El contrato, la propiedad de la
-- salida y las cotas están en el README; aquí solo queda lo propio del lenguaje:
-- `nil` es la ausencia, las secuencias son tablas 1-based (`#arr` es la longitud)
-- y la raíz del heap es la posición 1, no la 0 del pseudocódigo. `table.sort` no
-- se usa en ningún algoritmo.

local efficient_sort = {}

-- Nodo propio del árbol: key, count, color, left, right.
local RedBlackNode = {}
RedBlackNode.__index = RedBlackNode

function RedBlackNode.new(value)
    return setmetatable({ key = value, count = 1, color = "red", left = nil, right = nil }, RedBlackNode)
end

-- Test surface table; declared up front so the algorithms can reach it as an upvalue.
local test_surface = {}
efficient_sort._test = test_surface

-- ===== Helpers internos =====

local function swap(arr, i, j)
    arr[i], arr[j] = arr[j], arr[i]
end

-- Copia superficial: los valores son enteros, no objetos que deban clonarse.
local function copy_sequence(arr)
    local result = {}
    for i = 1, #arr do
        result[i] = arr[i]
    end
    return result
end

-- ===== Quick Sort: Hoare con pivote central =====

-- Partición de Hoare sobre `arr[low..high]`.
-- Devuelve una frontera `j` con `low <= j < high`, no la posición final del pivote.
local function partition(arr, low, high)
    local pivot = arr[low + ((high - low) // 2)]
    local i = low
    local j = high
    while true do
        while i < high and arr[i] < pivot do
            i = i + 1
        end
        while j > low and arr[j] > pivot do
            j = j - 1
        end
        if i >= j then
            return j
        end
        swap(arr, i, j)
        i = i + 1
        j = j - 1
    end
end

-- Recurre solo la partición menor e itera la mayor: pila `O(log n)`.
local function quick_sort_helper(arr, low, high)
    while low < high do
        local p = partition(arr, low, high)
        if p - low < high - p - 1 then
            quick_sort_helper(arr, low, p)
            low = p + 1
        else
            quick_sort_helper(arr, p + 1, high)
            high = p
        end
    end
end

-- Sort a sequence in place.
function efficient_sort.quick_sort(arr)
    if arr == nil then
        return nil
    end
    if #arr <= 1 then
        return arr
    end
    quick_sort_helper(arr, 1, #arr)
    return arr
end

-- ===== Merge Sort: división a la mitad y fusión estable =====

-- Fusiona dos secuencias ordenadas; la izquierda gana en igualdad.
local function merge(left, right)
    local result = {}
    local i = 1
    local j = 1
    local k = 1
    while i <= #left and j <= #right do
        if left[i] <= right[j] then
            result[k] = left[i]
            i = i + 1
        else
            result[k] = right[j]
            j = j + 1
        end
        k = k + 1
    end
    while i <= #left do
        result[k] = left[i]
        i = i + 1
        k = k + 1
    end
    while j <= #right do
        result[k] = right[j]
        j = j + 1
        k = k + 1
    end
    return result
end

-- Reconstruye por niveles; la copia base cubre los tamaños cero y uno.
local function merge_sort_copy(arr)
    if #arr <= 1 then
        return copy_sequence(arr)
    end
    local mid = #arr // 2
    local left = {}
    local right = {}
    for i = 1, mid do
        left[i] = arr[i]
    end
    for i = mid + 1, #arr do
        right[i - mid] = arr[i]
    end
    return merge(merge_sort_copy(left), merge_sort_copy(right))
end

-- Sort without modifying the input.
function efficient_sort.merge_sort(arr)
    if arr == nil then
        return nil
    end
    return merge_sort_copy(arr)
end

-- ===== Heap Sort: max-heap plano con sift_down iterativo =====

-- Sift-down iterativo sobre el heap activo `arr[1..n]`; requiere `1 <= root <= n`.
local function sift_down_impl(arr, n, root)
    local half = n // 2
    while root <= half do
        local largest = root
        local left = 2 * root
        if arr[left] > arr[largest] then
            largest = left
        end
        if left + 1 <= n and arr[left + 1] > arr[largest] then
            largest = left + 1
        end
        if largest == root then
            return arr
        end
        swap(arr, root, largest)
        root = largest
    end
    return arr
end

-- Sort a sequence in place using a max-heap.
function efficient_sort.heap_sort(arr)
    if arr == nil then
        return nil
    end
    local n = #arr
    if n <= 1 then
        return arr
    end
    for i = n // 2, 1, -1 do
        sift_down_impl(arr, n, i)
    end
    for last = n, 2, -1 do
        swap(arr, 1, last)
        sift_down_impl(arr, last - 1, 1)
    end
    return arr
end

-- ===== Red-Black Tree Sort: LLRB 2-3 con contador =====

-- `nil` es la hoja conceptual negra: `is_red` es falso y no se leen campos.
local function is_red(node)
    return node ~= nil and node.color == "red"
end

local function opposite(color)
    if color == "red" then
        return "black"
    end
    return "red"
end

-- Rotación izquierda; transfiere el color del enlace y devuelve la nueva raíz.
local function rotate_left(node)
    local child = node.right
    node.right = child.left
    child.left = node
    child.color = node.color
    node.color = "red"
    return child
end

-- Rotación derecha; transfiere el color del enlace y devuelve la nueva raíz.
local function rotate_right(node)
    local child = node.left
    node.left = child.right
    child.right = node
    child.color = node.color
    node.color = "red"
    return child
end

-- Cambia el color del nodo y de sus dos hijos rojos.
local function flip_colors(node)
    node.color = opposite(node.color)
    node.left.color = opposite(node.left.color)
    node.right.color = opposite(node.right.color)
end

-- Inserta reparando con las tres reglas en orden; puede devolver una raíz roja.
local function insert_node(node, value)
    if node == nil then
        return RedBlackNode.new(value)
    end
    if value < node.key then
        node.left = insert_node(node.left, value)
    elseif value > node.key then
        node.right = insert_node(node.right, value)
    else
        node.count = node.count + 1
    end
    if is_red(node.right) and not is_red(node.left) then
        node = rotate_left(node)
    end
    if is_red(node.left) and is_red(node.left.left) then
        node = rotate_right(node)
    end
    if is_red(node.left) and is_red(node.right) then
        flip_colors(node)
    end
    return node
end

-- Recorre in-order y añade cada clave `count` veces: emisión `Theta(n)`.
local function append_in_order(node, result)
    if node == nil then
        return result
    end
    append_in_order(node.left, result)
    for _ = 1, node.count do
        result[#result + 1] = node.key
    end
    append_in_order(node.right, result)
    return result
end

-- Sort without modifying the input, using a red-black tree.
function efficient_sort.red_black_tree_sort(arr)
    if arr == nil then
        return nil
    end
    local root = nil
    for i = 1, #arr do
        root = insert_node(root, arr[i])
        root.color = "black"
    end
    return append_in_order(root, {})
end

-- Test surface; these helpers are not part of the sorting API.

-- Build a max-heap in place on the supplied test sequence.
function test_surface.heap_build(arr)
    if arr == nil then
        return nil
    end
    local n = #arr
    for i = n // 2, 1, -1 do
        sift_down_impl(arr, n, i)
    end
    return arr
end

-- Restore the heap at root. Indices are 1-based; 1 <= root <= n <= #arr.
-- An invalid call returns absent without mutating the sequence.
function test_surface.sift_down(arr, n, root)
    if arr == nil or n <= 0 or n > #arr or root < 1 or root > n then
        return nil
    end
    sift_down_impl(arr, n, root)
    return arr
end

-- Opaque red-black tree handle.

function test_surface.rb_empty()
    return { root = nil }
end

-- Complete an insertion, including blackening the root.
function test_surface.rb_insert(tree, value)
    if tree == nil then
        return nil
    end
    local root = insert_node(tree.root, value)
    root.color = "black"
    tree.root = root
    return tree
end

function test_surface.rb_to_sequence(tree)
    if tree == nil then
        return nil
    end
    return append_in_order(tree.root, {})
end

-- Return a detached structural snapshot, or nil for an empty tree.
function test_surface.rb_snapshot(tree)
    if tree == nil or tree.root == nil then
        return nil
    end
    local function copy_node(node)
        if node == nil then
            return nil
        end
        return {
            key = node.key,
            count = node.count,
            color = node.color,
            left = copy_node(node.left),
            right = copy_node(node.right),
        }
    end
    return copy_node(tree.root)
end

return efficient_sort
