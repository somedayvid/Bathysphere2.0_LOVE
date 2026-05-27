local currency = {}

local uranium = 1000
local createTimer = require("utilities.timer")

local manualCollectAmt = 1

local autoCollectionTimer = createTimer(1, false)
local autoCollectAmt = 0

local survivorsBenefit = 0

currency.Reset = function()
    uranium = survivorsBenefit
    autoCollectAmt = 0
    manualCollectAmt = 1
    survivorsBenefit = 0
end

currency.Update = function(dt)
    autoCollectionTimer:update(dt)
    if(autoCollectionTimer:isFinished()) then
        autoCollectionTimer:reset()
        currency.CollectUranium(autoCollectAmt)
    end
end

currency.ImproveManualCollect = function()
    manualCollectAmt = manualCollectAmt + 1
end

currency.ImproveAutoCollect = function()
    autoCollectAmt = autoCollectAmt + 1
end

currency.Money = function()
    return uranium
end

currency.ManualCollectAmt = function()
    return manualCollectAmt
end

currency.IncreaseSurvivorsBenefit = function(amt)
    survivorsBenefit = survivorsBenefit + amt
end

currency.ReturnSurvivorsBenefit = function()
   return survivorsBenefit 
end

currency.CollectUranium = function(amt)
    if(amt) then
        uranium = uranium + amt
    else
        uranium = uranium + manualCollectAmt
    end
end

currency.SubtractMoney = function(amt)
    uranium = uranium - amt
end

currency.Draw = function()
    love.graphics.setColor(255,255,255)
    love.graphics.print("Currency:" .. uranium, 625,200)
end

return currency