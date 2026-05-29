require("utilities.color")
require("utilities.buttons")
require("utilities.mouseHover")
local b = require("numbersBank")
local TODO = require("TODO")

local buttonsList = {}

function love.load()
   -- math.randomseed(os.time())
   TODO.Load()
   local thjing = CreateButton(100,100,100,200,"hi","center","Red","White", "line", function() print("Hi!!!!") end)
   table.insert(buttonsList,thjing)
   thjing:Draw()
end

function love.update(dt)
   -- gameStateManager.Update(dt)
end

function love.mousepressed(x, y, button, istouch)
   -- gameStateManager.OnClick(x,y,button)
end

function love.draw()
   -- gameStateManager.Draw()
   for i = 1, #buttonsList, 1 do
      buttonsList[i]:Draw()
   end
end