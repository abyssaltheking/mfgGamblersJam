local utils = {}

function utils.GetRandomColor()
    return {
        r = math.random(),
        g = math.random(),
        b = math.random()
    }
end

function utils.IsMouseInArea(x, y, width, height)
    local mousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    return (
        mousePosition.x > x and
        mousePosition.x < x + width and
        mousePosition.y > y and
        mousePosition.y < y + height
    )
end

return utils