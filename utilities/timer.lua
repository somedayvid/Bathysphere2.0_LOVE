local function createTimer(duration, paused)
    local timer = {
        time = duration or 1,
        finished = false,
        paused = paused or true
    }

    function timer:update(dt)
        if (self.finished == false and not paused) then
            self.time = self.time - dt 
            if(self.time <= 0) then
                self.duration = 0
                self.finished = true
            end
        end
    end

    function timer:changeDuration(newDuration, remainingTime)
        local timeDifference = newDuration - duration
        remainingTime = remainingTime + timeDifference
        duration = newDuration
        time = remainingTime
    end

    function timer:pause()
        paused = true
    end

    function timer:continue()
        paused = false
    end

    function timer:timeLeft()
        return self.time
    end

    function timer:isFinished()
        return self.finished
    end

    function timer:reset()
        self.time = duration
        self.finished = false
    end
    
    return timer
end

return createTimer    