local window = {}

local titleFont = love.graphics.newFont("assets/fonts/pixeloid.sans.ttf")
local closeButton = {
    image = love.graphics.newImage("assets/art/desktop/close.png"),
    quads = {
        normal = love.graphics.newQuad(0, 0, 16, 16, 48, 16),
        hovered = love.graphics.newQuad(16, 0, 16, 16, 48, 16),
        pressed = love.graphics.newQuad(32, 0, 16, 16, 48, 16)
    }
}

local windowBorderHeight = 20
local windowMargin = 2
local windowBorderMargin = 2

function window.CreateNewBlankWindow(x, y, width, height, color)
    return {
        x = x,
        y = y,
        width = width,
        height = height,
        color = color,
        draggable = true,
        title = "window",
        closeButtonState = closeButton.quads.normal
    }
end

function window.CreateNewAd(x, y, adDataFileName)
    local file = "data/ads/" .. adDataFileName

    if not love.filesystem.getInfo(file) then return nil end

    local contents = love.filesystem.read(file)

    local imageLocation, title
    local iterator = 1

    for value in string.gmatch(contents, "[^,]+") do
        if iterator == 1 then
            imageLocation = value
            iterator = iterator + 1
        else
            title = value
            break
        end
    end
    
    local image = love.graphics.newImage(imageLocation)

    return {
        x = x,
        y = y,
        width = image:getWidth(),
        height = image:getHeight(),
        image = image,
        draggable = true,
        title = title,
        closeButtonState = closeButton.quads.normal
    }
end

function window.DrawWindow(window)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle(
        "fill",
        window.x - windowBorderMargin,
        window.y - windowBorderMargin / 2,
        window.width + windowBorderMargin * 2,
        window.height + windowBorderHeight + windowBorderMargin + (windowBorderMargin / 2 + 1)
    )

    love.graphics.setColor(0.85, 1, 0.9, 1)
    love.graphics.rectangle(
        "fill",
        window.x - windowMargin,
        window.y,
        window.width + windowMargin * 2,
        window.height + windowBorderHeight + windowMargin
    )

    if window.color then
        love.graphics.setColor(window.color.r, window.color.g, window.color.b, 1)
        love.graphics.rectangle("fill", window.x, window.y + windowBorderHeight, window.width, window.height)
    end

    if window.image then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(window.image, window.x, window.y + windowBorderHeight)
    end

    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.setFont(titleFont)
    love.graphics.print(window.title, window.x + 2, window.y + 4)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(closeButton.image, window.closeButtonState, window.x + window.width - 18, window.y + 2)
end

function window.SetCloseButtonState(window, state)
    local returnWindow = window

    if state == "normal" then
        returnWindow.closeButtonState = closeButton.quads.normal
    elseif state == "hovered" then
        returnWindow.closeButtonState = closeButton.quads.hovered
    elseif state == "pressed" then
        returnWindow.closeButtonState = closeButton.quads.pressed
    end
    
    return returnWindow
end

function window.SetPosition(window, x, y)
    window.x = x
    window.y = y
end

function window.IsClickedOn(window)
    local mousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    return (
        mousePosition.x > window.x and
        mousePosition.x < window.x + window.width and
        mousePosition.y > window.y and
        mousePosition.y < window.y + windowBorderHeight
    ) and love.mouse.isDown({1})
end

function window.IsHoveredOver(window)
    local mousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    return (
        mousePosition.x > window.x and
        mousePosition.x < window.x + window.width and
        mousePosition.y > window.y and
        mousePosition.y < window.y + windowBorderHeight
    )
end

function window.IsCloseButtonHoveredOver(window)
    local mousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    local closeButtonPosition = {
        x = window.x + window.width - 18,
        y = window.y + 2
    }

    return (
        mousePosition.x > closeButtonPosition.x and
        mousePosition.x < closeButtonPosition.x + 16 and
        mousePosition.y > closeButtonPosition.y and
        mousePosition.y < closeButtonPosition.y + 16
    )
end

return window