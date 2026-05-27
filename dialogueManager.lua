local dm = {}

local dialogue = require("dialogue")
local intro = require("intro")
local ending = require("ending")
local win = require("win")
local sounds = require("audioManager")
require("utilities.mouseHover")

local names = {
    ["Player"] = "",
    ["Child"] = ""
}

local currentDialog = intro
local lineIndex = 1

local introComplete = false

local continueLoop = true

local shouldWait = false

local continueBoxWidth = 100
local continueBoxHeight = 25
local continueBoxY = 450
local continueBoxX = love.graphics.getWidth()/2 - continueBoxWidth/2

dialogue.SetTable(currentDialog.ReturnTable())

local function DrawContinueBox()
    love.graphics.setColor(1,1,1)
    love.graphics.rectangle("line", continueBoxX, continueBoxY, continueBoxWidth, continueBoxHeight)
    love.graphics.printf("Continue", 0, continueBoxY + 5, love.graphics.getWidth(), "center")
end

local function DialogueIsDone()
    local temp = currentDialog.GetNames()
    if(temp["Child"] == "") then
        continueLoop = false
    else
        names["Player"] = temp["Player"]
        names["Child"] = temp["Child"]
    end

    if(not introComplete) then
        introComplete = true
    end
end

dm.KeyPressed = function(key)
    dialogue.KeyPressed(key)
end

dm.LoadEnding = function()
    currentDialog = ending
    dialogue.SetTable(currentDialog.ReturnTable())
end

dm.LoadWin = function() 
    currentDialog = win
    dialogue.SetTable(currentDialog.ReturnTable())
end

dm.DialogActive = function()
    if(currentDialog == nil) then
        return false
    else
        return true
    end
end

dm.ShouldGameLoop = function()
    return continueLoop
end

dm.ShouldWait = function()
    return ShouldWait
end

dm.Update = function(dt)
    if(currentDialog == nil) then
        shouldWait = false
        return
    end
    shouldWait = true

    dialogue.Update(dt)

    currentDialog.AssignName(names["Child"], names["Player"])
    local lineIndex = dialogue.ReturnLineIndex()
    dialogue.SetCanWrite(currentDialog.TimeForResponse(lineIndex))
    currentDialog.CheckForResponse(lineIndex, dialogue.ReturnCanWrite(), dialogue.ReturnInput())
end

dm.Continue = function(x,y,button)
    if(IsMouseOver(continueBoxX, continueBoxY, continueBoxWidth, continueBoxHeight, x, y, button) and dialogue.IsDialogueDone()) then
        currentDialog = nil
        dialogue.Reset()
        sounds.TryPlay(sounds.continue)
        return true
    end
end

dm.Draw = function()
    dialogue.Draw()
    if(dialogue.IsDialogueDone()) then
        DrawContinueBox()
        DialogueIsDone()
    end
end

return dm

