local ending = {}
local money = require("currencyManager")

local dialog = {
    "Not many are willing to do whatever it takes to reach greatness.",
    "Even then sometimes it isn't enough unfortunately.",
    "A decent sum was left for you. The journey will be easier this time.",
    "You'll be able to find what they couldn't, even at the cost of a life.",
    "And it wouldn't be just for you or the deceased.",
    "You had a kid right? It'd be for them. Remind me of their name.",
    "It's a wonderful name.",
    "Thank you for joining us and...",
    "Welcome to the Bathosphere family!"
}

local names = {
    ["Player"] = "",
    ["Child"] = ""
}

ending.AssignName = function(childName, parentName)
    if(parentName ~= "") then
        dialog[1] = parentName .. " was a great person. An even greater parent I expect... not many are willing to do whatever it takes."
        if(money.ReturnSurvivorsBenefit() > 0) then
            dialog[3] = "A decent sum was left for you " .. childName .. ". The journey ".. parentName .. " went on will be easier for those who follow."
        else
            dialog[3] = "We have learned much from the journey " .. parentName .. " went on. It will be easier for those who follow."
        end
        dialog[4] = "You'll be able to find what " .. parentName .. " couldn't, even at the cost of a life."
        dialog[5] = "And it wouldn't just be for you or " .. parentName .. "."
    else
        if(money.ReturnSurvivorsBenefit() > 0) then
            dialog[3] = "A decent sum was left for you " .. childName .. ". The journey will be easier for those who follow."
        else
            dialog[3] = "We have learned much from their sacrifice. It will be easier for those who follow."
        end
    end
end

ending.TimeForResponse = function(lineIndex)
    if(lineIndex == 6) then
        return true
    else
        return false
    end
end

ending.CheckForResponse = function(lineIndex, canWrite, input)
  if(canWrite) then
        if(lineIndex == 6) then
            if(input == "") then
                dialog[7] = "..." 
                dialog[8] = "....."
                dialog[9] = "Welcome to the Bathosphere family"
            else
                dialog[7] = "It's a wonderful name."
                dialog[8] = "Thank you for joining us and..."
                dialog[9] = "Welcome to the Bathosphere family!"                
            end
            names["Child"] = input
        end
    end
end

ending.ReturnTable = function()
    return dialog
end

ending.GetNames = function()
    return names
end

return ending