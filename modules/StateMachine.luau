--!strict
local StateMachine = {}

export type Graph = {[string]: {string}}

function StateMachine.new(graph: Graph, initial: string)
    assert(type(graph) == "table" and type(initial) == "string", "expected graph and initial state")
    local edges: {[string]: {[string]: boolean}} = {}
    for state, list in pairs(graph) do
        assert(type(state) == "string" and state ~= "" and type(list) == "table", "invalid state")
        local outgoing: {[string]: boolean} = {}
        local count = 0
        for index, target in pairs(list) do
            assert(type(index) == "number" and index >= 1 and index % 1 == 0, "invalid edge index")
            assert(type(target) == "string" and rawget(graph, target) ~= nil, "undeclared state")
            assert(not outgoing[target], "duplicate edge")
            outgoing[target] = true
            count += 1
        end
        for i = 1, count do
            assert(rawget(list, i) ~= nil, "sparse edge list")
        end
        edges[state] = outgoing
    end
    assert(edges[initial], "unknown initial state")
    local current = initial
    local function can(target: string): boolean
        assert(type(target) == "string" and edges[target], "unknown target state")
        return edges[current][target] == true
    end
    return table.freeze({
        state = function(): string return current end,
        terminal = function(): boolean return next(edges[current]) == nil end,
        can = can,
        transition = function(target: string): boolean
            if not can(target) then return false end
            current = target
            return true
        end,
    })
end

return table.freeze(StateMachine)
