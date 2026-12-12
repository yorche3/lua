-- Casos de prueba de la especificación 08_Efficient_Sort.md (11 filas).
--
-- Ausencia: `nil` es el valor `absent` de Lua; no se usan excepciones ni
-- códigos numéricos. Las secuencias son tablas 1-based. Quick/heap ordenan en
-- sitio (misma identidad); merge/rojo-negro no alteran la entrada y devuelven
-- otra tabla, incluso para vacío y un elemento.
package.path = "./src/?.lua;./src/?/init.lua;" .. package.path

local efficient_sort = require("efficient_sort")
local helpers = efficient_sort._test

-- Fixtures: un nombre por cada entrada y cada salida esperada.
local unorderedInput = { 12, 11, 13, 5, 6, 7 }
local unorderedOutput = { 5, 6, 7, 11, 12, 13 }
local duplicatesInput = { 4, 10, 3, 5, 1, 4 }
local duplicatesOutput = { 1, 3, 4, 4, 5, 10 }
local allEqualInput = { 5, 5, 5 }
local allEqualOutput = { 5, 5, 5 }
local ascendingInput = { 1, 2, 3, 4, 5 }
local ascendingOutput = { 1, 2, 3, 4, 5 }
local reverseInput = { 9, 8, 7, 6, 5, 4 }
local reverseOutput = { 4, 5, 6, 7, 8, 9 }
local oddSizeInput = { 3, 1, 2 }
local oddSizeOutput = { 1, 2, 3 }
local evenSizeInput = { 4, 2, 1, 3 }
local evenSizeOutput = { 1, 2, 3, 4 }
local negativesInput = { 0, -5, 7, -2, 3 }
local negativesOutput = { -5, -2, 0, 3, 7 }
local twoSwapInput = { 2, 1 }
local twoSwapOutput = { 1, 2 }
local twoOrderedInput = { 1, 2 }
local twoOrderedOutput = { 1, 2 }
local twoEqualInput = { 1, 1 }
local twoEqualOutput = { 1, 1 }
local repeatedNegativesInput = { -1, 0, -1 }
local repeatedNegativesOutput = { -1, -1, 0 }
local singleInput = { 1 }
local singleOutput = { 1 }
local emptyInput = {}
local emptyOutput = {}
local zeroInput = { 0 }
local minusOneInput = { -1 }

-- Casos de ordenamiento: cada fila es un caso (o sus subcasos) de la tabla.
local sortCases = {
    { name = "unordered sequence", input = unorderedInput, expected = unorderedOutput },
    { name = "sequence with duplicates", input = duplicatesInput, expected = duplicatesOutput },
    { name = "all equal", input = allEqualInput, expected = allEqualOutput },
    { name = "ascending", input = ascendingInput, expected = ascendingOutput },
    { name = "reverse-ordered sequence", input = reverseInput, expected = reverseOutput },
    { name = "odd size", input = oddSizeInput, expected = oddSizeOutput },
    { name = "even size", input = evenSizeInput, expected = evenSizeOutput },
    { name = "sequence with negatives", input = negativesInput, expected = negativesOutput },
    { name = "two elements swapped", input = twoSwapInput, expected = twoSwapOutput },
    { name = "two elements ordered", input = twoOrderedInput, expected = twoOrderedOutput },
    { name = "two equal elements", input = twoEqualInput, expected = twoEqualOutput },
    { name = "repeated negatives", input = repeatedNegativesInput, expected = repeatedNegativesOutput },
    { name = "single element", input = singleInput, expected = singleOutput },
    { name = "empty sequence", input = emptyInput, expected = emptyOutput },
}

local algorithms = {
    { name = "quick_sort", fn = efficient_sort.quick_sort, in_place = true },
    { name = "heap_sort", fn = efficient_sort.heap_sort, in_place = true },
    { name = "merge_sort", fn = efficient_sort.merge_sort, in_place = false },
    { name = "red_black_tree_sort", fn = efficient_sort.red_black_tree_sort, in_place = false },
}

local function copy(sequence)
    local result = {}
    for i = 1, #sequence do
        result[i] = sequence[i]
    end
    return result
end

local function frequencies(sequence)
    local counts = {}
    for i = 1, #sequence do
        counts[sequence[i]] = (counts[sequence[i]] or 0) + 1
    end
    return counts
end

