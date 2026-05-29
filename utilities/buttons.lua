--@param x number
--@return Reference to created button
function CreateButton(x, y, width, height, label, align, tColor, outline, fill, method)
    local Button = {
        x = x or 0,
        y = y or 0,
        width = width or 100,
        height = height or 100,
        label = label or "Not Labeled",
        align = align or 0,
        tColor = tColor or "White",
        outline = outline or "White",
        fill = fill or "line",
        method = method or function() print("Nothing attahed yet!") end
    }

    function Button:Draw()
        love.graphics.push()
        if(self.fill ~= "line") then
            Color(self.fill)
            love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
        end

        Color(self.outline)
        love.graphics.rectangle("line", self.x, self.y, self.width, self.height)

        Color(self.tColor)
        love.graphics.print(self.label, self.x, self.y)
        Button:Do()
        love.graphics.pop()
    end

    function Button:Do()
        -- if(IsMousePress(self.x,self.y,self.width,self.height,))
        self.method()
    end

    return Button
end

return CreateButton