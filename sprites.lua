-- sprites.lua
-- Gestiona carga, cache y recortes greedy de sprites

local sprites = {
    cache = {},
    debug = false
}

-- 🔹 Recorte greedy dentro de un frame
local function makeGreedyQuad(imageData, sheet, col, row, frameW, frameH)
    local startX = col * frameW
    local startY = row * frameH

    local minX, minY = frameW, frameH
    local maxX, maxY = 0, 0

    for y = 0, frameH-1 do
        for x = 0, frameW-1 do
            local _,_,_,a = imageData:getPixel(startX+x, startY+y)
            if a > 0.05 then
                if x < minX then minX = x end
                if y < minY then minY = y end
                if x > maxX then maxX = x end
                if y > maxY then maxY = y end
            end
        end
    end

    if maxX < minX or maxY < minY then
        minX, minY, maxX, maxY = 0,0, frameW-1, frameH-1
    end

    return {
        quad = love.graphics.newQuad(
            startX + minX, startY + minY,
            (maxX - minX + 1), (maxY - minY + 1),
            sheet:getDimensions()
        ),
        w = (maxX - minX + 1),
        h = (maxY - minY + 1),
        ox = minX,
        oy = minY
    }
end

-- 🔹 Cargar sprite y guardarlo en cache
function sprites.load(name)
    
    if sprites.cache[name] then
        return sprites.cache[name]
    end

    -- Formato: filasxcolumnas_nombre.png
    local rows, cols, spriteName = name:match("^(%d+)x(%d+)_(.+)$")
    if not rows or not cols then
        error("Formato inválido para sprite:"..tostring(name)..";")
    end
    rows, cols = tonumber(rows), tonumber(cols)

    local path = "sprites/"..name..".png"
    local sheet = love.graphics.newImage(path)

    print("CARGANDO SPRITES DESDE " .. path)
    local imageData = love.image.newImageData(path)

    local frameW = sheet:getWidth() / cols
    local frameH = sheet:getHeight() / rows

    local animations = {}

    for row = 0, rows-1 do
        animations[row+1] = {}
        for col = 0, cols-1 do
            local frame = makeGreedyQuad(imageData, sheet, col, row, frameW, frameH)
            table.insert(animations[row+1], frame)
        end
    end

    local spriteData = {
        sheet = sheet,
        rows = rows,
        cols = cols,
        animations = animations
    }

    sprites.cache[name] = spriteData
    return spriteData
end

-- 🔹 Obtener un frame (no dibuja, solo entrega la data)
function sprites.getFrame(name, row, frameIndex)
    local sprite = sprites.load(name)
    local frames = sprite.animations[row]
    if not frames then return nil end
    return frames[frameIndex], sprite.sheet
end

return sprites
