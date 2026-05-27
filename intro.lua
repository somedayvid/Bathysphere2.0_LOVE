local intro = {}

local dialog = {
    "...that's about all for the job details, you'll learn more once you get on-site.",
    "I remember you had a kid right? You can list your dependent right here.",
    "Perfect. It's a wonderful name.",
    "Now all I need is for you to print your name here for me.",
    "Perfect.",
    "Welcome to the Bathosphere family."
}   

local names = {
    ["Player"] = "",
    ["Child"] = ""
}

intro.AssignName = function()
end

intro.TimeForResponse = function(lineIndex)
    if(lineIndex == 2 or lineIndex == 4) then
        return true
    else
        return false
    end
end

intro.CheckForResponse = function(lineIndex, canWrite, input)
    if(canWrite) then
        if(lineIndex == 2) then
            if(input == "") then
                dialog[3] = "Oh, I guess I remembered wrong." 
            else
                names["Child"] = input
                dialog[3] = "Perfect. It's a wonderful name."
            end
        elseif(lineIndex == 4) then
            if(input == "") then
                dialog[5] = "No name is fine with us. Makes things easier in the end."
            else
                names["Player"] = input
                dialog[5] = "Perfect."
            end
        end
    end
end

intro.GetNames = function()
    return names
end

intro.ReturnTable = function()
    return dialog
end

return intro