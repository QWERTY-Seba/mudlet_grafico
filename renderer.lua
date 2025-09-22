-- modules/renderer.lua
local renderer = {}
-- dentro de renderer.lua
renderer.shaders = {
    none = nil,
    blur = love.graphics.newShader([[
        
extern vec2 texelSize; // Tamaño de un píxel (1/width, 1/height)

vec4 kawahara(sampler2D image, vec2 uv) {
    // Coordenadas desplazadas
    vec2 off[25];
    int i = 0;
    for(int y = -2; y <= 2; y++) {
        for(int x = -2; x <= 2; x++) {
            off[i++] = vec2(float(x), float(y)) * texelSize;
        }
    }

    vec4 samples[25];
    for(i = 0; i < 25; i++) {
        samples[i] = texture2D(image, uv + off[i]);
    }

    // Calcular luminancia
    float lum[25];
    for(i = 0; i < 25; i++) {
        lum[i] = dot(samples[i].rgb, vec3(0.299, 0.587, 0.114));
    }

    // Encontrar el pixel más cercano al promedio de luminancia
    float lumAvg = 0.0;
    for(i = 0; i < 25; i++) lumAvg += lum[i];
    lumAvg /= 25.0;

    float minDiff = 1000.0;
    int idx = 0;
    for(i = 0; i < 25; i++) {
        float diff = abs(lum[i] - lumAvg);
        if(diff < minDiff) {
            minDiff = diff;
            idx = i;
        }
    }

    return samples[idx];
}

vec4 effect(vec4 color, sampler2D texture, vec2 texture_coords, vec2 screen_coords) {
    return kawahara(texture, texture_coords) * color;
}
        
    ]])
}

renderer.shaders.blur:send("texelSize", {1/love.graphics.getWidth(), 1/love.graphics.getHeight()})


renderer.tileW = 64
renderer.tileH = 24 -- perspectiva de 20°

-- tabla para almacenar fondos procesados
renderer.backgrounds = {}

-- función isométrica
function renderer.iso(x, y, h)
    local isoX = (x - y) * (renderer.tileW / 2)
    local isoY = (x + y) * (renderer.tileH / 2) - (h or 0) * renderer.tileH
    return isoX, isoY
end

function renderer.begin()
    love.graphics.push()
    love.graphics.translate(450, 350) -- mover cámara
end

function renderer.finish()
    love.graphics.pop()
end

-- dibujar arena
function renderer.drawArena(radius)
    love.graphics.setColor(0.3, 0.3, 0.35, 1)
    love.graphics.ellipse("fill", 0, 60, radius, radius * (renderer.tileH / renderer.tileW))
end

-- NUEVO: cargar fondo y generar malla curvada tipo cinta
function renderer.load_fondo(name, path, segments, arcRadius, height, offsetY, shaderName)
local img = love.graphics.newImage(path)
    img:setWrap("repeat", "repeat") -- importante para repetir

    -- aplicar shader si existe
    local shader = renderer.shaders[shaderName or "none"]
    if shader then
        local canvas = love.graphics.newCanvas(img:getWidth(), img:getHeight())
        canvas:setFilter("linear", "linear") -- suavizado opcional
        love.graphics.setCanvas(canvas)
        love.graphics.clear()
        love.graphics.setShader(shader)
        love.graphics.draw(img, 0, 0)
        love.graphics.setShader()
        love.graphics.setCanvas()
        img = canvas
        img:setWrap("repeat", "repeat") -- volver a asegurar el repeat
    end

    segments = segments or 40
    arcRadius = arcRadius or 320
    height = height or img:getHeight()
    offsetY = offsetY or 0

    local verts = {}
    local startAngle = -math.pi/2
    local endAngle = math.pi/2

    local arcLength = math.abs(endAngle - startAngle) * math.abs(arcRadius)
    local repeatX = arcLength / img:getWidth()

    for i = 0, segments do
        local t = i / segments
        local angle = startAngle + t * (endAngle - startAngle)
        
        local x = math.sin(angle) * arcRadius
        local y = -math.cos(angle) * arcRadius * (renderer.tileH / renderer.tileW) + offsetY

        local u = t * repeatX
        local v0 = 0
        local v1 = 1

        table.insert(verts, {x, y, u, v0})
        table.insert(verts, {x, y + height, u, v1})
    end

    local mesh = love.graphics.newMesh(verts, "strip")
    mesh:setTexture(img)

    renderer.backgrounds[name] = mesh
    return mesh
end

-- renderizar fondo curvado
function renderer.render_fondo(name)
    local mesh = renderer.backgrounds[name]
    if not mesh then
        error("Fondo '"..name.."' no cargado. Usa renderer.load_fondo(name, path)")
    end
    love.graphics.setColor(1,1,1,1)
    love.graphics.draw(mesh)
end

return renderer
