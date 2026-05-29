local BANK = {}

-- local 
local starting_cash = 1000;

local starting_EVol = 100;
local starting_RVol = 0;
local base_maxTank_Vol = 100;

-- local 

BANK.GetThing = function()
    return starting_cash
end

return BANK