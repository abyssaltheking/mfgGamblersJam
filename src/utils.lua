local utils = {}

function utils.GetRandomColor()
    return {
        r = math.random(),
        g = math.random(),
        b = math.random()
    }
end

function utils.GetRandomHexValue()
    local hexadecimalValues = {
        "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "A", "B", "C", "D", "E", "F"
    }

    local value = math.random(1, 16)
    local value2 = math.random(1, 16)

    return hexadecimalValues[value] .. hexadecimalValues[value2]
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