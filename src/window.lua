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

local desktopIconFont = love.graphics.newFont("assets/fonts/pixeloid.sans-bold.ttf")

local windowBorderHeight = 20
local windowMargin = 2

local codeFont = love.graphics.newFont("assets/fonts/JetBrainsMono-Regular.ttf")

function window.CreateNewDesktopIcon(asset, name, x, y)
    return {
        x = x,
        y = y,
        name = name,
        icon = asset
    }
end

function window.DrawDesktopIcon(desktopIcon)
    -- love.graphics.setColor(0, 0, 0, 1)
    -- love.graphics.rectangle("fill", desktopIcon.x, desktopIcon.y, 64, 64)
    -- love.graphics.setColor(0.8, 0.8, 0.8, 1)
    -- love.graphics.rectangle("line", desktopIcon.x, desktopIcon.y, 64, 64)
    love.graphics.draw(desktopIcon.icon, desktopIcon.x, desktopIcon.y)

    local textProperties = {
        width = desktopIconFont:getWidth(desktopIcon.name),
        height = desktopIconFont:getHeight()
    }

    love.graphics.setFont(desktopIconFont)
    love.graphics.print(desktopIcon.name, desktopIcon.x + 32, desktopIcon.y + 70, 0, 1, 1, textProperties.width / 2, 0)
end

function window.IsDesktopIconClicked(desktopIcon)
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

function window.CreateNewTextEditor()
    return {
        x = 256,
        y = 181,
        width = 512,
        height = 362,
        draggable = true,
        title = "Fancy Pants Editor - moneyHacks.proj",
        color = {
            r = 0.1,
            g = 0.1,
            b = 0.1
        },
        manageProjectTextColor = {
            r = 0.1,
            g = 0.1,
            b = 0.1
        },
        closeButtonState = closeButton.quads.normal,
        text = {
            ""
        },
        focused = false,
        linesOfCode = 0,
        custom = function (x, y, text, focused, linesOfCode, manageProjectTextColor)
            local yOffseted = y + windowBorderHeight

            love.graphics.setFont(codeFont)
            love.graphics.setColor(0, 0.8, 0, 1)
            love.graphics.rectangle("fill", x, yOffseted, 512, 18)
            love.graphics.rectangle("fill", x, yOffseted + 362 - 18, 512, 18)
            love.graphics.setColor(manageProjectTextColor.r, manageProjectTextColor.g, manageProjectTextColor.b, 1)
            love.graphics.print("MANAGE PROJECT", x + 4, yOffseted + 2)
            
            love.graphics.setColor(0, 0.8, 0, 1)

            local column = 0
            for index, string in ipairs(text) do
                local endString = ""
        
                if index == #text and focused then
                    endString = "<"
                    column = #string
                else
                    endString = ""
                end
                
                love.graphics.setColor(0, 0.8, 0, 1)
                love.graphics.print(string .. endString, x + 4, yOffseted + (16 * index) + 4)

                local lineLength = codeFont:getWidth(string)
                love.graphics.setColor(0.95, 0.95, 0.95, 1)
                love.graphics.print(endString, x + lineLength + 4, yOffseted + (16 * index) + 4)
            end

            love.graphics.setColor(0.1, 0.1, 0.1, 1)
            love.graphics.print("LINE " .. tostring(linesOfCode) .. " | COLUMN " .. tostring(column), x + 4, yOffseted + 362 - 18 + 2)
        end
    }
end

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