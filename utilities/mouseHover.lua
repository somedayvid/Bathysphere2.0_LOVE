function IsMouseHover(boxX,boxY,width,height,mouseX,mouseY)
    if(mouseX > boxX and 
    mouseX < boxX + width and
    mouseY < boxY + height and
    mouseY > boxY) then
        return true
    else
        return false
    end
end

function IsMousePress(boxX,boxY,width,height,mouseX,mouseY,button)
    if(IsMouseHover(boxX,boxY,width,height,mouseX,mouseY) and button == 1) then
        return true
    else
        return false
    end
end