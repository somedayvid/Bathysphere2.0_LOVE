local lvlManager = {}
local createTimer = require("utilities.timer")
local fluidsManager = require("fluidsManager")
local sounds = require("audioManager")

local currentAtmosphere = 0
local lastAtmosphere = 610

local defaultRoomsOnFloor = 6
local roomsOnFloor = defaultRoomsOnFloor
local currentRoom = -1

local defaultTimerDuration = 5
local timerDuration = defaultTimerDuration
local updateDepthDuration = 1
local movementTimer = createTimer(timerDuration)
local updateDepthTimer = createTimer(updateDepthDuration)

local currentSpeed = 1
local previousSpeed = 1

local safeRoomPoint = 1
local previousPoint = 1

local gameWon = false

--adjust how often safe room are found
local function AdvanceRoom()
    currentRoom = currentRoom + 1
    if(currentRoom > roomsOnFloor) then
        currentAtmosphere = currentAtmosphere + 1
        fluidsManager.IncreasePressure()
        if(currentAtmosphere == safeRoomPoint) then
            currentRoom = 0
            safeRoomPoint = safeRoomPoint + previousPoint
            previousPoint = safeRoomPoint - previousPoint 
        else
            currentRoom = 1
        end
        if(currentAtmosphere + 1 > lastAtmosphere) then
            gameWon = true
        end
    end
end

lvlManager.GetGameWon = function()
    return gameWon
end

lvlManager.GetSpeed = function()
    return currentSpeed 
end

lvlManager.Reset = function()
    movementTimer = createTimer(defaultTimerDuration)
    currentAtmosphere = 0
    roomsOnFloor = defaultRoomsOnFloor
    currentSpeed = 1
    previousSpeed = 1
    safeRoomPoint = 1
    previousPoint = 1
    currentRoom = -1
end

lvlManager.AdjustMovementSpeed = function(amt, manual)
    local timerNum = 6
    if(manual) then
        if(currentSpeed + amt > 5) then
            currentSpeed = 5
            sounds.TryPlay(sounds.error)
        elseif(currentSpeed + amt < 1) then
            currentSpeed = 1
            sounds.TryPlay(sounds.error)
        else
            currentSpeed = currentSpeed + amt
            sounds.TryPlay(sounds.click)
            sounds.ChangeMainSpeed(amt)
        end
    else
        currentSpeed = currentSpeed + amt
    end

    timerDuration = timerNum - currentSpeed

    local timeLeft = movementTimer:timeLeft()
    movementTimer:changeDuration(timerDuration, timeLeft)

    previousSpeed = currentSpeed
end

lvlManager.GetCurrentRoom = function()
    return currentRoom
end

lvlManager.ExitSafeRoom = function()
    currentRoom = 1
end

lvlManager.GetCurrentAtmosphere = function()
    return currentAtmosphere
end

lvlManager.Update = function(dt)
    updateDepthTimer:update(dt)
    if(updateDepthTimer:isFinished()) then
       -- math.round(currentAtmosphere * 10 + currentRoom * )
    end
    movementTimer:update(dt)
    if(movementTimer:isFinished()) then
        movementTimer:reset()
        AdvanceRoom()
    end
end

lvlManager.GetDepth = function()
    return math.floor(currentAtmosphere * 10 + currentRoom * (10/roomsOnFloor))
end

lvlManager.Draw = function()
    love.graphics.setColor(255,255,255)
    love.graphics.printf("Current Depth: ".. lvlManager.GetDepth()  .."meters", love.graphics.getWidth()/3, 75, love.graphics.getWidth()/3, "center")
    --upgrade pressure to reflect height on floor
    love.graphics.printf("Current Pressure: "..currentAtmosphere * 14.7 .."psi", love.graphics.getWidth()/3, 100, love.graphics.getWidth()/3, "center")
    --love.graphics.print("Current Room: "..currentRoom, 650, 125)
end

return lvlManager