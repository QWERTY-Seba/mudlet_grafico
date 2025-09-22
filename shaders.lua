local shaders = {
    list = {},
    dir  = "shaders"
}

-- Cargar o recargar un shader desde archivo .lua
function shaders.load(name, path)
    path = path or (shaders.dir .. "/" .. name .. ".lua")

    local info = love.filesystem.getInfo(path)
    if not info then
        print("[Shaders] No existe archivo: " .. path)
        return nil
    end

    -- Revisar si el shader falló previamente
    if shaders.list[name] and shaders.list[name].failed then
        -- Si el archivo no cambió desde el fallo, no intentar recompilar
        if shaders.list[name].failed == info.modtime then
            return nil
        end
    end

    -- Limpiar require cache para recargar cambios
    package.loaded["shaders." .. name] = nil

    local ok, def = pcall(require, shaders.dir .. "." .. name)
    if not ok then
        print("[Shaders] Error al cargar " .. name .. ": " .. tostring(def))
        -- marcar como fallido con modtime actual
        shaders.list[name] = shaders.list[name] or {}
        shaders.list[name].failed = info.modtime
        return nil
    end

    if type(def) ~= "table" or not def.shader then
        print("[Shaders] Estructura inválida en " .. name)
        shaders.list[name] = shaders.list[name] or {}
        shaders.list[name].failed = info.modtime
        return nil
    end

    -- Shader cargado correctamente
    shaders.list[name] = {
        shader   = def.shader,
        defaults = def.defaults or {},
        path     = path,
        time     = info.modtime,
        failed   = nil
    }

    print("[Shaders] Cargado/recargado: " .. name)

    -- 🔄 Actualizar HUD si existe
    if package.loaded["shader_debug"] and package.loaded["shader_debug"].generateButtons then
        package.loaded["shader_debug"].generateButtons()
    end

    return def
end

-- Buscar cambios y nuevos shaders
function shaders.update()
    for _, file in ipairs(love.filesystem.getDirectoryItems(shaders.dir)) do
        if file:match("%.lua$") then
            local name = file:gsub("%.lua$", "")
            local path = shaders.dir .. "/" .. file
            local info = love.filesystem.getInfo(path)

            if shaders.list[name] == nil then
                shaders.load(name, path)
            elseif info.modtime > (shaders.list[name].time or 0) then
                shaders.load(name, path)
            end
        end
    end
end

function shaders.get(name)
    return shaders.list[name]
end

function shaders.getShader(name)
    return shaders.list[name] and shaders.list[name].shader or nil
end

function shaders.getDefaults(name)
    return shaders.list[name] and shaders.list[name].defaults or nil
end

return shaders
