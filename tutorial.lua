local tutorial = {}
require("utilities.mouseHover")

local leftMargin = 50
local y = love.graphics.getHeight()/5
local textYOffset = love.graphics.getHeight()/4

local continueBtnWidth = 100
local continueBtnHeight = 25
local continueBtnX = love.graphics.getWidth()/2 - continueBtnWidth/2
local continueBtnY = y + textYOffset * 2.5
local xLimit = love.graphics.getWidth() - leftMargin * 2

tutorial.OnClick = function (x,y,button)
    if(IsMouseHover(continueBtnX,continueBtnY, continueBtnWidth, continueBtnHeight, x, y, button)) then
        return true
    else 
        return false
    end
end

tutorial.Draw = function()
    love.graphics.setColor(1,1,1)
    love.graphics.printf("From here on out you will have to collect resources to synthesize for your journey into the depths.", leftMargin, y, xLimit, "center")
    love.graphics.printf("Collect rare ore for bathosphere, for which they will compensate you with currency to afford upgrades at the company store at certain deep water transportation locks.", leftMargin, y + textYOffset, xLimit, "center")
    love.graphics.printf("Deeper depths mean a greater dependence on oxygen. Moving faster will drain resources required for life faster. Energy usage is consistent.", leftMargin, y + textYOffset * 2, xLimit, "center")

    love.graphics.rectangle("line", continueBtnX, continueBtnY, continueBtnWidth, continueBtnHeight)
    love.graphics.printf("Begin", 0, continueBtnY, love.graphics.getWidth(), "center")
end

return tutorial