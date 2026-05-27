local button = {}

require("utilities.mouseHover")

local x = 25
local y = 400
local width = 25
local height = 75
local col = 255

local xTranslate = 0
local mainScreen = true

function DrawButton()
    love.graphics.setColor(col,255,255)
    love.graphics.rectangle("line", x, y, width, height)
end

button.OnClick = function(mouseX,mouseY, button)
    if(IsMouseOver(x,y,width,height,mouseX,mouseY,button)) then
        if(mainScreen) then
            xTranslate = love.graphics.getWidth()
            mainScreen = false
            x = 700
        else
            xTranslate = 0
            mainScreen = true
            x =25
        end
    end
end

button.Draw = function()
    DrawButton()
    love.graphics.translate(xTranslate,0)
end

return button