local function assertSequence(subject, actual, expected)
    assert.is_table(actual, subject .. " should return a present sequence")
    assert.are.equal(#expected, #actual, subject .. " should preserve the length")
    assert.are.same(expected, actual, subject .. " should be sorted")
    assert.are.same(frequencies(expected), frequencies(actual), subject .. " should preserve frequencies")
end

local function isHeap(arr, n)
    for i = 1, n do
        local left, right = 2 * i, 2 * i + 1
        if left <= n and arr[i] < arr[left] then
            return false
        end
        if right <= n and arr[i] < arr[right] then
            return false
        end
    end
    return true
end

describe("efficient_sort: sorting and ownership", function()
    for _, algorithm in ipairs(algorithms) do
        describe(algorithm.name, function()
            for _, case in ipairs(sortCases) do
                it(case.name .. " should be sorted", function()
                    local subject = algorithm.name .. " " .. case.name
                    local input = copy(case.input)
                    local result = algorithm.fn(input)
                    assertSequence(subject, result, case.expected)
                    if algorithm.in_place then
                        assert.are.equal(input, result, subject .. " should keep the input identity")
                        assert.are.same(case.expected, input, subject .. " should leave the input sorted")
                    else
                        assert.are_not.equal(input, result, subject .. " should return another container")
                        assert.are.same(case.input, input, subject .. " should not modify the input")
                    end
                end)
            end

            it("absent input should return absent, distinct from present sequences", function()
                assert.is_nil(algorithm.fn(nil), algorithm.name .. " should return absent for absent input")
                assert.is_table(algorithm.fn(copy(emptyInput)), algorithm.name .. " should return a present empty sequence for []")
                assert.are.same(zeroInput, algorithm.fn(copy(zeroInput)), algorithm.name .. " should keep [0] distinct from absent")
                assert.are.same(minusOneInput, algorithm.fn(copy(minusOneInput)), algorithm.name .. " should keep [-1] distinct from absent")
            end)
        end)
    end
end)

describe("efficient_sort: heap", function()
    local heapSizes = {
        { name = "odd size", input = { 3, 1, 2, 5, 4 } },
        { name = "even size", input = { 4, 2, 1, 3 } },
        { name = "node with only a left child", input = { 1, 2, 3, 4, 5, 6 } },
        { name = "negatives and duplicates", input = { 0, -5, 7, -2, 3, 7, -5 } },
    }

    for _, case in ipairs(heapSizes) do
        it("heap_build and each extraction should keep the heap invariants: " .. case.name, function()
            local arr = copy(case.input)
            local built = helpers.heap_build(arr)
            assert.is_table(built, "heap_build should return the sequence")
            assert.are.same(frequencies(case.input), frequencies(built), "heap_build should preserve frequencies")
            assert.is_true(isHeap(built, #built), "heap_build should leave parent >= children")

            local n = #built
            while n > 1 do
                built[1], built[n] = built[n], built[1]
                n = n - 1
                helpers.sift_down(built, n, 1)
                assert.is_true(isHeap(built, n), "sift_down should restore parent >= children at n=" .. n)
                for i = n + 1, #built - 1 do
                    assert.is_true(built[i] <= built[i + 1], "suffix should be sorted at n=" .. n)
                end
                for i = 1, n do
                    assert.is_true(built[i] <= built[n + 1], "prefix values should be <= suffix at n=" .. n)
                end
            end

            local expected = copy(case.input)
            table.sort(expected)
            assert.are.same(expected, built, "the extractions should leave the sequence sorted")
        end)
    end

    it("heap_build and sift_down should return absent for absent input", function()
        assert.is_nil(helpers.heap_build(nil), "heap_build should return absent for absent input")
        assert.is_nil(helpers.sift_down(nil, 0, 1), "sift_down should return absent for absent input")
    end)
end)

describe("efficient_sort: red-black tree", function()
    -- Devuelve la altura negra y la suma de contadores; falla si rompe algo.
    local function checkNode(node, lower, upper, subject)
        if node == nil then
            return 1, 0
        end
        assert.is_true(node.color == "red" or node.color == "black", subject .. ": color should be red or black")
        assert.is_true(node.count >= 1, subject .. ": count should be positive")
        if lower ~= nil then
            assert.is_true(node.key > lower, subject .. ": key should be above ancestor lower bound")
        end
        if upper ~= nil then
            assert.is_true(node.key < upper, subject .. ": key should be below ancestor upper bound")
        end
        if node.color == "red" then
            assert.is_false(node.left ~= nil and node.left.color == "red", subject .. ": no red-red link on left")
            assert.is_false(node.right ~= nil and node.right.color == "red", subject .. ": no red-red link on right")
        end
        assert.is_false(node.right ~= nil and node.right.color == "red", subject .. ": no red right link (LLRB)")
        local leftHeight, leftSum = checkNode(node.left, lower, node.key, subject)
        local rightHeight, rightSum = checkNode(node.right, node.key, upper, subject)
        assert.are.equal(leftHeight, rightHeight, subject .. ": black height should be equal")
        return leftHeight + (node.color == "black" and 1 or 0), leftSum + rightSum + node.count
    end

    local insertionCases = {
        { name = "[1, 2] left rotation", input = { 1, 2 } },
        { name = "[3, 2, 1] right rotation and colors", input = { 3, 2, 1 } },
        { name = "[3, 1, 2] combined rotations", input = { 3, 1, 2 } },
        { name = "[1..7] propagation", input = { 1, 2, 3, 4, 5, 6, 7 } },
        { name = "[7..1] reverse propagation", input = { 7, 6, 5, 4, 3, 2, 1 } },
        { name = "[2, 2, 1, 3, 2] counters", input = { 2, 2, 1, 3, 2 } },
    }

    for _, case in ipairs(insertionCases) do
        it("each insertion should keep the invariants: " .. case.name, function()
            local tree = helpers.rb_empty()
            assert.is_not_nil(tree, "rb_empty should return a tree")
            assert.is_nil(helpers.rb_snapshot(tree), "an empty tree should have a nil snapshot")
            for i, value in ipairs(case.input) do
                tree = helpers.rb_insert(tree, value)
                local subject = case.name .. " after insertion " .. i
                local root = helpers.rb_snapshot(tree)
                assert.is_not_nil(root, subject .. ": snapshot should have a root")
                assert.are.equal("black", root.color, subject .. ": root should be black")
                local _, total = checkNode(root, nil, nil, subject)
                assert.are.equal(i, total, subject .. ": counters should sum to the insertions")
            end
            local expected = copy(case.input)
            table.sort(expected)
            assert.are.same(expected, helpers.rb_to_sequence(tree), case.name .. ": in-order should keep duplicates")
        end)
    end
end)
