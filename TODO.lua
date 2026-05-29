local TODO = {}

local todoList ={
    "Add tanks",
    
}

TODO.Load = function()
    for i=1,#todoList, 1 do
        print(todoList[i])
    end
end


return TODO