local state = {}
local fluids = require("fluidsManager")
local vitals = require("vitals")
local level = require("levelManager")
local createTimer = require("utilities.timer")

local blinkingTimer = createTimer(0.25)
local blink = 1

local energy = fluids.tanks.energy

local energyState = {
    "Functional",
    "Life Support",
    "Dead"
}

local onLifeSupport = false

local currentEnergyState = energyState[1]

local warningYPos = 150

local function ToggleWarning()
    if(blink == 1) then
        blink = 0
    else
        blink = 1
    end
end

local function DrawWarning()
    if(currentEnergyState == energyState[2]) then
        love.graphics.setColor(blink,0,0)
        love.graphics.printf("Low energy!", 0, warningYPos, love.graphics.getWidth(), "center")
    end
end

local function ChangeEnergyState()
    local energyAmt = energy:GetVolume() 
    if(energyAmt > 20 and currentEnergyState ~= energyState[1]) then
        currentEnergyState = energyState[1]
        onLifeSupport = false
    elseif(energyAmt <= 20 and energyAmt > 1 and currentEnergyState ~= energyState[2]) then
        currentEnergyState = energyState[2]
        onLifeSupport = true
        blinkingTimer:continue()
        local resetToBaseNum = -(level.GetSpeed() - 1)
        level.AdjustMovementSpeed(resetToBaseNum)
    elseif(energyAmt < 1 and currentEnergyState ~= energyState[3]) then
        currentEnergyState = energyState[3]
        vitals.Died()
    end
end

state.OnLifeSupport = function()
    return onLifeSupport
end

state.Update = function(dt)
    ChangeEnergyState()
    blinkingTimer:update(dt)
    if(blinkingTimer:isFinished()) then
        ToggleWarning()
        blinkingTimer:reset()
    end
end
    
state.Draw = function()
    energy:Draw()
    vitals.Draw()
    DrawWarning()
end

return state