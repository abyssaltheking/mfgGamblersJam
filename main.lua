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


function love.load()
    math.randomseed(os.time())

    ads = {}
    
    local adFiles = love.filesystem.getDirectoryItems("data/ads")

    for _, file in ipairs(adFiles) do
        table.insert(ads, file)
    end
end

function love.draw()
    for index, window in ipairs(windows) do
        windowManager.DrawWindow(window)
    end

    love.graphics.setColor(0.1, 0.1, 0.1, 1)
    love.graphics.rectangle("fill", 0, love.graphics.getHeight() - 40, love.graphics.getWidth(), 40)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("thisll be like a start menu with buttons and shortcuts and stuff\nfor now just imagine there being actual stuff here k thanks", 10, love.graphics.getHeight() - 40)
end

function love.update(dt)
    local currentMousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    if windowToDrag and windowToDrag ~= windows[#windows] then
        print(tostring(windowToDragIndex))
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

    if windowToDrag ~= nil then return end

    for index = 1, #windows do
        local window = windows[#windows + 1 - index]
        if not window.draggable or not windowManager.IsClickedOn(window) then goto continue
        else
            windowToDrag = window
            windowToDragIndex = #windows + 1 - index
            break
        end

        ::continue::
    end
end

function love.keypressed(key, scancode, isrepeat)
    if key == "z" and canCreateWindow then
        local randomWindow = windowManager.CreateNewBlankWindow(math.random(0, 800), math.random(0, 600), math.random(50, 500), math.random(50, 500), utils.GetRandomColor())
        table.insert(windows, randomWindow)
    end

    if key == "a" and canCreateWindow then
        local randomAd = ads[math.random(1, #ads)]
        local adWindow = windowManager.CreateNewAd(math.random(0, 800), math.random(0, 600), randomAd)
        print(randomAd, adWindow.x, adWindow.y)
        table.insert(windows, adWindow)
    end

    if key == "x" then
        windows = {}
    end
end