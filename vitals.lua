local vitals = {}

local fluidsManager = require("fluidsManager")
local createTimer = require("utilities.timer")
local levelManager = require("levelManager")
local sounds = require("audioManager")

local fluids = fluidsManager.tanks

local HRTimer = createTimer(3, false)

local canDie = true

local heartRate = {
    "Low",
    "Moderate-Low",
    "Moderate",
    "Moderate-High",
    "High"
}

local anchorHR = 60
local currentHR = anchorHR
local currentHRIndex = 1
local fluctuationRange = 15

local heartColor = {
    r = 0,
    g = 1,
    b = 0
}

local HRImpact = {
    lowOxygen = false,
    lowWater = false,
    lowNutrient = false,
    highActivity = false
}

local DepletedResources = {
    oxygen = false,
    water = false,
    nutrient = false
}

local default_dyingTime = 15
local dying = false
local dyingTimer = createTimer(default_dyingTime, true)

local dead = false

local warningPosY = 200

local function SetHeartColor(r,g,b)
    heartColor.r = r/255
    heartColor.g = g/255
    heartColor.b = b/255
end

local function UpdateHeartRate(dt)
    HRTimer:update(dt)
    if(HRTimer:isFinished()) then
        local randHR = math.random(anchorHR - fluctuationRange, anchorHR + fluctuationRange)
        currentHR = randHR
        HRTimer:reset()
    end
end

local function ChangeHeartMonitorColor()
    if(currentHRIndex == 1) then
        SetHeartColor(0,255,0)
    elseif(currentHRIndex == 2) then
        SetHeartColor(223,255,0)
    elseif(currentHRIndex == 3) then
        SetHeartColor(208,228,41)
    elseif(currentHRIndex == 4) then
        SetHeartColor(228,97,41)
    elseif(currentHRIndex == 5) then
        SetHeartColor(255,0,0)
    end

    anchorHR = currentHRIndex * 20 + 40
end

local function DrawHeartMonitor() 
    love.graphics.setColor(heartColor.r,heartColor.g,heartColor.b)
    love.graphics.rectangle("fill", 625, 150, 100, 25)
    love.graphics.setColor(0,0,0)
    love.graphics.print("HR: " .. currentHR, 625,150)
end

local function ImpactChange(i)
    currentHRIndex = currentHRIndex + i
    ChangeHeartMonitorColor()
end

local function DrawDeathCountdown()
    if(dying) then
        love.graphics.setColor(1,0,0)
        love.graphics.printf("Detected: Life sustaining resource depleted. Estimated time left: "..math.floor(dyingTimer:timeLeft()) .. " seconds", love.graphics.getWidth()/3, warningPosY, love.graphics.getWidth()/3, "center")
    end
end

vitals.ResetDeath = function()
    dead = false
end

vitals.GetDead = function()
    return dead
end

vitals.Died = function()
    if(canDie) then
        dead = true
    end
end

vitals.Reset = function()
    dyingTimer = createTimer(default_dyingTime, true)
    vitals.ResetDeath()
    dying = false
    DepletedResources.oxygen = false
    DepletedResources.nutrient = false
    DepletedResources.water = false
    for key, value in pairs(HRImpact) do
        key = false
    end
end

vitals.Update = function(dt)
    dyingTimer:update(dt)
    
    if(dyingTimer:isFinished()) then
        vitals.Died()
    end

    UpdateHeartRate(dt)
    if(fluids.air:GetVolume() < fluids.air:GetMaxVolume()/10 and HRImpact.lowOxygen == false) then
        HRImpact.lowOxygen = true
        ImpactChange(1)
    elseif(fluids.air:GetVolume() > fluids.air:GetMaxVolume()/10 and HRImpact.lowOxygen == true) then
        HRImpact.lowOxygen = false
        ImpactChange(-1)
    end

    if(fluids.water:GetVolume() < fluids.water:GetMaxVolume()/10 and HRImpact.lowWater == false) then
        HRImpact.lowWater = true
        ImpactChange(1)
    elseif(fluids.water:GetVolume() > fluids.water:GetMaxVolume()/10 and HRImpact.lowWater == true) then
        HRImpact.lowWater = false
        ImpactChange(-1)
    end

    if(fluids.nutrient:GetVolume() < fluids.nutrient:GetMaxVolume()/10 and HRImpact.lowNutrient == false) then
        HRImpact.lowNutrient = true
        ImpactChange(1)
    elseif(fluids.nutrient:GetVolume() > fluids.nutrient:GetMaxVolume()/10 and HRImpact.lowNutrient == true) then
        HRImpact.lowNutrient = false
        ImpactChange(-1)
    end

    if(levelManager.GetSpeed() >= 3 and not HRImpact.highActivity) then
        HRImpact.highActivity = true
        ImpactChange(1)
    elseif(levelManager.GetSpeed() < 3 and HRImpact.highActivity) then
        HRImpact.highActivity = false
        ImpactChange(-1)
    end

    if(math.floor(fluids.air:GetVolume()) <= 0 and not DepletedResources.oxygen) then
        if(not dying) then
            dying = true
            sounds.emergency:play()
        else
            dyingTimer = createTimer(dyingTimer:timeLeft() - 5, false)
        end
        DepletedResources.oxygen = true
    end
    if(math.floor(fluids.water:GetVolume()) <= 0 and not DepletedResources.water) then
        if(not dying) then
            sounds.emergency:play()
            dying = true
        else
            dyingTimer = createTimer(dyingTimer:timeLeft() - 5, false)
        end
        DepletedResources.water = true
    end
    if(math.floor(fluids.nutrient:GetVolume()) <= 0 and not DepletedResources.nutrient) then
        if(not dying) then
            sounds.emergency:play()
            dying = true
        else
            dyingTimer = createTimer(dyingTimer:timeLeft() - 5, false)
        end
        DepletedResources.nutrient = true
    end

    if(fluids.water:GetVolume() > 0 and fluids.air:GetVolume() > 0 and fluids.nutrient:GetVolume() > 0 and dying) then
        dying = false
        dyingTimer:reset()
        dyingTimer:pause()
        for key, value in pairs(DepletedResources) do
            key = false
        end
    end
end

vitals.Draw = function()
    DrawHeartMonitor()
    DrawDeathCountdown()
end

return vitals