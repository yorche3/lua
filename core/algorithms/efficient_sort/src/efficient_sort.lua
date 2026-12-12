local efficient_sort = {}

--- Internal node of the red-black tree.
-- @class RedBlackNode
-- @field key integer
-- @field count integer
-- @field color string "red" or "black"
-- @field left RedBlackNode|nil
-- @field right RedBlackNode|nil
local RedBlackNode = {}

--- @param value integer
-- @return RedBlackNode|nil
function RedBlackNode.new(value)
    return nil
end

--- Sort a sequence in place.
-- @param arr integer[]|nil
-- @return integer[]|nil The original sequence, or nil if absent.
function efficient_sort.quick_sort(arr)
    return nil
end

--- Sort without modifying the input.
-- @param arr integer[]|nil
-- @return integer[]|nil A new sequence, or nil if absent.
function efficient_sort.merge_sort(arr)
    return nil
end

--- Sort a sequence in place using a max-heap.
-- @param arr integer[]|nil
-- @return integer[]|nil The original sequence, or nil if absent.
function efficient_sort.heap_sort(arr)
    return nil
end

--- Sort without modifying the input, using a red-black tree.
-- @param arr integer[]|nil
-- @return integer[]|nil A new sequence, or nil if absent.
function efficient_sort.red_black_tree_sort(arr)
    return nil
end

-- Test surface; these helpers are not part of the sorting API.
local test_surface = {}
efficient_sort._test = test_surface

--- Build a max-heap in place on the supplied test sequence.
-- @param arr integer[]|nil
-- @return integer[]|nil
function test_surface.heap_build(arr)
    return nil
end

--- Restore the heap at root. Indices are 1-based; 1 <= root <= n <= #arr.
-- @param arr integer[]|nil
-- @param n integer Active prefix length.
-- @param root integer
-- @return integer[]|nil
function test_surface.sift_down(arr, n, root)
    return nil
end

--- Opaque red-black tree handle.
-- @class RBTree

--- @return RBTree|nil
function test_surface.rb_empty()
    return nil
end

--- Complete an insertion, including blackening the root.
-- @param tree RBTree
-- @param value integer
-- @return RBTree|nil
function test_surface.rb_insert(tree, value)
    return nil
end

--- @param tree RBTree
-- @return integer[]|nil
function test_surface.rb_to_sequence(tree)
    return nil
end

--- Return a detached structural snapshot, or nil for an empty tree.
-- @param tree RBTree
-- @return RedBlackNode|nil
function test_surface.rb_snapshot(tree)
    return nil
end

return efficient_sort
