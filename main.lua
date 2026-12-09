local windowManager = require("src.window")
local utils = require("src.utils")

local windows = {}
local canCreateWindow = true

local previousMousePosition = {
    x = love.mouse.getX(),
    y = love.mouse.getY()
}

local windowToDrag = nil
local windowToDragIndex = 1

local windowToClose = nil
local windowToCloseIndex = 1

local startButtonState = "normal"
local startButton = {
    image = love.graphics.newImage("assets/art/desktop/startButton.png"),
    quads = {
        normal = love.graphics.newQuad(0, 0, 100, 40, 300, 40),
        hovered = love.graphics.newQuad(100, 0, 100, 40, 300, 40),
        pressed = love.graphics.newQuad(200, 0, 100, 40, 300, 40)
    },
    x = 0,
    y = love.graphics.getHeight() - 40
}

local startMenu = {
    x = 3,
    y = love.graphics.getHeight() - 443,
    width = 300,
    height = 400,
    open = false
}

local startBar = love.graphics.newImage("assets/art/desktop/startBar.png")
local ads = {}

-- local backgroundImage = love.graphics.newImage("assets/art/desktop/background.png")

function love.load()
    love.graphics.setBackgroundColor(0.13, 0.16, 0.24, 1)

    math.randomseed(os.time())
    
    local adFiles = love.filesystem.getDirectoryItems("data/ads")

    for _, file in ipairs(adFiles) do
        table.insert(ads, file)
    end
end

function love.draw()
    -- love.graphics.draw(backgroundImage, 0, 0)

    for index, window in ipairs(windows) do
        windowManager.DrawWindow(window)
    end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(startBar, 0, love.graphics.getHeight() - 40)

    if startButtonState == "pressed" then
        love.graphics.draw(startButton.image, startButton.quads.pressed, 0, love.graphics.getHeight() - 40)
    elseif startButtonState == "hovered" then
        love.graphics.draw(startButton.image, startButton.quads.hovered, 0, love.graphics.getHeight() - 40)
    else
        love.graphics.draw(startButton.image, startButton.quads.normal, 0, love.graphics.getHeight() - 40)
    end

    if startMenu.open then
        love.graphics.rectangle("fill", 3, love.graphics.getHeight() - 443, 300, 400)
    end
end

function love.update(dt)
    local currentMousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    if windowToDrag and windowToDrag ~= windows[#windows] then
        table.remove(windows, tonumber(windowToDragIndex))
        table.insert(windows, windowToDrag)
        windowToDragIndex = windows[#windows]
    end

    if windowToDrag then
        canCreateWindow = false

        local mouseDelta = {
            x = previousMousePosition.x - currentMousePosition.x,
            y = previousMousePosition.y - currentMousePosition.y
        }

        windowManager.SetPosition(windowToDrag, windowToDrag.x - mouseDelta.x, windowToDrag.y - mouseDelta.y)
    end

    if not love.mouse.isDown({1}) then
        windowToDrag = nil
        canCreateWindow = true
    end

    previousMousePosition = currentMousePosition

    local isMouseOverStartButton = utils.IsMouseInArea(startButton.x, startButton.y, 100, 40)
    if isMouseOverStartButton then
        startButtonState = "hovered"

        if love.mouse.isDown({1}) then
            startButtonState = "pressed"
            startMenu.open = true
        end
    else
        startButtonState = "normal"

        local shouldStartMenuClose = love.mouse.isDown({1}) and startMenu.open and not utils.IsMouseInArea(startMenu.x, startMenu.y, startMenu.width, startMenu.height)

        if shouldStartMenuClose then
            startMenu.open = false
        end
    end

    if startMenu.open then goto endUpdate end

    if windowToClose ~= nil then goto dragCheck end

    for index = 1, #windows do
        local window = windows[#windows + 1 - index]
        if not windowManager.IsHoveredOver(window) then goto continue end

        if windowManager.IsCloseButtonHoveredOver(window) then
            windowManager.SetCloseButtonState(window, "hovered")

            if love.mouse.isDown({1}) then
                windowManager.SetCloseButtonState(window, "pressed")
                windowToClose = window
                windowToCloseIndex = #windows + 1 - index
                break
            end
        else windowManager.SetCloseButtonState(window, "normal") end

        ::continue::
    end

    ::dragCheck::

    if windowToDrag then return end

    for index = 1, #windows do
        local window = windows[#windows + 1 - index]
        if not window.draggable or not windowManager.IsClickedOn(window) or windowManager.IsCloseButtonHoveredOver(window) then goto continue
        else
            windowToDrag = window
            windowToDragIndex = #windows + 1 - index
            break
        end

        ::continue::
    end

    ::endUpdate::
end

function love.keypressed(key, scancode, isrepeat)
    if key == "z" and canCreateWindow then
        local randomWindow = windowManager.CreateNewBlankWindow(math.random(0, 600), math.random(0, 400), math.random(80, 400), math.random(80, 400), utils.GetRandomColor())
        table.insert(windows, randomWindow)
    end

    if key == "a" and canCreateWindow then
        local randomAd = ads[math.random(1, #ads)]
        local adWindow = windowManager.CreateNewAd(math.random(0, 600), math.random(0, 400), randomAd)
        table.insert(windows, adWindow)
    end

    if key == "x" then
        windows = {}
    end

    if key == "p" then
        print(#windows)
    end
end

function love.mousereleased(x, y, button)
    if windowToClose and button == 1 then
        table.remove(windows, windowToCloseIndex)
        windowToClose = nil
    end
end