local renderer = require("modules.renderer")
local effects = {active = {}}

-- Cargar imagen de partícula (solo una vez)
local plusImage = love.graphics.newImage("particulas/heal.png")
local burnImage = love.graphics.newImage("particulas/flame.png")
local drainImage = love.graphics.newImage("particulas/drain.png")
local chainsImage = love.graphics.newImage("particulas/chains.png")
local smokeImage = love.graphics.newImage("particulas/smoke.png")

-- Agregar un efecto genérico (manual o con ParticleSystem)
function effects.add(type, params)
    params = params or {}
    local e = {
        type = type,
        x = params.x or 0,
        y = params.y or 0,
        sx = params.x or 0, --source o inicio
        sy = params.y or 0,
        tx = params.tx or 0,
        ty = params.ty or 0,
        flow = params.flow or false,
        size = params.size or 10,
        duration = params.duration or 0.3,
        timer = 0,
        actorRef = params.actorRef,     -- referencia al actor
        targetRef = params.targetRef,   -- referencia al target
        followActor = params.followActor or false,
        followTarget = params.followTarget or false
    }

    -- Configurar ParticleSystem solo para tipos que lo requieran
    if type == "heal" then
        local ps = love.graphics.newParticleSystem(plusImage, 10)
        ps:setParticleLifetime(1, 1)
        ps:setEmissionRate(3)
        ps:setSpread(math.pi/4)
        ps:setSpeed(5, 10)
        ps:setSizes(1, 2)
        ps:setLinearAcceleration(0, -50, 0, -100)
        ps:setColors(0,1,0,1,
                    0,1,0,0.5)
        ps:setSpin(0, 2*math.pi)
        ps:start()
        e.ps = ps
    end

    if type == "burn" then
        local ps = love.graphics.newParticleSystem(burnImage, 10)
        ps:setParticleLifetime(1, 1)
        ps:setEmissionRate(5)
        ps:setSpread(1)
        ps:setSpeed(0)
        ps:setSizes(1, 2)
        ps:setEmissionArea("normal", 15, 10)
        ps:setLinearAcceleration(0, -50, 0, -100)
        ps:setColors(1,0,0,1,  1,0,1,0)
        ps:start()
        e.ps = ps
    end

    if type == "burn_smoke" then
        local ps = love.graphics.newParticleSystem(smokeImage, 10)
        ps:setParticleLifetime(2)
        ps:setEmissionRate(10)
        ps:setSpread(0.5)
        ps:setSpeed(0)
        ps:setSizes(1,3)
        ps:setEmissionArea("normal", 2, 2)
        
        ps:setColors(1,0,0,1,  1,1,0,0.5)
        ps:start()
        e.ps = ps
    end

    if type == "drain" then
        local ps = love.graphics.newParticleSystem(drainImage, 10)
        ps:setParticleLifetime(10) --DEBERIA DEPENDER DE DISTANCIA Y VELOCIDAD
        ps:setEmissionRate(10)
        ps:setSizes(0.3, 0.5)
        --ps:setSpeed( 100, 100 )
        ps:setSpread(0.1) -- que no se disperse mucho
        ps:setColors(1,1,0,1, 1,0,0,0) -- amarillo -> rojo -> transparente
        ps:start()
        e.ps = ps
    
        -- posiciones inicial y final
        e.sx = params.x or 0
        e.sy = params.y or 0
        e.tx = params.tx or e.sx
        e.ty = params.ty or e.sy
    
        -- calcular dirección normalizada hacia el target
        local dx = e.tx - e.sx
        local dy = e.ty - e.sy
        local len = math.sqrt(dx*dx + dy*dy)
        if len > 0 then
            dx, dy = dx/len, dy/len
        end
    
        -- velocidad de las partículas hacia el target
        local speed = 100
        ps:setLinearAcceleration(dx*speed, dy*speed, dx*speed, dy*speed)
    end


    --AJUSTAR PARA QUE EL MOVIMIENTO Y ALINEACION SE DEFINA DE OTRA MANERA
