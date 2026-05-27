local upgrades = {}

local money = require("currencyManager")
local suit = require("suitInterfaceManager")
local fluidsManager = require("fluidsManager")
local sounds = require("audioManager")

local nonTankUpgrades = {
    {
        name = "Auto Ore Mining", 
        upgrade = function() money.ImproveAutoCollect() end,
        baseCost = 300, cost = 300, 
        level = 0,
        description = "Automatically mines ore every second equal to upgrade level.",
    },
    {
        name = "Faster Mixer", 
        upgrade = function() suit.ImproveMixingSpeed() end, 
        baseCost = 2000, cost = 2000, 
        level = 0,
        description = "Decreases mixing speed by 5% per upgrade level.",
    },
    {
        name = "Improved Gaseous Filters", 
        upgrade = function() suit.ImproveGasRate() end, 
        baseCost = 5000, cost = 5000, 
        level = 0,
        description = "Gain additional gas per collection equal to upgrade level"
    },
    {
        name = "Improved Manual Collection", 
        upgrade = function() money.ImproveManualCollect() end, 
        baseCost = 2000, cost = 2000, 
        level = 0,
        description = "Every manual collection triggers an additional time equal to upgrade level."
    },
    {
        name = "Auto Gaseous Collection", 
        upgrade = function() suit.ImproveAutoCollect() end, 
        baseCost = 1000, cost = 1000, 
        level = 0,
        description = "Automatically collects gas every second equal to upgrade level."
    },
    {
        name = "Expanded Hydrogen Filter", 
        upgrade = function() suit.ImproveFilter(0) end, 
        baseCost = 300, cost = 300, 
        level = 0,
        description = "Increased chance to collect hydrogen."
    },
    {
        name = "Expanded Nitrogen Filter", 
        upgrade = function() suit.ImproveFilter(1) end, 
        baseCost = 200, cost = 200, 
        level = 0,
        description = "Increased chance to collect nitrogen."
    }
}

local inheritance = {
    name = "Survivor's Benefit",
    upgrade = function(amt) money.IncreaseSurvivorsBenefit(amt) end,
    baseCost = 1000, cost = 1000,
    level = 0,
    description = "\"Just insurance for the worst case scenario. You wouldn't want to leave them with nothing right?\""
}

local tanks = fluidsManager.tanks

local function GetVolumeDifference(fluid)
    return fluid:GetMaxVolume() - fluid:GetVolume()
end

local refills = {
    {
        name = "Air Refill",
        upgrade = function() tanks.air:AddVolume(9999999) end,
        obj = tanks.air,
        cost = 0,
        description = "Refills air"
    },
    {
        name = "Water Refill",
        upgrade = function() tanks.water:AddVolume(9999999) end,
        obj = tanks.water,
        cost = 0,
        description = "Refills water"
    },
    {
        name = "Nutrient Refill",
        upgrade = function() tanks.nutrient:AddVolume(9999999) end,
        obj = tanks.nutrient,
        cost = 0,
        description = "Refills nutrients"
    }
}

upgrades.Reset = function()
    for i = 1, #nonTankUpgrades, 1 do
        local upgrade = nonTankUpgrades[i]
        upgrade.cost = upgrade.baseCost
        upgrade.level = 0
    end
    inheritance.cost = inheritance.baseCost
    inheritance.level = 0
end

upgrades.Refill = function(index)
    local table = refills[index]
    local cost = math.floor(table.cost)
    if(money.Money() >= cost) then
        money.SubtractMoney(cost)
        table.upgrade()
        sounds.TryPlay(sounds.click)
    else
        sounds.TryPlay(sounds.error)
    end
end

upgrades.Upgrade = function(index)
    local table = nonTankUpgrades[index]
    if(money.Money() >= table.cost) then
        money.SubtractMoney(table.cost)
        table.upgrade()
        table.cost = table.cost * 1.15
        table.cost = math.floor(table.cost)
        table.level = table.level + 1
        sounds.TryPlay(sounds.click)
    else
        sounds.TryPlay(sounds.error)
    end
end

upgrades.InheritanceUpgrade = function()
    if(money.Money() >= inheritance.cost) then
        money.SubtractMoney(inheritance.cost)
        inheritance.upgrade(inheritance.cost)
        inheritance.cost = inheritance.cost * 2
        inheritance.level = inheritance.level + 1
        sounds.TryPlay(sounds.click)
    else
        sounds.TryPlay(sounds.error)
    end
end

upgrades.GetInheritance = function()
    return inheritance
end

upgrades.GetRefills = function()
    return refills
end

upgrades.GetList = function()
    return nonTankUpgrades
end

upgrades.GetEntry = function(index)
    return nonTankUpgrades[index]
end

return upgrades