local endCredit = {}

endCredit.Draw = function()
    love.graphics.setColor(1,1,1)
    love.graphics.printf("Thanks for playing!", 0, love.graphics.getHeight()/2, love.graphics.getWidth(), "center")
    love.graphics.printf("Created by somedayvid", 0, love.graphics.getHeight()/2 + 25, love.graphics.getWidth(), "center")
end

return endCredit