--!strict
local ResourceCleaner = {}
type Callback = () -> ()

function ResourceCleaner.new()
    local pending: {Callback} = {}
    local closed = false
    local function add(dispose: Callback)
        assert(not closed, "scope already closed")
        assert(type(dispose) == "function", "expected cleanup callback")
        table.insert(pending, dispose)
    end
    local function close(): {number}
        local failed: {number} = {}
        if closed then return failed end
        closed = true
        for index = #pending, 1, -1 do
            local dispose = table.remove(pending)
            assert(dispose)
            local ok = pcall(dispose)
            if not ok then table.insert(failed, index) end
        end
        return failed
    end
    return table.freeze({add = add, close = close})
end

return table.freeze(ResourceCleaner)
