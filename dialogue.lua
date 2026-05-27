local dialogue = {}

local createTimer = require("utilities.timer")
local sounds = require("audioManager")
local perLetterTimer = createTimer(0.01, false)

local utf8 = require("utf8")

local text = ""
local charIndex = 1

local input = ""

local dialogueTb = nil
local lineIndex = 1

local canWrite = false
local lineCompleted = false

local dialogueCompleted = false

function love.textinput(t)
    if(canWrite and #input <= 45) then
        input = input .. t
        sounds.TryPlay(sounds.typing)
    end
end

dialogue.KeyPressed = function(key)
    if(dialogueTb == nil) then
        return
    end
    if (canWrite and key == "backspace") then
        local byteoffset = utf8.offset(input, -1)

        sounds.TryPlay(sounds.typing)

        if byteoffset then
            input = string.sub(input, 1, byteoffset - 1)
        end
    elseif(key == "return") then
        if(not lineCompleted) then 
            text = dialogueTb[lineIndex]
            lineCompleted = true
        else
            if(lineIndex + 1 > #dialogueTb) then
                dialogueCompleted = true
            else
                lineIndex = lineIndex + 1
                lineCompleted = false
                text = ""
                input = ""
            end
        end
    end
end

local function PrintLine()
    if(text ~= dialogueTb[lineIndex]) then
        if(perLetterTimer:isFinished()) then
            sounds.TryPlay(sounds.dialogue)
            perLetterTimer:reset()
            text = text..dialogueTb[lineIndex]:sub(charIndex, charIndex)
            charIndex = charIndex + 1
        end
    else
        lineCompleted = true
        charIndex = 0
    end
end

dialogue.ReturnLineIndex = function()
    return lineIndex
end

dialogue.IsDialogueDone = function()
    return dialogueCompleted
end

dialogue.Reset = function()
    dialogueCompleted = false
    lineIndex = 1
    dialogueTb = nil
    text = ""
end

dialogue.ReturnInput = function()
    return input
end

dialogue.SetCanWrite = function(bool)
    canWrite = bool
end

dialogue.ReturnCanWrite = function()
    return canWrite
end

dialogue.SetTable = function(table)
    dialogueTb = table
end

dialogue.Update = function(dt)
    if(dialogueTb ~= nil and not dialogueCompleted) then
        perLetterTimer:update(dt)
        PrintLine()
        if(text == dialogueTb[lineIndex] and lineIndex + 1 > #dialogueTb) then
            dialogueCompleted = true
        end
    end
end

dialogue.Draw = function()
    love.graphics.setColor(255,255,255)
    love.graphics.printf(text, love.graphics.getWidth()/4, 400, love.graphics.getWidth()/2, "center")
    love.graphics.printf(input, 0, 450, love.graphics.getWidth(), "center")

    if(lineCompleted and lineIndex + 1 < #dialogueTb) then
        if(canWrite) then
            love.graphics.line(love.graphics.getWidth()/4,470, love.graphics.getWidth()/4 + love.graphics.getWidth()/2, 470)
        end
        --love.graphics.line()
        love.graphics.push()
        love.graphics.translate(love.graphics.getWidth()/2, love.graphics.getHeight()/2)
        love.graphics.rotate(1.5707963268)
	    love.graphics.translate(-love.graphics.getWidth()/2, -love.graphics.getHeight()/2)
        love.graphics.translate(315,75)
        love.graphics.line(212.5, 12.5, 212.5, -12.5, 195.5, -12.5)
        love.graphics.polygon("fill", 200, 5, 212.5, 12.5, 225, 5)
        love.graphics.pop()
    end
end

return dialogue