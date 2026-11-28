local window = {}

window.virtualWidth = 1280
window.virtualHeight = 720
window.width = 0
window.height = 0
window.scale = 1
window.scaleX = 1
window.scaleY = 1
window.scalingMode = "letterbox"
window.offsetX = 0
window.offsetY = 0
window.backgroundColor = { 0, 0, 0, 1 }
window.drawDepth = 0
window.previousScissor = nil

function window:setVirtualResolution(width, height)
    if type(width) ~= "number" or type(height) ~= "number"
        or width <= 0 or height <= 0 then
        error("Virtual resolution must use positive width and height values")
    end

    window.virtualWidth = width
    window.virtualHeight = height
    window:update()
end

function window:setBackgroundColor(r, g, b, a)
    window.backgroundColor = { r, g, b, a or 1 }
end

function window:setScalingMode(mode)
    if mode ~= "letterbox" and mode ~= "stretch" then
        error("Scaling mode must be 'letterbox' or 'stretch'")
    end

    window.scalingMode = mode
    window:update()
end

function window:update(actualWidth, actualHeight)
    actualWidth = actualWidth or love.graphics.getWidth()
    actualHeight = actualHeight or love.graphics.getHeight()

    if type(actualWidth) ~= "number" or type(actualHeight) ~= "number"
        or actualWidth <= 0 or actualHeight <= 0 then
        return
    end

    window.width = actualWidth
    window.height = actualHeight

    if window.scalingMode == "stretch" then
        window.scaleX = actualWidth / window.virtualWidth
        window.scaleY = actualHeight / window.virtualHeight
        window.offsetX = 0
        window.offsetY = 0
    else
        window.scale = math.min(
            actualWidth / window.virtualWidth,
            actualHeight / window.virtualHeight
        )
        window.scaleX = window.scale
        window.scaleY = window.scale
        window.offsetX = (actualWidth - window.virtualWidth * window.scaleX) / 2
        window.offsetY = (actualHeight - window.virtualHeight * window.scaleY) / 2
    end

    window.scale = window.scaleX
end

function window:beginDraw()
    if window.drawDepth > 0 then
        error("window:beginDraw() was called without window:endDraw()")
    end

    love.graphics.clear(
        window.backgroundColor[1],
        window.backgroundColor[2],
        window.backgroundColor[3],
        window.backgroundColor[4]
    )

    window.drawDepth = window.drawDepth + 1
    local scissorX, scissorY, scissorWidth, scissorHeight = love.graphics.getScissor()
    if scissorX then
        window.previousScissor = {
            scissorX,
            scissorY,
            scissorWidth,
            scissorHeight
        }
    else
        window.previousScissor = nil
    end

    love.graphics.push()
    love.graphics.translate(window.offsetX, window.offsetY)
    love.graphics.scale(window.scaleX, window.scaleY)

    love.graphics.setScissor(
        window.offsetX,
        window.offsetY,
        window.virtualWidth * window.scaleX,
        window.virtualHeight * window.scaleY
    )
end

function window:endDraw()
    if window.drawDepth == 0 then
        error("window:endDraw() was called without window:beginDraw()")
    end

    if window.previousScissor then
        love.graphics.setScissor(
            window.previousScissor[1],
            window.previousScissor[2],
            window.previousScissor[3],
            window.previousScissor[4]
        )
    else
        love.graphics.setScissor()
    end

    love.graphics.pop()
    window.drawDepth = window.drawDepth - 1
    window.previousScissor = nil
end

function window:toGame(x, y)
    if window.scaleX <= 0 or window.scaleY <= 0 then
        return nil, nil
    end

    return
        (x - window.offsetX) / window.scaleX,
        (y - window.offsetY) / window.scaleY
end

function window:isInsideGame(x, y)
    local gameX, gameY = window:toGame(x, y)

    if not gameX or not gameY then
        return false
    end

    return gameX >= 0
        and gameX <= window.virtualWidth
        and gameY >= 0
        and gameY <= window.virtualHeight
end

function window:mousePosition()
    local x, y = love.mouse.getPosition()
    return window:toGame(x, y)
end

function window:clamp(x, y)
    x = math.max(0, math.min(window.virtualWidth, x))
    y = math.max(0, math.min(window.virtualHeight, y))
    return x, y
end

function window:clampPointToBounds(x, y, width, height)
    width = width or 0
    height = height or 0

    x = math.max(0, math.min(window.virtualWidth - width, x))
    y = math.max(0, math.min(window.virtualHeight - height, y))
    return x, y
end

function window:getInfo()
    return {
        virtualWidth = window.virtualWidth,
        virtualHeight = window.virtualHeight,
        actualWidth = window.width,
        actualHeight = window.height,
        scalingMode = window.scalingMode,
        scale = window.scale,
        scaleX = window.scaleX,
        scaleY = window.scaleY,
        offsetX = window.offsetX,
        offsetY = window.offsetY
    }
end

window:update()

return window