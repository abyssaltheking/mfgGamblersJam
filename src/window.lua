local textEditor = require("src.windows.textEditor")
local ad = require("src.windows.ad")
local icons = require("src.windows.desktopIcon")
local projectManager = require("src.windows.projectManager")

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

function window.CreateNewDesktopIcon(asset, name, x, y)
    return icons.CreateNewDesktopIcon(asset, name, x, y)
end

function window.CreateNewTextEditor()
    return textEditor.CreateNewTextEditor(closeButton, windowBorderHeight)
end

function window.CreateNewAd(x, y, adDataFileName)
    print(x, y, adDataFileName)
    return ad.CreateNewAd(x, y, adDataFileName, closeButton)
end

function window.CreateNewProjectManager()
    return projectManager.CreateNewProjectManager(closeButton, windowBorderHeight)
end

function window.UpdateButtonStates(manager)
    return projectManager.UpdateButtonStates(manager)
end

function window.IsDesktopIconClicked(desktopIcon)
    return icons.IsDesktopIconClicked(desktopIcon)
end

function window.DrawDesktopIcon(desktopIcon)
    icons.DrawDesktopIcon(desktopIcon)
end

function window.DrawWindow(window)
    love.graphics.setColor(0.91, 0.95, 0.92, 1)
    love.graphics.rectangle(
        "fill",
        window.x - windowMargin,
        window.y,
        window.width + windowMargin * 2,
        window.height + windowBorderHeight + windowMargin,
        3,
        3
    )

    if window.color then
        love.graphics.setColor(window.color.r, window.color.g, window.color.b, 1)
        love.graphics.rectangle("fill", window.x, window.y + windowBorderHeight, window.width, window.height)
    end

    if window.image then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(window.image, window.x, window.y + windowBorderHeight)
    end

    if window.custom then
        if window.title == "Fancy Pants Editor - moneyHacks.proj" then
            window.custom(window.x, window.y, window.text, window.focused, window.linesOfCode, window.manageProjectTextColor)
        end

        if window.title == "Fancy Pants Manager - moneyHacks.proj" then
            window.custom(window.x, window.y, window.buttonStates, window.focusPoints, window.adLevel, window.stealthLevel, window.invasionLevel)
        end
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