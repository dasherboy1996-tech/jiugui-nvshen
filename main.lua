local UEHelpers = require("UEHelpers")
local modDir = "ue4ss/Mods/FamDirectionTest/"
local state
local pending = false
-- Positive yaw turns toward the player's left when looking across the bar.
-- A slight inward cant keeps the side sprite readable near the counter's end.
local viewYaw = {left = 75, right = -75, back = 180}

local function report(message)
    print("[FamDirectionTest] " .. tostring(message) .. "\n")
end

local function valid(object)
    return type(object) == "userdata" and object:IsValid()
end

local function findPlane()
    local plane
    for _, component in ipairs(FindAllOf("StaticMeshComponent") or {}) do
        if valid(component) and component:GetFName():ToString() == "Plane" then
            local owner = component:GetOwner()
            if valid(owner) and owner:GetFullName():find("SearchMode_Fam.*LookPlayerCamera") then
                if plane then return nil end
                plane = component
            end
        end
    end
    return plane
end

local function cameraOffset(x, y)
    local controller = UEHelpers.GetPlayerController()
    if not valid(controller) then return nil end
    local camera = controller.PlayerCameraManager
    if not valid(camera) then return nil end
    local position = camera:GetCameraLocation()
    local dx, dy = position.X - x, position.Y - y
    if dx * dx + dy * dy < 100 then return nil end
    return dx, dy
end

local function projectOffset(active, dx, dy)
    return dx * active.frontX + dy * active.frontY, dx * active.frontY - dy * active.frontX
end

local function selectView(depth, lateral, width, previous)
    local sideways = math.abs(lateral)
    if depth < 0 then
        local angle = math.deg(math.atan(sideways, depth))
        if angle >= (previous == "back" and 120 or 140) then return "back" end
    else
        local frontLimit = previous == "front" and width or width * 0.85
        if sideways < frontLimit then return "front" end
    end
    return lateral < 0 and "left" or "right"
end

local function readYaw(plane)
    local rotation = plane:K2_GetComponentRotation()
    local yaw = rotation and rotation.Yaw
    if type(yaw) == "number" and math.abs(yaw) < math.huge then return yaw end
end

-- Rotate about the world vertical only. The reflected rotator can omit Pitch/Roll.
local function turnToYaw(plane, current, target)
    local delta = (target - current + 180) % 360 - 180
    if math.abs(delta) <= 0.1 then return end
    plane:K2_AddWorldRotation({Pitch = 0, Yaw = delta, Roll = 0}, false, {}, true)
end

local function lockView(active, view, current)
    if not active.lock then
        local owner = active.plane:GetOwner()
        if not valid(owner) then error("The bar display is no longer loaded.") end
        active.lock = {
            owner = owner,
            wasTicking = owner:IsActorTickEnabled(),
            originalYaw = current
        }
        if active.lock.wasTicking then owner:SetActorTickEnabled(false) end
    end
    local target = (active.frontYaw + viewYaw[view] + 180) % 360 - 180
    turnToYaw(active.plane, current, target)
    active.lock.fixedYaw = target
end

local function maintainLock(active)
    local lock = active.lock
    if not lock then return end
    if not valid(lock.owner) then error("Bar display owner unloaded.") end
    local current = readYaw(active.plane)
    if current then turnToYaw(active.plane, current, lock.fixedYaw) end
end

local function unlockView(active)
    local lock = active.lock
    if not lock then return end
    -- Re-enable native updates even if a level change has invalidated the mesh.
    if lock.wasTicking and valid(lock.owner) then lock.owner:SetActorTickEnabled(true) end
    active.lock = nil
    if valid(active.plane) then
        local current = readYaw(active.plane)
        if current then turnToYaw(active.plane, current, lock.originalYaw) end
    end
end

local function setTexture(material, parameter, texture)
    if not valid(texture) then error("Texture is unavailable") end
    material:SetTextureParameterValue(parameter, texture)
    local displayed = material:K2_GetTextureParameterValue(parameter)
    if not valid(displayed) or displayed:GetFullName() ~= texture:GetFullName() then
        error("Texture assignment could not be verified: " .. texture:GetFullName())
    end
end

local function restoreTexture(active)
    local override = active.override
    if not override or not valid(active.plane) then return end
    local current = active.plane:GetMaterial(0)
    if valid(current) and current:GetFullName() == override.name then
        setTexture(current, override.parameter, override.original)
    end
    active.override = nil
end

local function restoreFront(active)
    local ok, message = pcall(unlockView, active)
    restoreTexture(active)
    if not ok then error(message) end
end

local function restore()
    if not state then return end
    local previous = state
    state = nil
    restoreFront(previous)
    report("Tracking off; original display restored or already active.")
end

