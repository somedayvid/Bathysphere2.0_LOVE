require("utilities.drawTank")
local createTimer = require("utilities.timer")

local tankX = 25
local tankWidth = 175
local tankHeight = 50

local addLiquidTimer = createTimer(0.016)

local tank_startingLevel = 1

local components_default_startingValue = 0
local components_default_maxVolume = 50

local oxygen = CreateTank(tankX,  25, tankWidth, tankHeight, components_default_startingValue, components_default_maxVolume, "OXYGEN", tank_startingLevel, addLiquidTimer)
local nitrogen = CreateTank(tankX,100, tankWidth, tankHeight, components_default_startingValue, components_default_maxVolume, "NITROGEN", tank_startingLevel, addLiquidTimer)
local hydrogen = CreateTank(tankX,175,tankWidth, tankHeight, components_default_startingValue, components_default_maxVolume, "HYDROGEN", tank_startingLevel, addLiquidTimer)
local carbon = CreateTank(tankX,  250,tankWidth, tankHeight, components_default_startingValue, components_default_maxVolume, "CARBON", tank_startingLevel, addLiquidTimer)

local needs_default_startingValue = 50
local needs_default_maxVolume = 50

local air = CreateTank(tankX, 350,tankWidth,tankHeight, needs_default_startingValue, needs_default_maxVolume, "AIR", tank_startingLevel, addLiquidTimer)
local water = CreateTank(tankX, 425, tankWidth, tankHeight, needs_default_startingValue, needs_default_maxVolume, "WATER", tank_startingLevel, addLiquidTimer)
local nutrient = CreateTank(tankX,500, tankWidth, tankHeight, needs_default_startingValue, needs_default_maxVolume, "FOOD", tank_startingLevel, addLiquidTimer)

local energy_default_value = 100

local energy = CreateTank(550, 75, tankWidth, tankHeight, energy_default_value, energy_default_value, "ENERGY", tank_startingLevel, addLiquidTimer)

local consumption = 1
local atmosphericPressure = 1

local manager = {}

local tanks = {
    oxygen = oxygen,
    air = air,
    nitrogen = nitrogen,
    hydrogen = hydrogen,
    carbon = carbon,
    nutrient = nutrient,
    water = water,
    energy = energy
}

manager.tanks = tanks

local breathTimer = createTimer(3)

function manager.tanks.air:Breathe()
    if(breathTimer:isFinished()) then
        air:SubtractVolume(consumption * atmosphericPressure)
        carbon:AddVolume(consumption * atmosphericPressure)
        breathTimer:reset()
    end    
end

function manager.tanks.air:Equation(mixAmt)
    return "O".. 3 * mixAmt .." N" .. 8 * mixAmt .. " = A" .. 10 * mixAmt
end

function manager.tanks.air:HasEnoughToCreate(times)
    if(oxygen:HasEnoughVolume(3 * times) and nitrogen:HasEnoughVolume(8 * times)) then
        oxygen:SubtractVolume(3 * times)
        nitrogen:SubtractVolume(8 * times)
        return true
    else 
        return false
    end
end

function manager.tanks.air:Create(times)
    air:AddVolume(10 * times)
end

function manager.tanks.air:Update(dt)
    breathTimer:update(dt)
    manager.tanks.air:Breathe()
end

----------------------------------------------------------------------------------------

local eatTimer = createTimer(4)

function manager.tanks.nutrient:Eat()
    if(eatTimer:isFinished()) then
        nutrient:SubtractVolume(consumption)
        eatTimer:reset()
    end
end

function manager.tanks.nutrient:Equation(mixAmt)
    return "C".. 6 * mixAmt .." H" .. 12 * mixAmt .. " O" .. 6 * mixAmt .. " = N" .. 10 * mixAmt
end

