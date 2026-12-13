local utils = require("src.utils")

local projectManager = {}

local codeFont = love.graphics.newFont("assets/fonts/JetBrainsMono-Regular.ttf")
local implementButton = {
    image = love.graphics.newImage("assets/art/desktop/implement.png"),
    quads = {
        normal = love.graphics.newQuad(0, 0, 64, 32, 192, 32),
        hovered = love.graphics.newQuad(64, 0, 64, 32, 192, 32),
        pressed = love.graphics.newQuad(128, 0, 64, 32, 192, 32)
    }
}

function projectManager.CreateNewProjectManager(closeButton, windowBorderHeight)
    return {
        x = 320,
        y = 120,
        width = 384,
        height = 273,
        draggable = true,
        color = {
            r = 0.2,
            g = 0.2,
            b = 0.2
        },
        title = "Fancy Pants Manager - moneyHacks.proj",
        closeButtonState = closeButton.quads.normal,
        buttonStates = {
            adUpgrade = "normal",
            stealthUpgrade = "normal",
            invasionUpgrade = "normal"
        },
        focusPoints = 0,
        adLevel = 0,
        stealthLevel = 0,
        invasionLevel = 0,
        custom = function (x, y, buttonStates, focusPoints, adLevel, stealthLevel, invasionLevel)
            local yOffseted = y + windowBorderHeight

            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.setFont(codeFont)
            love.graphics.print("FOCUS POINTS: " .. tostring(focusPoints), x + 4, yOffseted + 8)
            love.graphics.print("+1 every time a file is completed\nevery upgrade requires 1 focus point", x + 4, yOffseted + 22, 0, 0.75, 0.75)

            love.graphics.print("Ads: " .. tostring(adLevel), x + 120, yOffseted + 72)

            if buttonStates.adUpgrade == "pressed" then
                love.graphics.draw(implementButton.image, implementButton.quads.pressed, x + 180, yOffseted + 64)
            elseif buttonStates.adUpgrade == "hovered" then
                love.graphics.draw(implementButton.image, implementButton.quads.hovered, x + 180, yOffseted + 64)
            else
                love.graphics.draw(implementButton.image, implementButton.quads.normal, x + 180, yOffseted + 64)
            end

            love.graphics.print("Stealth: " .. tostring(stealthLevel), x + 105, yOffseted + 136)

            if buttonStates.stealthUpgrade == "pressed" then
                love.graphics.draw(implementButton.image, implementButton.quads.pressed, x + 195, yOffseted + 128)
            elseif buttonStates.stealthUpgrade == "hovered" then
                love.graphics.draw(implementButton.image, implementButton.quads.hovered, x + 195, yOffseted + 128)
            else
                love.graphics.draw(implementButton.image, implementButton.quads.normal, x + 195, yOffseted + 128)
            end

            love.graphics.print("Invasion: " .. tostring(invasionLevel), x + 100, yOffseted + 200)

            if buttonStates.invasionUpgrade == "pressed" then
                love.graphics.draw(implementButton.image, implementButton.quads.pressed, x + 200, yOffseted + 192)
            elseif buttonStates.invasionUpgrade == "hovered" then
                love.graphics.draw(implementButton.image, implementButton.quads.hovered, x + 200, yOffseted + 192)
            else
                love.graphics.draw(implementButton.image, implementButton.quads.normal, x + 200, yOffseted + 192)
            end
        end
    }
end

function projectManager.UpdateButtonStates(projectManager)
    local updatedManager = projectManager

    local isMouseOverAdButton = utils.IsMouseInArea(projectManager.x + 180, projectManager.y + 20 + 56, 64, 32)
    local isMouseOverStealthButton = utils.IsMouseInArea(projectManager.x + 195, projectManager.y + 20 + 120, 64, 32)
    local isMouseOverInvasionButton = utils.IsMouseInArea(projectManager.x + 200, projectManager.y + 20 + 186, 64, 32)

    if isMouseOverAdButton then
        updatedManager.buttonStates.adUpgrade = "hovered"
        if love.mouse.isDown({1}) then
            updatedManager.buttonStates.adUpgrade = "pressed"
        end
    else
        updatedManager.buttonStates.adUpgrade = "normal"
    end

    if isMouseOverStealthButton then
        updatedManager.buttonStates.stealthUpgrade = "hovered"
        if love.mouse.isDown({1}) then
            updatedManager.buttonStates.stealthUpgrade = "pressed"
        end
    else
        updatedManager.buttonStates.stealthUpgrade = "normal"
    end

    if isMouseOverInvasionButton then
        updatedManager.buttonStates.invasionUpgrade = "hovered"
        if love.mouse.isDown({1}) then
            updatedManager.buttonStates.invasionUpgrade = "pressed"
        end
    else
        updatedManager.buttonStates.invasionUpgrade = "normal"
    end

    return updatedManager
end

return projectManager