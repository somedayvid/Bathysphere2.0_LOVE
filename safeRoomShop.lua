local shop = {}
local lvlm = require("levelManager")
local fluids = require("fluidsManager")
local money = require("currencyManager")
local nonTankUpgrades = require("nonTankUpgrades")
local dm = require("dialogueManager")
local sounds = require("audioManager")

local font = love.graphics.getFont()
local textHeight = font:getHeight()

local exitButtonY = 550
local exitText = "Return to Work"
local exitTextWidth = font:getWidth(exitText)

-- overloads(name, x, y,)
local upgradePos = {
    { name = "Oxygen Tank", obj = fluids.tanks.oxygen },
    { name = "Nitrogen Tank", obj = fluids.tanks.nitrogen },
    { name = "Hydrogen Tank", obj = fluids.tanks.hydrogen },
    { name = "Carbon Tank", obj = fluids.tanks.carbon },
    { name = "Air Tank", obj = fluids.tanks.air },
    { name = "Water Tank", obj = fluids.tanks.water },
    { name = "Nutrient Tank", obj = fluids.tanks.nutrient }
}

local buttonHeight = 15
local buttonWidth = 200

local tankPos = {
    x = 100,
    y = 50
}

local inheritanceUpgradePos = {
    x = love.graphics.getWidth()/2 - buttonWidth/2,
    y = 400,
}

local columnOffset = 25

local nonTankPosX = 550

local refillY = tankPos.y + columnOffset * #upgradePos + buttonHeight

local currentDescription = ""

local function DrawExitButton()
    love.graphics.setColor(255,255,255)
    love.graphics.rectangle("fill", love.graphics.getWidth()/2 - exitTextWidth/2, exitButtonY, exitTextWidth, textHeight)
    love.graphics.setColor(0,0,0)
    love.graphics.printf(exitText, 0, exitButtonY, love.graphics.getWidth(), "center")    
end

local function DrawUpgradeButton(x,y,width,height,table,level,cost,i)
    if(i == nil) then
        i = 0
    end        

    local yPos = y + i * columnOffset
    love.graphics.setColor(255,255,255)
    if(level ~= nil) then
        love.graphics.print(level, x - 30, yPos)
    end
    if(money.Money() < cost or cost == 0) then
        love.graphics.setColor(love.math.colorFromBytes(85,85,85))
    end
    love.graphics.rectangle("fill", x, yPos, width, height)
    love.graphics.setColor(0,0,0)
    love.graphics.print(table.name, x, yPos)
    love.graphics.setColor(255,255,255)
    love.graphics.print(cost, x + width, yPos)
end

local function DrawTankUpgrades()
     for i = 1, #upgradePos, 1 do
        local color = 1
        local table = upgradePos[i]
        DrawUpgradeButton(tankPos.x, tankPos.y, buttonWidth, buttonHeight, table, table.obj:GetLevel(), table.obj:GetUpgradeCost(), i)
    end
end

local function DrawNonTankUpgrades(index)
    for i = 1, #nonTankUpgrades.GetList(), 1 do
        local table = nonTankUpgrades.GetEntry(i)
        DrawUpgradeButton(nonTankPosX, tankPos.y, buttonWidth, buttonHeight, table,table.level, table.cost, i)
    end
end

local function DrawUniqueUpgrade()
    local upgrade = nonTankUpgrades.GetInheritance()
    if(dm.ShouldGameLoop()) then
        DrawUpgradeButton(inheritanceUpgradePos.x, inheritanceUpgradePos.y, buttonWidth, buttonHeight, upgrade, upgrade.level, upgrade.cost, nil)
    else
        love.graphics.setColor(love.math.colorFromBytes(85,85,85))
        love.graphics.rectangle("fill", inheritanceUpgradePos.x, inheritanceUpgradePos.y, buttonWidth, buttonHeight)
        love.graphics.setColor(1,1,1)
        love.graphics.printf("Unavailable", 0, inheritanceUpgradePos.y, love.graphics.getWidth(), "center")
    end
end

local function UniqueOnClick(x,y,button)
    if(dm.ShouldGameLoop()) then
        if(IsMouseOver(inheritanceUpgradePos.x, inheritanceUpgradePos.y, buttonWidth, buttonHeight, x, y, button)) then
            nonTankUpgrades.InheritanceUpgrade()
        end
    end
end

