local textEditor = {}

local codeFont = love.graphics.newFont("assets/fonts/JetBrainsMono-Regular.ttf")

function textEditor.CreateNewTextEditor(closeButton, windowBorderHeight)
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
            love.graphics.print("MANAGE/UPGRADE PROJECT", x + 4, yOffseted + 2)
            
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

return textEditor