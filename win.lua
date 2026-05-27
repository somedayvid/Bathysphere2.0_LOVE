local win = {}

local dialog = {
    "Thank you for your service,",
    "You have been a valued employee of Bathysphere.",
    "As per your terms of employment, on completion of the mission, Bathysphere is no longer liable for any undesirable circumstances or distress that has resulted from work under Bathysphere.",
    "The completion bonus can be collected at any of our offices on the third Sunday of any month.",
    "Thank you for working with Bathysphere and your dedication throughout the years.",
    "We hope to see you again."
}

local names = {
    ["Player"] = "",
    ["Child"] = ""
}

win.AssignName = function(childName, parentName)
    dialog[1] = "Thank you for you service, " .. childName
end

win.TimeForResponse = function(lineIndex)

end

win.CheckForResponse = function(lineIndex, canWrite, input)

end

win.ReturnTable = function()
    return dialog
end

win.GetNames = function()
    return names
end

return win