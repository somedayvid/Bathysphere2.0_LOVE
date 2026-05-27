local int = {}
require("utilities.mouseHover")
local createTimer = require("utilities.timer")
local fluidsManager = require("fluidsManager")
local currency = require("currencyManager")
local movement = require("levelManager")
local sounds = require("audioManager")
local suit = require("suitStateDisplay")

local collectZoneWidth = 200
local collectZoneHeight = 100
local collectZoneX = love.graphics.getWidth()/2- collectZoneWidth/2
local collectZoneY = love.graphics.getHeight()/2 - collectZoneHeight/2

local font = love.graphics.getFont()

local screens = {
    ["Movement"] = 1,
    ["Collection"] = 2,
    ["Mixing"] = 3,
    [1] = "Movement",
    [2] = "Collection",
    [3] = "Mixing",
    [4] = "Movement"
}

local mixBtnOrigin = {
    x = love.graphics.getWidth()/2 - collectZoneWidth/4,
    y = love.graphics.getHeight()/2 - collectZoneHeight/2,
    size = 50
}

local mixBtns = {
    {
        name = "Air",
        x = mixBtnOrigin.x,
        y = mixBtnOrigin.y,
        obj = fluidsManager.tanks.air
    },
    {
        name = "Water",
        x = mixBtnOrigin.x + mixBtnOrigin.size,
        y = mixBtnOrigin.y,
        obj = fluidsManager.tanks.water
    },
    {
        name = "Nutrient",
        x = mixBtnOrigin.x,
        y = mixBtnOrigin.y + mixBtnOrigin.size,
        obj = fluidsManager.tanks.nutrient

    },
    {
        name = "Energy",
        x = mixBtnOrigin.x + mixBtnOrigin.size,
        y = mixBtnOrigin.y + mixBtnOrigin.size,
        obj = fluidsManager.tanks.energy
    }
}

local mixConfirmBtn = {
    width = 100,
    height = 25,
    x = love.graphics.getWidth()/2 - 50,
    y = 400
}

local movementButtons = {
    ["display"] = 
        { 
            width = 75,
            height = 25, 
            y = love.graphics.getHeight()/2 + 35,
            x = love.graphics.getWidth()/2 - 75/2 
        },
    ["adjustment"] = 
        {
            size = 25,
            offset = 50
        }
}

local mixAmt = 1

local speed = 1

local currentScreen = "Movement"

local displayBtn = movementButtons["display"]
local adjBtn = movementButtons["adjustment"]

local default_timeToMix = 5
local timeToMix = default_timeToMix
local mixingTimer = createTimer(.1, false)
local inMixingMode = false
local mixingTimeProgressBar = 0

local mixSelected = false

local currentObj = nil

local autoGasTimer = createTimer(1, false)
local autoGasRate = 0
local perCollectGasAmt = 1

local gasPercentages = {
    ["Oxygen"] = 75,
    ["Nitrogen"] = 20,
    ["Hydrogen"] = 5
}

local totalGasPercent = 101

local function DrawScreenZone()
    love.graphics.setColor(255,255,255)
    love.graphics.rectangle("line", collectZoneX, collectZoneY, collectZoneWidth, collectZoneHeight * 2)
end

local function DrawNextScreenButton()
    love.graphics.setColor(255,255,255)
    love.graphics.rectangle("line", collectZoneX + collectZoneWidth/2, collectZoneY + 2 * collectZoneHeight, 100, 25)
    love.graphics.print(currentScreen, collectZoneX, collectZoneY + 2 * collectZoneHeight)
    love.graphics.print("Next", collectZoneX + collectZoneWidth/2, collectZoneY + 2 * collectZoneHeight)
end

local function DrawMovementButtons()
    if(not suit.OnLifeSupport()) then
        love.graphics.setColor(255,255,255)
        love.graphics.rectangle("line", displayBtn.x, displayBtn.y, displayBtn.width, displayBtn.height)
        love.graphics.printf(movement.GetSpeed(), 0, displayBtn.y, love.graphics.getWidth(), "center")

        love.graphics.rectangle("fill", displayBtn.x - adjBtn.offset, displayBtn.y, adjBtn.size, adjBtn.size)
        love.graphics.rectangle("fill", displayBtn.x + displayBtn.width + adjBtn.offset - adjBtn.size, displayBtn.y, adjBtn.size, adjBtn.size)
    else
        love.graphics.setColor(1,0,0)
        love.graphics.printf("LIFE SUPPORT SYSTEM ACTIVATED", 0, displayBtn.y, love.graphics.getWidth(), "center")
    end
