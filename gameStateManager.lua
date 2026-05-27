local gameStateManager = {
    "Intro",
    "Settings",
    "Tutorial",
    "Shop",
    "Gameplay",
    "Dead",
    "Restart",
    "Won",
    "EndCredit"
}

local requireIntro = true

require("utilities.mouseHover")
local fluidsManager = require("fluidsManager")
local lvlManager = require("levelManager")
local shop = require("safeRoomShop")
local intro = require("intro")
local currency = require("currencyManager")
local suitScreen = require("suitInterfaceManager")
local intro = require("intro")
local suitVitals = require("suitStateDisplay")
local vitals = require("vitals")
local dm = require("dialogueManager")
local deadState = require("deadState")
local endCredit = require("endCredit")
local tutorial = require("tutorial")
local sounds = require("audioManager")

local previousState = ""

current = "Intro"

local alrdyWon = false

local function ResetGame()
    fluidsManager.Reset()
    lvlManager.Reset()
    suitScreen.Reset()
    currency.Reset()
end

local function fsm()
    if(not alrdyWon and lvlManager.GetGameWon()) then
        dm.LoadWin()
        alrdyWon = true
        current = "Won"
    else
        if(current ~= "Shop" and lvlManager.GetCurrentRoom() == 0) then
            current = "Shop"
            sounds.dns:play()
        elseif(current ~= "Dead" and vitals.GetDead()) then
            sounds.dns:play()
            sounds.main:stop()
            sounds.emergency:stop()
            current = "Dead"
            vitals.Reset()
        end
    end
end

local function updateFSM(dt)
    if(current == "Intro") then
        dm.Update(dt)
        sounds.dns:play()
    elseif(current == "Settings") then
        sounds.dns:play()
    elseif(current == "Gameplay") then
        sounds.dns:stop()
        sounds.main:play()
        vitals.ResetDeath() 
        fluidsManager.Update(dt)
        lvlManager.Update(dt)
        suitScreen.Update(dt)
        currency.Update(dt)
        suitVitals.Update(dt)
        vitals.Update(dt)
    elseif(current == "Shop") then
        shop.Update(dt)
        sounds.main:stop()
        sounds.dns:play()
    elseif(current == "Restart") then
        dm.Update(dt)
        sounds.main:stop()
        sounds.emergency:stop()
        sounds.dns:play()
    elseif(current == "Won") then
        dm.Update(dt)
        sounds.main:stop()
        sounds.dns:play()
    end
end

function love.keypressed(key)
    if(key == "escape") then
        if(current == "Settings") then
            current = previousState
        else
            previousState = current
            current = "Settings"
        end 
    elseif(current == "Intro" or current == "Restart" or current == "Won") then
        dm.KeyPressed(key)
    else
        
    end
end

gameStateManager.ToTutorial = function()
    current = "Tutorial"
end

gameStateManager.Update = function(dt)
    updateFSM(dt)
    fsm()
    --print(love.timer.getFPS())
end

gameStateManager.OnClick = function(x,y,button) 
    if(current == "Intro" and dm.Continue(x,y,button)) then
        requireIntro = false
        current = "Tutorial"
    elseif(current == "Settings") then
        sounds.OnClick(x,y,button)
    elseif(current == "Tutorial") then
        if(tutorial.OnClick(x,y,button)) then
            current = "Gameplay"
            lvlManager.currentRoom = 1
        end
    elseif(current == "Gameplay") then
        suitScreen.OnClick(x,y,button)
    elseif(current == "Shop") then
        shop.OnClick(x,y,button)
        if(shop.ExitShop(x,y,button)) then
            lvlManager.ExitSafeRoom()
            current = "Gameplay"
        end
    elseif(current == "Dead") then
        if(deadState.Return(x,y,button)) then
            if(dm.ShouldGameLoop()) then
                current = "Restart"
                dm.LoadEnding()
            else
                current = "EndCredit"
            end
        end
    elseif(current == "Restart") then
        if(dm.Continue(x,y,button)) then
            ResetGame()
            current = "Gameplay"
        end
    elseif(current == "Won") then
        if(dm.Continue(x,y,button)) then
            current = "EndCredit"
        end
    end
end

gameStateManager.Draw = function()
    if(current == "Intro") then
        dm.Draw()
    elseif(current == "Settings") then
        sounds.Draw()
    elseif(current == "Tutorial") then
        tutorial.Draw()
    elseif(current == "Gameplay") then
        fluidsManager.Draw()
        lvlManager.Draw()
        suitScreen.Draw()
        currency.Draw()
        suitVitals.Draw()
    elseif(current == "Shop") then
        shop.Draw()
    elseif(current == "Dead") then
        deadState.Draw()
    elseif(current == "Restart" or current == "Won") then
        dm.Draw()
    elseif(current == "EndCredit") then
        endCredit.Draw()
    end
end

return gameStateManager