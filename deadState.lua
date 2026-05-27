local dead = {}

local currency = require("currencyManager")
local level = require("levelManager")
local dm = require("dialogueManager")
require("utilities.mouseHover")

local wrapLimitX = love.graphics.getWidth()

local continueDialogue = {
    ["ExcessCurrencyString"] = "As per the deceased's contract all excess money is reclaimed by Bathysphere. The reclaimed sum is to the amount of $",
    ["DepthString1"] = "In the case of complete bathosuit energy depletion, extreme pressure may severely damage the deceased's body. The deceased's body was retrieved at a depth of ",
    ["DepthString2"] = " meters. What you have received is what remains of the deceased.",
    ["InheritanceString"] = "The amount left to the survived is to the amount of "
}

local noContinueDialogue = {
    ["1"] = "As was understood by the deceased, with no named survivors all previously owned assets, and assets acquired while under employment of Bathysphere (in the amount of: ",
    ["2"] = ") is now the property of Bathysphere with the exception of the body, which was retrieved at a depth of ",
    ["3"] = " meters and was properly disposed of."
}
local continueBoxHeight = 25
local continueBoxWidth = 100
local continueBoxX = love.graphics.getWidth()/2 - continueBoxWidth/2
local continueBoxY = 350

dead.Return = function(mouseX, mouseY, button)
    if(IsMouseOver(continueBoxX, continueBoxY, continueBoxWidth, continueBoxHeight, mouseX, mouseY, button)) then
        return true
    end
end

dead.Draw = function()
    love.graphics.setColor(1,0,0)
    if(dm.ShouldGameLoop()) then
        love.graphics.printf(continueDialogue["ExcessCurrencyString"] .. currency.Money(), 0, 100, wrapLimitX, "center") 
        love.graphics.printf(continueDialogue["DepthString1"] .. level.GetDepth() .. continueDialogue["DepthString2"], 0, 200, wrapLimitX, "center")
        love.graphics.printf(continueDialogue["InheritanceString"] .. currency.ReturnSurvivorsBenefit(), 0, 300, wrapLimitX, "center")
    else
        love.graphics.printf(noContinueDialogue["1"] .. currency.Money() .. noContinueDialogue["2"] .. level.GetDepth() .. noContinueDialogue["3"], 0, 200, wrapLimitX, "center")
    end
    love.graphics.rectangle("fill", continueBoxX, continueBoxY, continueBoxWidth, continueBoxHeight)
    love.graphics.setColor(0,0,0)
    love.graphics.printf("Return", 0, continueBoxY, love.graphics.getWidth(), "center")
end

return dead