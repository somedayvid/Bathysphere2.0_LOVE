function CreateTank(x, y, width, height, volume, maxVolume, label, level, timer, defaultCost)
    local tank = {x = x or 0,
        y = y, 
        width = width,
        height = height,
        volume = volume,
        newVolume = volume,
        maxVolume = maxVolume,
        label = label, 
        level = level or 0,
        costToUpgrade = defaultCost or 250,
        defaultMaxVolume = maxVolume,
        defaultStartingVolume = volume,
        timer = timer
    }
    
    function tank:DrawTank()
        --tank 
        love.graphics.setColor(255,0,0)
        love.graphics.rectangle("fill", self.x, self.y, self.width + 2, self.height + 2)
        --resource inside tank
        love.graphics.setColor(255,255,255)
        love.graphics.rectangle("fill", self.x + 1, self.y, self.volume/self.maxVolume * self.width, self.height)
        --volume markers
        love.graphics.setColor(0,0,0)
        local markerOffset = self.maxVolume/10
        for i = 1, markerOffset, 1 do
            love.graphics.rectangle("fill", self.x + self.width/(markerOffset) * i, self.y + self.height - self.height/4, 3, self.height/4)
        end
    end 

    function tank:Label()
        love.graphics.setColor(0,0,0)
        love.graphics.print(self.label, self.x, self.y)
    end

    function tank:GetVolume()
        return self.newVolume
    end

    function tank:GetMaxVolume()
        return self.maxVolume
    end

    function tank:AddVolume(toAdd)
        if (self.newVolume + toAdd >= self.maxVolume) then
            self.newVolume = self.maxVolume
        else
            self.newVolume = self.volume + toAdd
        end
    end

    function tank:SubtractVolume(toSubtract)
        if(self.newVolume - toSubtract >= 0) then
            self.newVolume = self.newVolume - toSubtract
            return true
        else
            self.newVolume = 0
            return false
        end
    end

    function tank:HasEnoughVolume(requiredAmt)
        if(self.volume - requiredAmt < 0) then
            return false
        else
            return true
        end
    end

    function tank:GetUpgradeCost()
        return self.costToUpgrade
    end

    function tank:Level()
        self.maxVolume = self.maxVolume + 10
        self.costToUpgrade = self.costToUpgrade * 1.15
        self.costToUpgrade = math.floor(self.costToUpgrade)
    end

    function tank:GetLevel()
        return level
    end

    function tank:ReturnSelf()
        return self
    end

    function tank:Draw()
        if(level == 0) then
            return
        end
        tank:DrawTank()
        tank:Label()
    end

    function tank:Reset()
        self.level = 1
        self.maxVolume = self.defaultMaxVolume
        self.volume = self.defaultStartingVolume
        self.newVolume = self.volume
        print(self.label .. " " .. self.volume)
    end

    function tank:AdjustVisualVolume(dt)
        if(self.volume == self.newVolume) then
            return
        else
            timer:update(dt)
            if(timer:isFinished()) then
                if(self.newVolume > self.volume) then
                    local step = (self.newVolume - self.volume)/30
                    self.volume = self.volume + step
                elseif(self.newVolume < self.volume) then
                    local step = (self.volume - self.newVolume)/30
                    self.volume = self.volume - step
                end
                timer:reset()
            end
        end
    end

    return tank
end


return CreateTank