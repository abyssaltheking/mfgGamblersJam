local utils = {}

function utils.GetRandomColor()
    return {
        r = math.random(),
        g = math.random(),
        b = math.random()
    }
end

return utils