local function DrawRefills()
    for i = 1, #nonTankUpgrades.GetRefills(), 1 do
        local table = nonTankUpgrades.GetRefills()[i]
        local cost = table.obj:GetMaxVolume() - table.obj:GetVolume()
        cost = math.floor(cost)
        table.cost = cost * math.floor(lvlm.GetCurrentAtmosphere()/10)
        DrawUpgradeButton(tankPos.x, refillY, buttonWidth, buttonHeight, table,nil, table.cost, i)
    end
end

local function RefillsOnClick(x,y,button)
    for i = 1, #nonTankUpgrades.GetRefills(), 1 do
        if(IsMouseOver(tankPos.x, refillY + i * columnOffset, buttonWidth,buttonHeight,x,y,button)) then
            nonTankUpgrades.Refill(i)
        end
    end
end

local function NonTankOnClick(x,y,button) 
    for i = 1, #nonTankUpgrades.GetList(), 1 do
        local yPos = tankPos.y + i * columnOffset
        if(IsMouseOver(nonTankPosX,yPos,buttonWidth,buttonHeight,x,y,button)) then
            nonTankUpgrades.Upgrade(i)
        end
    end
end

local function DrawLabels()
    love.graphics.setColor(1,1,1)
    love.graphics.printf("Currency: " .. money.Money(), 0, 50, love.graphics.getWidth(), "center")
end

local function TankOnClick(x,y,button)
    for i = 1, #upgradePos, 1 do
        local yPos = tankPos.y + i * columnOffset
        local table = upgradePos[i]
        if(IsMouseOver(tankPos.x, yPos, buttonWidth, buttonHeight, x, y, button)) then
            local costToUpgrade = table.obj:GetUpgradeCost()
            if(money.Money() >= costToUpgrade) then
                money.SubtractMoney(costToUpgrade)
                table.obj:Level()
                sounds.TryPlay(sounds.click)
            else
                sounds.TryPlay(sounds.error)
            end
        end
    end
end

local function AdditionalInfoHover(string)
    love.graphics.setColor(1,1,1,1)
    love.graphics.printf(currentDescription, 0, 450, love.graphics.getWidth(), "center")
end

local function ChangeHoverInformation()
    local x, y = love.mouse.getPosition()
    if(x < love.graphics.getWidth()/2) then
        for i = 1, #upgradePos, 1 do
            if(IsMouseHover(tankPos.x, tankPos.y + i * columnOffset, buttonWidth, buttonHeight, x, y)) then
                currentDescription = "Increases the capacity of the " .. upgradePos[i].name .. " by 10 liters"
            end
        end
    else
        for i = 1, #nonTankUpgrades.GetList(), 1 do
            if(IsMouseHover(nonTankPosX, tankPos.y + i * columnOffset, buttonWidth, buttonHeight, x, y)) then
                local table = nonTankUpgrades.GetEntry(i)
                currentDescription = table.description
            end
        end
    end

    if(dm.ShouldGameLoop()) then
        if(IsMouseHover(inheritanceUpgradePos.x, inheritanceUpgradePos.y, buttonWidth, buttonHeight, x, y)) then
            currentDescription = nonTankUpgrades.GetInheritance().description
        end
    end

    for i = 1, #nonTankUpgrades.GetRefills(), 1 do
        if(IsMouseHover(tankPos.x, refillY + i * columnOffset , buttonWidth,buttonHeight,x,y)) then
            currentDescription = nonTankUpgrades.GetRefills()[i].description
        end
    end
end

shop.Update = function(dt)
    ChangeHoverInformation()
end

shop.OnClick = function(mouseX, mouseY,button)
    TankOnClick(mouseX,mouseY,button)
    NonTankOnClick(mouseX,mouseY,button)
    UniqueOnClick(mouseX,mouseY,button)
    RefillsOnClick(mouseX, mouseY, button)
end

shop.ExitShop = function(mouseX, mouseY,button)
      if(IsMouseOver(love.graphics.getWidth()/2 - exitTextWidth/2, exitButtonY, exitTextWidth, textHeight,mouseX,mouseY,button)) then
        sounds.TryPlay(sounds.continue)
        return true
    end
end

shop.Draw = function()
    DrawNonTankUpgrades()
    DrawUniqueUpgrade()
    DrawRefills()
    DrawTankUpgrades()
    DrawLabels()
    DrawExitButton()
    AdditionalInfoHover()
end

return shop