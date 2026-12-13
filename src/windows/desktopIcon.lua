local desktopIcon = {}

local desktopIconFont = love.graphics.newFont("assets/fonts/pixeloid.sans-bold.ttf")

function desktopIcon.CreateNewDesktopIcon(asset, name, x, y)
    return {
        x = x,
        y = y,
        name = name,
        icon = asset
    }
end

function desktopIcon.DrawDesktopIcon(desktopIcon)
    love.graphics.draw(desktopIcon.icon, desktopIcon.x, desktopIcon.y)

    local textProperties = {
        width = desktopIconFont:getWidth(desktopIcon.name),
        height = desktopIconFont:getHeight()
    }

    love.graphics.setFont(desktopIconFont)
    love.graphics.print(desktopIcon.name, desktopIcon.x + 32, desktopIcon.y + 70, 0, 1, 1, textProperties.width / 2, 0)
end

function desktopIcon.IsDesktopIconClicked(desktopIcon)
    local mousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    return (
        mousePosition.x > desktopIcon.x and
        mousePosition.x < desktopIcon.x + 64 and
        mousePosition.y > desktopIcon.y and
        mousePosition.y < desktopIcon.y + 64
    ) and love.mouse.isDown({1})
end

return desktopIcon