-- dentro de effects.add
        if type == "chains" then
            -- distancia en mundo
            local dx = params.tx - params.x
            local dy = params.ty - params.y
            local len = math.sqrt(dx*dx + dy*dy)

            local particleSize = chainsImage:getHeight()
            local particleCount = math.max(1, math.ceil(len / particleSize))

            local ps = love.graphics.newParticleSystem(chainsImage, 100)
            ps:setParticleLifetime(3)
            ps:setEmissionRate(10)
            ps:setSizes(1)
            ps:setSpeed(0)
            ps:setSpread(0)
            ps:setColors(1,0.2,0.2,1)

            -- 🔑 Calcular dirección de rotación
            local angle = math.atan2(dy, dx)
            ps:setRotation(80)--angle - math.pi/2)

            ps:start()

            e.ps = ps

            -- normalizar dirección
            local ndx, ndy = 0,0
            if len > 0 then
                ndx, ndy = dx / len, dy / len
            end

            local speed = len / (params.duration or 1)

            e.sx = params.x
            e.sy = params.y
            e.tx = params.tx
            e.ty = params.ty
            e.dx = ndx
            e.dy = ndy
            e.lenRemaining = len
            e.speed = speed
        end



    
    
    
    
    table.insert(effects.active, e)
    return e
end

-- Actualizar efectos
-- effects.update
function effects.update(dt)
    for i=#effects.active,1,-1 do
        local e = effects.active[i]
        e.timer = e.timer + dt
        

        if e.followActor and e.actorRef then
            local isoX, isoY = renderer.iso(e.actorRef.x, e.actorRef.y, e.actorRef.h or 0)
            e.x = isoX
            e.y =  isoY
            if e.ps then
                print("MOVIENDO EMISOR" .. tostring(e.x) .. " " .. tostring(e.y))
                e.ps:moveTo(e.x, e.y)
            end
        end

        -- Actualizar posición del target si corresponde
        if e.followTarget and e.targetRef then
            local isoX, isoY = renderer.iso(e.targetRef.x, e.targetRef.y, e.targetRef.h or 0)
            e.tx = e.targetRef.x
            e.ty = e.targetRef.y
            if e.ps then
                e.ps:moveTo(e.tx, e.ty)
            end
        end
        -- Actualizar ParticleSystem si existe
        if e.ps then
            e.ps:update(dt)

            if e.timer < e.duration then
                e.ps:start() -- reinicia partículas continuamente
            end

            -- movimiento lineal para chains
            if e.type == "chains" and e.lenRemaining > 0 then
                local move = e.speed * dt
                if move > e.lenRemaining then move = e.lenRemaining end

                -- mover emisor en mundo
                e.sx = e.sx + e.dx * move
                e.sy = e.sy + e.dy * move
                e.lenRemaining = e.lenRemaining - move

                -- proyectar a pantalla
                local isoX, isoY = renderer.iso(e.sx, e.sy, e.h or 0)
                
                e.ps:moveTo(isoX, isoY)
            end
        end

        -- Remover efecto si terminó
        if e.timer >= e.duration then
            table.remove(effects.active, i)
        end
    end
end


-- Dibujar efectos
function effects.draw()
    for _, e in ipairs(effects.active) do
        
        if e.ps then
            -- Dibuja ParticleSystem
            love.graphics.draw(e.ps, e.x, e.y)
        else
            -- Dibujos manuales según tipo
            if e.type == "flashRombo" then
                local progress = e.timer / e.duration
                local size = e.size * (10 + progress * 3)
                love.graphics.setColor(1, 1, 0, 1 - progress)
                
                -- Convertir a coordenadas isométricas
                
            
                love.graphics.push()
                love.graphics.translate(e.x, e.y)
                love.graphics.rotate(math.rad(45))
                love.graphics.rectangle("fill", -size/2, -size/2, size, size)
                love.graphics.pop()
                
                love.graphics.setColor(1, 1, 1, 1)
            
            elseif e.type == "sparkle" then
                local s = 10 + math.sin(e.timer*10)*5
                love.graphics.setColor(1,1,0.5,0.8)
                love.graphics.translate(e.x, e.y)
                love.graphics.circle("line", 5, 5, s)
                love.graphics.setColor(1,1,1,1)
            

            elseif e.type == "rayo" then
                love.graphics.setColor(1,1,0.5,0.8)
                love.graphics.translate(e.x, e.y)
                love.graphics.polygon("line", { 1,1, 15,15, 10,10})
                love.graphics.setColor(1,1,1,1)
            end
        end
    end
end

return effects
