require("utilities.mouseHover")
local fluidsManager = require("fluidsManager")
local lvlManager = require("levelManager")
local shop = require("safeRoomShop")
local intro = require("intro")
local utf8 = require("utf8")
local gameStateManager = require("gameStateManager")
local audio = require("audioManager")

function love.load()
   math.randomseed(os.time())
end

function love.update(dt)
   gameStateManager.Update(dt)
end

function love.mousepressed(x, y, button, istouch)
   gameStateManager.OnClick(x,y,button)
end

function love.draw()
   gameStateManager.Draw()
end