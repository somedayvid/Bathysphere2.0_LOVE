function love.load()
   -- math.randomseed(os.time())
end

function love.update(dt)
   -- gameStateManager.Update(dt)
end

function love.mousepressed(x, y, button, istouch)
   -- gameStateManager.OnClick(x,y,button)
end

function love.draw()
   -- gameStateManager.Draw()
   love.graphics.print("Hello world", 400, 300)
end