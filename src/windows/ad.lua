local ad = {}

function ad.CreateNewAd(x, y, adDataFileName, closeButton)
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

    print(imageLocation)
    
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

return ad