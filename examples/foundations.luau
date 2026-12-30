local StateMachine = require("../modules/StateMachine")
local TargetSelector = require("../modules/TargetSelector")
local LootRoller = require("../modules/LootRoller")

local run = StateMachine.new({ready = {"active"}, active = {"complete"}, complete = {}}, "ready")
local targets = {east = {distance = 6}, west = {distance = 6}}
local loot = LootRoller.new({{id = "stone", weight = 3}, {id = "leaf", weight = 1}})

assert(run.transition("active"))
local target = TargetSelector.select(targets, function(actor)
    if actor.distance <= 10 then return -actor.distance end
    return nil
end)
assert(target == "east" and run.transition("complete"))
local item = loot.roll(function(total) return total end) -- fixed final ticket for this demo
assert(item == "leaf" and loot.probabilities[item] == 0.25)
print(run.state(), target, item, loot.probabilities[item])