end

local function DrawCollectionZone(i)
    love.graphics.setColor(255,255,255)
    love.graphics.rectangle("line", collectZoneX, collectZoneY + i * collectZoneHeight, collectZoneWidth, collectZoneHeight)
end

local function DrawMixtureButtons(index)
    local table = mixBtns[index]
    love.graphics.rectangle("line", table.x, table.y, mixBtnOrigin.size, mixBtnOrigin.size)
    love.graphics.print(table.name, table.x, table.y)
end

local function AdjustMixAmt(amt) 
    if(mixAmt + amt > 0) then
        mixAmt = mixAmt + amt
        if(amt > 0) then
            timeToMix = timeToMix * 1.15
        else
            timeToMix = timeToMix/1.15
        end
        sounds.TryPlay(sounds.click)
    else
        sounds.TryPlay(sounds.error)
    end
end

local function DrawMixtureScreen()
    if(not inMixingMode) then
        for i = 1, #mixBtns, 1 do
            DrawMixtureButtons(i)
        end

        -- draws adjustment buttons
        love.graphics.rectangle("fill", love.graphics.getWidth()/2 - 100, 400, 25,25)
        love.graphics.rectangle("fill", love.graphics.getWidth()/2 + 100 - 25, 400, 25,25)
        love.graphics.rectangle("fill", mixConfirmBtn.x, mixConfirmBtn.y, mixConfirmBtn.width, mixConfirmBtn.height)
        love.graphics.setColor(0,0,0)
        if(currentObj ~= nil) then
            love.graphics.setColor(1,1,1)
            love.graphics.printf(currentObj:Equation(mixAmt), 0, mixConfirmBtn.y - 25, love.graphics.getWidth(), "center")
            love.graphics.setColor(0,0,0)
            love.graphics.printf("Synthesize", 0, mixConfirmBtn.y, love.graphics.getWidth(), "center")
        end
    else
        love.graphics.setColor(255,255,255)
        love.graphics.rectangle("fill", love.graphics.getWidth()/2 - 51, 400, 102, 27)
        love.graphics.setColor(0,0,0)
        love.graphics.rectangle("fill", love.graphics.getWidth()/2 - 50, 401, mixingTimeProgressBar, 25)
        love.graphics.setColor(255,255,255)
        love.graphics.printf("Mixing...", 0, 400, love.graphics.getWidth(), "center")
    end
end

local function DrawSpecialtyBtns()
    love.graphics.rectangle("fill", love.graphics.getWidth()/2 - 75, 400, 25,25)
    love.graphics.rectangle("fill", love.graphics.getWidth()/2 + 75, 400, 25,25)
    love.graphics.printf("Dispose", 0, 400, love.graphics.getWidth(), "center")
end

local function RandomChemical()
    local rand = math.random(totalGasPercent)
    if(rand < gasPercentages["Oxygen"]) then
        fluidsManager.tanks.oxygen:AddVolume(perCollectGasAmt)
    elseif(rand >= gasPercentages["Oxygen"] and rand < gasPercentages["Oxygen"] + gasPercentages["Nitrogen"]) then
        fluidsManager.tanks.nitrogen:AddVolume(perCollectGasAmt)
    else
        fluidsManager.tanks.hydrogen:AddVolume(perCollectGasAmt)
    end
end

local function NextScreen()
    currentScreen = screens[screens[currentScreen] + 1]
end

int.Reset = function()
    mixAmt = 1
    speed = 1
    currentScreen = "Movement"
    displayBtn = movementButtons["display"]
    adjBtn = movementButtons["adjustment"]
    timeToMix = default_timeToMix
    mixingTimer = createTimer(.1, false)
    inMixingMode = false

    mixSelected = false

    currentObj = nil

    autoGasTimer = createTimer(1, false)
    autoGasRate = 0
    perCollectGasAmt = 1

    gasPercentages["Oxygen"] = 75
    gasPercentages["Nitrogen"] = 20
    gasPercentages["Hydrogen"] = 5
    totalGasPercent = 101
end

int.ImproveFilter = function(index)
    if(index == 0) then
        gasPercentages["Hydrogen"] = gasPercentages["Hydrogen"] + 1
    else
        gasPercentages["Nitrogen"] = gasPercentages["Nitrogen"] + 1
    end
    totalGasPercent = totalGasPercent + 1
end

int.ImproveGasRate = function()
    perCollectGasAmt = perCollectGasAmt + 1
end

