local bank =
{   
    green = {0,1,0},
    blue = {0,0,1},
    red = {1,0,0},
    black = {0,0,0},
    white = {1,1,1},
}

function Color(col)
    love.graphics.setColor(bank[string.lower(col)])
end