function manager.tanks.nutrient:HasEnoughToCreate(times)
    if(carbon:HasEnoughVolume(6 * times) and hydrogen:HasEnoughVolume(12) and oxygen:HasEnoughVolume(6)) then
        carbon:SubtractVolume(6 * times)
        hydrogen:SubtractVolume(12 * times)
        oxygen:SubtractVolume(6 * times)
        return true
    else 
        return false
    end
end 

function manager.tanks.nutrient:Create(times)
    nutrient:AddVolume(10 * times)
end

function manager.tanks.nutrient:Update(dt)
    eatTimer:update(dt)
    manager.tanks.nutrient:Eat()
end

------------------------------------------------------------------------------------------
local drinkTimer = createTimer(5)

function manager.tanks.water:Drink()
    if(drinkTimer:isFinished()) then
        water:SubtractVolume(consumption)
        drinkTimer:reset()
    end
end

function manager.tanks.water:Equation(mixAmt)
    return "H".. 10 * mixAmt .." O" .. 5 * mixAmt .. " = W" .. 10 * mixAmt
end

function manager.tanks.water:HasEnoughToCreate(times)
    if(hydrogen:HasEnoughVolume(10 * times) and oxygen:HasEnoughVolume(5 * times)) then
        hydrogen:SubtractVolume(10 * times)
        oxygen:SubtractVolume(5 * times)
        return true
    else 
        return false
    end
end

function manager.tanks.water:Create(times)
    water:AddVolume(10 * times)
end

function water:Update(dt)
    drinkTimer:update(dt)
    manager.tanks.water:Drink()
end

-------------------------------------------------------------------------------------------

function manager.tanks.energy:Equation(mixAmt)
    return "C".. 4 * mixAmt .." H" .. 10 * mixAmt .. " O" .. 2 * mixAmt .. " H" .. 2 * mixAmt .. " = E" .. 10 * mixAmt
end

-- function HasEnoughToCreate(creationRequirements, times)
--     for key,value in pairs(creationRequirements) do
--         if(not key.obj:HasEnoughVolume(key.obj:amt * times)) then
--             return false
--         end
--     end

--     for key,value in pairs(creationRequirements) do
--         key.obj:SubtractVolume(key.obj:amt * times)
--     return true
-- end

-- function Create(times)

function manager.tanks.energy:HasEnoughToCreate(times)
    if(carbon:HasEnoughVolume(4 * times) and hydrogen:HasEnoughVolume(12 * times) and oxygen:HasEnoughVolume(2 * times)) then
        nitrogen:SubtractVolume(4 * times)
        hydrogen:SubtractVolume(12 * times)
        oxygen:SubtractVolume(2 * times)
        return true
    else 
        return false
    end
end

function manager.tanks.energy:Create(times)
    energy:AddVolume(10 * times)
end

local energyUsage = 1 
local energyTimer = createTimer(1)

function manager.tanks.energy:AdjustUsage(int)
    energyUsage = energyUsage + int
    consumption = consumption + int
end

function manager.tanks.energy:Use()
    if(energyTimer:isFinished()) then
        energy:SubtractVolume(energyUsage)
        energyTimer:reset()
    end
end
 
function energy:Update(dt)
    energyTimer:update(dt)
    manager.tanks.energy:Use()
end

manager.Reset = function()
    for key, value in pairs(manager.tanks) do
        value:Reset()
    end
    consumption = 1
    energyUsage = 1
end

manager.IncreasePressure = function()
    atmosphericPressure = atmosphericPressure + 1
end

manager.Update = function(dt)
    manager.tanks.air:Update(dt)
    manager.tanks.water:Update(dt)
    manager.tanks.energy:Update(dt)
    manager.tanks.nutrient:Update(dt)

    for key, value in pairs(manager.tanks) do
        value:AdjustVisualVolume(dt)
    end
end

manager.Draw = function()
    air:Draw()
    nutrient:Draw()
    water:Draw()
    oxygen:Draw()
    nitrogen:Draw()
    hydrogen:Draw()
    carbon:Draw()
end

return manager