local function calibrate()
    local previous = state
    local plane = findPlane()
    if not valid(plane) then
        report("Could not identify a single Fam bar plane. Try again in search mode with Fam visible.")
        return
    end
    local anchor = plane:K2_GetComponentLocation()
    local dx, dy = cameraOffset(anchor.X, anchor.Y)
    if not dx then report("Camera position is unavailable or too close to Fam."); return end
    local distance = math.sqrt(dx * dx + dy * dy)
    local frontYaw = readYaw(plane)
    if not frontYaw then report("No yaw reading. Press F7 again."); return end
    -- Recalibrating while locked runs before the next native look-at tick.
    if previous and previous.view ~= "front" and valid(previous.plane)
        and previous.plane:GetFullName() == plane:GetFullName() then
        local change = math.atan(dy, dx) - math.atan(previous.frontY, previous.frontX)
        frontYaw = previous.frontYaw + math.deg(change)
    end
    restore()
    state = {
        plane = plane, x = anchor.X, y = anchor.Y,
        frontX = dx / distance, frontY = dy / distance, frontYaw = frontYaw, view = "front"
    }
    report("Front marked. Walk to the edge of the counter's front area and press F6 to mark where the side view starts.")
end

local function calibrateSide()
    if not state or not valid(state.plane) then report("Press F7 at the center of the counter first."); return end
    local dx, dy = cameraOffset(state.x, state.y)
    if not dx then return end
    local _, lateral = projectOffset(state, dx, dy)
    local width = math.abs(lateral)
    if width < 10 then report("Side point is too close to the center line. Move toward one end of the counter and press F6 again."); return end
    restoreFront(state)
    state.width = width
    state.view = "front"
    report(string.format("Side boundary marked at %.1f units. Return-to-front threshold: %.1f.", width, width * 0.85))
end

local function importTexture(view)
    local paths = StaticFindObject("/Script/Engine.Default__BlueprintPathsLibrary")
    local rendering = StaticFindObject("/Script/Engine.Default__KismetRenderingLibrary")
    local world = UEHelpers.GetWorld()
    if not (valid(paths) and valid(rendering) and valid(world)) then return nil end
    local fullPath = paths:ConvertRelativePathToFull(modDir .. view .. ".png", ""):ToString()
    return rendering:ImportFileAsTexture2D(world, fullPath)
end

local function update()
    if not state or not state.width then return end
    if not valid(state.plane) then restore(); return end
    local dx, dy = cameraOffset(state.x, state.y)
    if not dx then return end
    local depth, lateral = projectOffset(state, dx, dy)
    local view = selectView(depth, lateral, state.width, state.view)
    if view == state.view then
        maintainLock(state)
        return
    end

    if view == "front" then
        restoreFront(state)
        state.view = view
        report(string.format("front: original texture restored (depth %.1f, lateral %.1f)", depth, lateral))
        return
    end

    local current = readYaw(state.plane)
    if not current then return end
    local texture = importTexture(view)
    if not valid(texture) then error("Could not load " .. view .. ".png") end
    local material = state.plane:GetMaterial(0)
    if not valid(material) then error("Bar material is unavailable") end
    if not state.override then
        if material:GetClass():GetFName():ToString() ~= "MaterialInstanceDynamic" then
            material = state.plane:CreateDynamicMaterialInstance(0, material, FName("FamDirectionTestMID"))
            if not valid(material) then error("Could not create a dynamic bar material") end
        end
        local parameter = FName("Texture")
        local original = material:K2_GetTextureParameterValue(parameter)
        if not valid(original) then error("Could not read the original front texture") end
        state.override = {name = material:GetFullName(), parameter = parameter, original = original}
    elseif material:GetFullName() ~= state.override.name then
        restore()
        report("Bar material changed. Press F7 to calibrate again.")
        return
    end
    lockView(state, view, current)
    setTexture(material, state.override.parameter, texture)
    state.view = view
    report(string.format("%s: target yaw %.1f, actual %s (depth %.1f, lateral %.1f)",
        view, state.lock.fixedYaw, tostring(readYaw(state.plane)), depth, lateral))
end

local function onGameThread(action)
    ExecuteInGameThread(function()
        local ok, message = pcall(action)
        if not ok then
            pcall(restore)
            report(message)
        end
    end)
end

RegisterKeyBind(Key.F7, function() onGameThread(calibrate) end)
RegisterKeyBind(Key.F6, function() onGameThread(calibrateSide) end)
RegisterKeyBind(Key.F8, function()
    onGameThread(function()
        report("F8 received.")
        restore()
    end)
end)
LoopAsync(100, function()
    if state and not pending then
        pending = true
        onGameThread(function()
            pending = false
            update()
        end)
    end
    return false
end)
report("v4.1 loaded. Yaw-only side and rear views. F7 center, F6 boundary, F8 restore.")