int.ImproveMixingSpeed = function()
    timeToMix = timeToMix * 0.95
end

int.ImproveAutoCollect = function()
    autoGasRate = autoGasRate + 1
end

int.Update = function(dt)
    autoGasTimer:update(dt)
    if(autoGasTimer:isFinished()) then
        for i = 1, autoGasRate, 1 do
            RandomChemical()
        end
        autoGasTimer:reset()
    end
    if(inMixingMode) then
        mixingTimer:update(dt)
        if(mixingTimer:isFinished()) then
            if(mixingTimeProgressBar < 100) then
                mixingTimeProgressBar = mixingTimeProgressBar + 100/timeToMix * 0.1
                mixingTimer:reset()
            else
                inMixingMode = false    
                mixingTimeProgressBar = 0
                currentObj:Create(mixAmt)
                fluidsManager.tanks.energy:AdjustUsage(-1)
                sounds.mixing:stop()
                sounds.TryPlay(sounds.mixingDone)
            end       
        end
    end
end

int.OnClick = function(x,y,button)
    if(currentScreen == "Movement") then
        if(IsMouseOver(displayBtn.x - adjBtn.offset, displayBtn.y, adjBtn.size, adjBtn.size, x, y, button) and not suit.OnLifeSupport()) then
            movement.AdjustMovementSpeed(-1, true)
        end
        if(IsMouseOver(displayBtn.x + displayBtn.width + adjBtn.offset - adjBtn.size, displayBtn.y, adjBtn.size, adjBtn.size, x, y, button) and not suit.OnLifeSupport()) then
            movement.AdjustMovementSpeed(1, true)
        end
    elseif(currentScreen == "Collection") then
        if(IsMouseOver(collectZoneX, collectZoneY, collectZoneWidth, collectZoneHeight, x, y,button)) then
            sounds.TryPlay(sounds.collect)
            for i = 1, currency.ManualCollectAmt(), 1 do
                RandomChemical()
            end
        elseif(IsMouseOver(collectZoneX, collectZoneY + collectZoneHeight, collectZoneWidth, collectZoneHeight,x,y, button)) then
            sounds.TryPlay(sounds.collect)
            for i = 1, currency.ManualCollectAmt(), 1 do
                currency.CollectUranium()
            end
            
        end
    elseif(currentScreen == "Mixing" and not inMixingMode) then
        for i = 1, #mixBtns, 1 do
            local table = mixBtns[i]
            if(IsMouseOver(table.x, table.y, mixBtnOrigin.size, mixBtnOrigin.size, x,y,button)) then
                currentObj = table.obj
                sounds.TryPlay(sounds.click)
            end
        end
        if(IsMouseOver(mixConfirmBtn.x,mixConfirmBtn.y,mixConfirmBtn.width,mixConfirmBtn.height,x,y,button) and currentObj ~= nil) then
            if(currentObj:HasEnoughToCreate(mixAmt)) then
                fluidsManager.tanks.energy:AdjustUsage(1)
                inMixingMode = true
                mixingTimer:continue()
                sounds.TryPlay(sounds.click)
                sounds.mixing:play()
            else
                sounds.TryPlay(sounds.error)
            end
        end
        if(IsMouseOver(love.graphics.getWidth()/2 - 100, 400, 25, 25, x,y,button)) then
            AdjustMixAmt(-1)
        end
        if(IsMouseOver(love.graphics.getWidth()/2 + 100 - 25, 400, 25, 25, x,y,button)) then
            AdjustMixAmt(1)
            sounds.TryPlay(sounds.click)
        end
    end

    if(IsMouseOver(collectZoneX + collectZoneWidth/2, collectZoneY + 2 * collectZoneHeight, 100, 25, x, y, button)) then
        NextScreen()
        sounds.TryPlay(sounds.click)
    end
end

int.Draw = function()
    DrawScreenZone()
    if(currentScreen == "Movement") then
       DrawMovementButtons()
        sounds.mixing:setVolume(0)
    elseif(currentScreen == "Collection") then
        DrawCollectionZone(0)
        DrawCollectionZone(1)
        love.graphics.printf("Gather Chemicals", 0, collectZoneY + collectZoneHeight/2, love.graphics.getWidth(), "center")
        love.graphics.printf("Collect Ore", 0, collectZoneY + collectZoneHeight * 1.5, love.graphics.getWidth(), "center")
    elseif(currentScreen == "Mixing") then
        sounds.mixing:setVolume(1.0)
        DrawMixtureScreen()
    end
    DrawNextScreenButton()
end

return int