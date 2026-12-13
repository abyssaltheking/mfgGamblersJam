local windowManager = require("src.window")
local utils = require("src.utils")

local windows = {}
local canCreateWindow = true

local defaultFont = love.graphics.newFont("assets/fonts/pixeloid.sans.ttf")

local newLineAudios = {
    love.audio.newSource("assets/audio/newLine/newLine.wav", "static"),
    love.audio.newSource("assets/audio/newLine/newLine2.wav", "static"),
    love.audio.newSource("assets/audio/newLine/newLine3.wav", "static"),
    love.audio.newSource("assets/audio/newLine/newLine3.wav", "static")
}

local newWindowAudios = {
    love.audio.newSource("assets/audio/newWindow/newWindow.wav", "static"),
    love.audio.newSource("assets/audio/newWindow/newWindow2.wav", "static"),
    love.audio.newSource("assets/audio/newWindow/newWindow3.wav", "static")
}

local newFileAudios = {
    love.audio.newSource("assets/audio/newFile/newFile.wav", "static"),
    love.audio.newSource("assets/audio/newFile/newFile2.wav", "static"),
    love.audio.newSource("assets/audio/newFile/newFile3.wav", "static")
}

local function randomAudio(audioTable)
    local choice = math.random(1, #audioTable)
    return audioTable[choice]
end

local previousMousePosition = {
    x = love.mouse.getX(),
    y = love.mouse.getY()
}

local windowToDrag = nil
local windowToDragIndex = 1

local windowToClose = nil
local windowToCloseIndex = 1

local windowCreationQueue = {}

local adChance = 0.001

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

local money = 0

local adLevel = 0
local stealthLevel = 0
local invasionLevel = 0

local focusPoints = 10

local linesOfCode = 0
local lengthOfFile = math.random(15, 85)

local textEditor = windowManager.CreateNewTextEditor()
local textEditorLine = 1
local textEditorLineLength = math.random(8, 22) * 3

local createProjectManager = false
local projectManager = windowManager.CreateNewProjectManager()

local upgradeAdLevel = false
local upgradeStealthLevel = false
local upgradeInvasionLevel = false

local desktopIcons = {
    windowManager.CreateNewDesktopIcon(love.graphics.newImage("assets/art/desktop/fancyPantsEditor.png"), "FPEDITOR", 10, 10)
}

local startBar = love.graphics.newImage("assets/art/desktop/startBar.png")
local ads = {}

-- local backgroundImage = love.graphics.newImage("assets/art/desktop/background.png")

local function findMyWindow(window)
    local answer = false

    for _, currentWindow in ipairs(windows) do
        if currentWindow == window then
            answer = true
            break
        end
    end

    return answer
end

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
    love.graphics.setColor(1, 1, 1, 1)
    for _, desktopIcon in ipairs(desktopIcons) do
        windowManager.DrawDesktopIcon(desktopIcon)
    end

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

    love.graphics.setFont(defaultFont)
    love.graphics.print("$" .. tostring(money), love.graphics.getWidth() - defaultFont:getWidth("$" .. tostring(money)) - 20, love.graphics.getHeight() - 30.4, 0, 1.2, 1.2)

    if startMenu.open then
        love.graphics.setColor(0.33, 0.36, 0.44, 1)
        love.graphics.rectangle("fill", 3, love.graphics.getHeight() - 173, 370, 130)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.print("made for mfg gambler's jam", 6, love.graphics.getHeight() - 167)
        love.graphics.print("by abyssaltheking using LOVE2D", 6, love.graphics.getHeight() - 137)
        love.graphics.print("inspired by One Weird Tip by Lemon Demon", 6, love.graphics.getHeight() - 107)
        love.graphics.print("kinda ran out of time & motivation", 6, love.graphics.getHeight() - 77)
    end
end

function love.update(dt)
    local currentMousePosition = {
        x = love.mouse.getX(),
        y = love.mouse.getY()
    }

    textEditor.linesOfCode = linesOfCode

    projectManager.adLevel = adLevel
    projectManager.focusPoints = focusPoints
    projectManager.invasionLevel = invasionLevel
    projectManager.stealthLevel = stealthLevel

    if windowManager.IsDesktopIconClicked(desktopIcons[1]) then
        if not findMyWindow(textEditor) then
            table.insert(windows, textEditor)
        end
    end

    -- the adChance equation & example is here https://www.desmos.com/calculator/mvjc8mzhqz
    if math.random() <= adChance * (adLevel / (adLevel * adChance + 2)) then
        table.insert(windowCreationQueue, windowManager.CreateNewAd(math.random(0, 500), math.random(0, 400), ads[math.random(1, #ads)]))
    end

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

    windowManager.UpdateButtonStates(projectManager)

    if focusPoints > 0 then
        if projectManager.buttonStates.adUpgrade == "pressed" then
            upgradeAdLevel = true
        end

        if projectManager.buttonStates.stealthUpgrade == "pressed" then
            upgradeStealthLevel = true
        end

        if projectManager.buttonStates.invasionUpgrade == "pressed" then
            upgradeInvasionLevel = true
        end
    end

    local mouseInTextEditorArea = utils.IsMouseInArea(textEditor.x, textEditor.y, textEditor.width, textEditor.height)

    if mouseInTextEditorArea then
        local textEditorVisible = findMyWindow(textEditor)

        local isMouseInEditorArea = utils.IsMouseInArea(textEditor.x, textEditor.y + 38, textEditor.width, textEditor.height + 362 - 36)
        local isMouseInManageProjectArea = utils.IsMouseInArea(textEditor.x, textEditor.y + 20, textEditor.width, 18)

        if textEditorVisible and isMouseInEditorArea and love.mouse.isDown({1}) then
            textEditor.manageProjectTextColor = {
                r = 0.1,
                g = 0.1,
                b = 0.1
            }
            textEditor.focused = true
        elseif not textEditorVisible then
            textEditor.manageProjectTextColor = {
                r = 0.1,
                g = 0.1,
                b = 0.1
            }

            textEditor.focused = false
        end

        if textEditorVisible and isMouseInManageProjectArea then
            if love.mouse.isDown({1}) then
                textEditor.manageProjectTextColor = {
                    r = 0.1,
                    g = 0.1,
                    b = 0.1
                }
                createProjectManager = true
            else
                textEditor.manageProjectTextColor = {
                    r = 0.9,
                    g = 0.9,
                    b = 0.9
                }
            end
        else
            textEditor.manageProjectTextColor = {
                r = 0.1,
                g = 0.1,
                b = 0.1
            }
        end
    else
        textEditor.focused = false
        textEditor.manageProjectTextColor = {
            r = 0.1,
            g = 0.1,
            b = 0.1
        }
    end

    if #windowCreationQueue > 0 then
        for index, window in ipairs(windowCreationQueue) do
            if not canCreateWindow or math.random() > 1 / (0.25 * stealthLevel + 1) then break end

            print(index, window)

            love.audio.play(randomAudio(newWindowAudios))
            table.insert(windows, window)
            table.remove(windowCreationQueue, index)
            money = money + ((math.random(2, 12) / 100) * (invasionLevel + 1))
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
    if textEditor.focused then
        textEditor.text[textEditorLine] = textEditor.text[textEditorLine] .. utils.GetRandomHexValue() .. " "

        if #textEditor.text[textEditorLine] >= textEditorLineLength then
            if textEditorLine < 20 then
                textEditorLine = textEditorLine + 1
            else
                table.remove(textEditor.text, 1)
            end
            
            linesOfCode = linesOfCode + 1

            if linesOfCode > lengthOfFile then
                textEditor.text = {}
                textEditorLine = 1
                linesOfCode = 0
                focusPoints = focusPoints + 1
                lengthOfFile = math.random(15, 85)
                love.audio.play(randomAudio(newFileAudios))
            end

            love.audio.play(randomAudio(newLineAudios))
            textEditorLineLength = math.random(8, 22) * 3
            textEditor.text[textEditorLine] = ""
        end
        return
    end

    if key == "up" and canCreateWindow then
        local randomAd = ads[math.random(1, #ads)]
        local adWindow = windowManager.CreateNewAd(math.random(0, 600), math.random(0, 400), randomAd)
        table.insert(windows, adWindow)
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

    if createProjectManager and button == 1 and not findMyWindow(projectManager) then
        createProjectManager = false
        table.insert(windows, projectManager)
    end

    if upgradeAdLevel and button == 1 then
        adLevel = adLevel + 1
        focusPoints = focusPoints - 1
        upgradeAdLevel = false
    end

    if upgradeStealthLevel and button == 1 then
        stealthLevel = stealthLevel + 1
        focusPoints = focusPoints - 1
        upgradeStealthLevel = false
    end

    if upgradeInvasionLevel and button == 1 then
        invasionLevel = invasionLevel + 1
        focusPoints = focusPoints - 1
        upgradeInvasionLevel = false
    end
end