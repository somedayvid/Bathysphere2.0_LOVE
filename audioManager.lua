local sounds = {}
sounds.click = love.audio.newSource("sounds/Click.mp3", "static")
sounds.error = love.audio.newSource("sounds/Error.mp3", "static")
sounds.mixing = love.audio.newSource("sounds/Mixing.mp3", "static")
sounds.mixingDone = love.audio.newSource("sounds/MixComplete.mp3", "static")
sounds.collect = love.audio.newSource("sounds/OnCollect.mp3", "static")
sounds.emergency = love.audio.newSource("sounds/Emergency.mp3", "stream")
sounds.dialogue = love.audio.newSource("sounds/Dialogue.mp3", "static")
sounds.typing = love.audio.newSource("sounds/Typing.mp3", "static")
sounds.continue = love.audio.newSource("sounds/Continue.mp3", "static")
sounds.main1 = love.audio.newSource("sounds/Main1.mp3", "stream")
sounds.main2 = love.audio.newSource("sounds/Main2.mp3", "stream")
sounds.main3 = love.audio.newSource("sounds/Main3.mp3", "stream")
sounds.main4 = love.audio.newSource("sounds/Main4.mp3", "stream")
sounds.main5 = love.audio.newSource("sounds/Main5.mp3", "stream")
sounds.dns = love.audio.newSource("sounds/DialogueNSettings.mp3", "stream")

sounds.main = sounds.main1
local mainIndex = 1

local musicSet = {
    sounds.main1,
    sounds.main2,
    sounds.main3,
    sounds.main4,
    sounds.main5,
    sounds.dns
}

local sfxSet = {
    sounds.click,
    sounds.error,
    sounds.mixing,
    sounds.mixingDone,
    sounds.collect,
    sounds.emergency,
    sounds.dialogue,
    sounds.typing,
    sounds.continue
}

local default_sfxVolume = 5
local default_musicVolume = 5

local sfxVolume = default_sfxVolume
local musicVolume = default_musicVolume
local maxVolumes = 10

local size = love.graphics.getWidth()/3/maxVolumes
local volumeBarOffset = size + size/maxVolumes

local topY = love.graphics.getHeight()/3
local leftX = love.graphics.getWidth()/3 - volumeBarOffset
local rightX = love.graphics.getWidth()/3 * 2 + volumeBarOffset
local bottomY = love.graphics.getHeight()/3 * 2


sounds.click:setVolume(.5)
sounds.dialogue:setVolume(.5)
sounds.typing:setVolume(.5)
sounds.mixing:setLooping(true)
sounds.emergency:setLooping(true)
sounds.dns:setLooping(true)

for i = 1, #musicSet, 1 do
    musicSet[i]:setLooping(true)
end

sounds.TryPlay = function(sound)
    local clone = sound:clone()
    clone:play()
end

local function soundbar(volumeLevel, yPos) 
    for i = 1, maxVolumes, 1 do
        if(i <= volumeLevel) then
            love.graphics.setColor(1,0,0)
            love.graphics.rectangle("fill", leftX + volumeBarOffset * i, yPos, size,size)
        end
        love.graphics.setColor(1,1,1)
        love.graphics.rectangle("line", leftX + volumeBarOffset * i, yPos, size,size)
    end
end

local function ChangeVolume(volumeLevel,direction, isMusic)
    local temp = volumeLevel + direction
    if(temp <= 10 and temp >= 0) then
        volumeLevel = temp
        if(isMusic) then
            for i = 1, #musicSet, 1 do
                musicSet[i]:setVolume(volumeLevel/10)
            end
        else
            for i = 1, #sfxSet, 1 do
                sfxSet[i]:setVolume(volumeLevel/10)
            end
        end
        sounds.TryPlay(sounds.click)
        return volumeLevel
    else
        sounds.TryPlay(sounds.error)
        return volumeLevel
    end
end

sounds.ChangeMainSpeed = function(direction)
    sounds.main:stop()
    if(mainIndex + direction <= 5 and mainIndex + direction > 0) then
        mainIndex = mainIndex + direction
        sounds.main = musicSet[mainIndex]
    end
    sounds.main:play()
end

sounds.OnClick = function(x,y,button)
    if(IsMouseOver(leftX, topY,size,size,x,y,button)) then
        sfxVolume = ChangeVolume(sfxVolume, -1, false)
    elseif(IsMouseOver(rightX, topY,size,size,x,y,button)) then
        sfxVolume = ChangeVolume(sfxVolume, 1, false)
    elseif(IsMouseOver(leftX, bottomY,size,size,x,y,button)) then
        musicVolume = ChangeVolume(musicVolume, -1, true)
    elseif(IsMouseOver(rightX, bottomY,size,size,x,y,button)) then
        musicVolume = ChangeVolume(musicVolume, 1, true)
    end
end

sounds.Draw = function()
    love.graphics.printf("Sound Effect Volume", 0, topY - 20, love.graphics.getWidth(), "center")
    love.graphics.printf("Music Volume", 0, bottomY - 20, love.graphics.getWidth(), "center")
    love.graphics.printf("ESC to go back", 0, bottomY + 150, love.graphics.getWidth(), "center")
    love.graphics.setColor(1,1,1)
    love.graphics.rectangle("line", leftX, topY, size,size)
    love.graphics.rectangle("line", rightX, topY, size, size)
    love.graphics.rectangle("line", leftX, bottomY, size, size)
    love.graphics.rectangle("line", rightX, bottomY, size, size)
    soundbar(sfxVolume,topY)
    soundbar(musicVolume, bottomY)
end

return sounds