dofile(getDataDir() .. "lib/invasion_cities_config.lua")
dofile(getDataDir() .. "lib/invasion_factions_config.lua")
InvasionSystem = InvasionSystem or {
    active = false,
    faction = nil,
    city = nil,
    wave = 0,
    alive = {},
    difficulty = 1.0,
    totalWaveNpcs = 0
}
INVASION_STORAGE_ACTIVE = 95000
INVASION_STORAGE_WAVE = 95001
INVASION_STORAGE_DIFFICULTY = 95002
INVASION_STORAGE_FACTION = 95003
-- =====================================================
-- UTIL: DIFFICULTY
-- =====================================================
function InvasionSystem.getDifficultyMultiplier()
    local base = InvasionSystem.difficulty or 1.0
    local wave = InvasionSystem.wave or 1

    local waveScale = 1 + ((wave - 1) * 0.15)
    local multiplier = base * waveScale
    return base * waveScale
end

-- =====================================================
-- START INVASION
-- =====================================================
function startInvasion(factionKey, cityKey)
    if InvasionSystem.active then
        print("[Invasion] Already running.")
        return false
    end

    local faction = InvasionFactions[factionKey]
    local city = InvasionCities[cityKey]

    if not faction then
        print("[Invasion] Invalid faction:", factionKey)
        return false
    end

    if not city then
        print("[Invasion] Invalid city:", cityKey)
        return false
    end
    
    setGlobalStorageValue(
        INVASION_STORAGE_FACTION,
        faction.id
    )
    InvasionSystem.faction = factionKey
    InvasionSystem.city = cityKey
    InvasionSystem.active = true
    InvasionSystem.wave = 1
    InvasionSystem.difficulty = city.difficulty or 1.0

    setGlobalStorageValue(INVASION_STORAGE_ACTIVE, 1)
    setGlobalStorageValue(INVASION_STORAGE_WAVE, 1)
    setGlobalStorageValue(
        INVASION_STORAGE_DIFFICULTY,
        math.floor(InvasionSystem.difficulty * 100)
    )

    print(string.format(
    "[INVASION DEBUG] base=%.2f wave=%d multiplier=%.2f",
    InvasionSystem.difficulty,
    InvasionSystem.wave,
    InvasionSystem.getDifficultyMultiplier()
    ))

    doBroadcastMessage(
        faction.displayName ..
        " invaded " ..
        city.displayName .. "!",
        MESSAGE_STATUS_WARNING
    )

    spawnWave()

    return true
end

-- =====================================================
-- SAFE SPAWN SYSTEM
-- =====================================================
local function isValidSpawn(pos)

    local tile = getTileInfo(pos)

    if not tile then
        print("[INV SPAWN] no tile")
        return false
    end

    print(string.format(
        "[INV DEBUG] x=%d y=%d z=%d pz=%s house=%s walkable=%s",
        pos.x,
        pos.y,
        pos.z,
        tostring(tile.protection),
        tostring(tile.house),
        tostring(tile.walkable)
    ))

    -- house
    if tile.house then
        return false
    end

    -- protection zone
    if getTilePzInfo(pos) then
        return false
    end

    return true
end

local function getSafePosition(area)
    for i = 1, 30 do
        local pos = {
            x = math.random(area.from.x, area.to.x),
            y = math.random(area.from.y, area.to.y),
            z = area.from.z
        }

        if isValidSpawn(pos) then
            return pos
        end
    end
    return nil
end

local function spawnNear(center, radius)
    for i = 1, 20 do
        local pos = {
            x = center.x + math.random(-radius, radius),
            y = center.y + math.random(-radius, radius),
            z = center.z
        }

        if isValidSpawn(pos) then
            return pos
        end
    end
    return nil
end

function InvasionSystem.broadcastWaveProgress()

    if not InvasionSystem.active then
        return
    end

    local faction =
        InvasionFactions[
            InvasionSystem.faction
        ]

    if not faction then
        return
    end

    local alive =
        #InvasionSystem.alive

    local total =
        InvasionSystem.totalWaveNpcs or 0

    local defeated =
        total - alive

    doBroadcastMessage(
        string.format(
            "Wave %d - %s: %d/%d remaining (%d defeated)",
            InvasionSystem.wave,
            faction.displayName,
            alive,
            total,
            defeated
        )
    )
end
-- =====================================================
-- SPAWN WAVE
-- =====================================================
function spawnWave()

    local faction = InvasionFactions[InvasionSystem.faction]
    local city = InvasionCities[InvasionSystem.city]

    if not faction or not city then
        print("[Invasion] Missing config.")
        return false
    end

    local wave = faction.waves[InvasionSystem.wave]

    addEvent(function()

        if InvasionSystem.active then
            doBroadcastMessage(
                string.format(
                    "%s Wave %d started!",
                    faction.displayName,
                    InvasionSystem.wave
                ),
                MESSAGE_STATUS_CONSOLE_BLUE
            )
        end

    end, 1500)

    InvasionSystem.alive = {}

    local function spawnNPC(name, pos)
        local npc = doCreateNpc(name, pos, true, "invasion_npc.lua")
        if npc then
            table.insert(InvasionSystem.alive, npc)
        end
    end

    -- =====================================================
    -- BOSS WAVE
    -- =====================================================
    if wave.boss then
        local area =
            city.areas[
                math.random(#city.areas)
            ]

        local bossPos =
            getSafePosition(area)

        if not bossPos then
            print("[Invasion] Failed boss spawn.")
            return false
        end

        -- boss
        local bossNpc =
            doCreateNpc(
                faction.boss,
                bossPos,
                true,
                "invasion_npc.lua"
            )

        if bossNpc then

            table.insert(
                InvasionSystem.alive,
                bossNpc
            )

            print(
                "[Invasion] Boss spawned: " ..
                faction.boss
            )

            -- ==========================
            -- SUPPORT CONFIG
            -- ==========================
            local supportConfig =
                wave.support or {}

            local supportCount = 0

            for _, amount in pairs(
                supportConfig
            ) do
                supportCount =
                    supportCount + amount
            end

            -- ==========================
            -- NORMAL POOL
            -- ==========================
            local normalPool = {}

            for npcName, config in pairs(
                faction.npcs
            ) do

                if npcName ~= faction.boss and
                not config.support then

                    table.insert(
                        normalPool,
                        npcName
                    )
                end
            end

            -- ==========================
            -- SUPPORTS
            -- ==========================
            for npcName, amount in pairs(
                supportConfig
            ) do

                for i = 1, amount do

                    local pos =
                        spawnNear(
                            bossPos,
                            4
                        )

                    if pos then
                        spawnNPC(
                            npcName,
                            pos
                        )
                    end
                end
            end

            -- ==========================
            -- NORMAL NPCS
            -- ==========================
            local normalAmount =
                math.max(
                    wave.amount -
                    supportCount,
                    0
                )

            for i = 1, normalAmount do

                local pos =
                    spawnNear(
                        bossPos,
                        4
                    )

                if pos and
                #normalPool > 0 then

                    local npcName =
                        normalPool[
                            math.random(
                                #normalPool
                            )
                        ]

                    spawnNPC(
                        npcName,
                        pos
                    )
                end
            end
        end

    -- =====================================================
    -- NORMAL WAVES
    -- =====================================================
    else

        local supportConfig =
            wave.support or {}

        local supportCount = 0

        -- conta supports
        for _, amount in pairs(
            supportConfig
        ) do
            supportCount =
                supportCount + amount
        end

        -- pool sem support
        local normalPool = {}

        for npcName, config in pairs(faction.npcs) do
            if npcName ~= faction.boss and
            not config.support then

                table.insert(
                    normalPool,
                    npcName
                )
            end
        end

        -- ========= SUPPORTS =========
        for npcName, amount in pairs(
            supportConfig
        ) do

            for i = 1, amount do

                local area =
                    city.areas[
                        math.random(
                            #city.areas
                        )
                    ]

                local pos =
                    getSafePosition(
                        area
                    )

                if pos then
                    spawnNPC(
                        npcName,
                        pos
                    )
                end
            end
        end

        -- ========= NPCS NORMAIS =========
        local normalAmount =
            math.max(
                wave.amount -
                supportCount,
                0
            )

        for i = 1, normalAmount do

            local area =
                city.areas[
                    math.random(
                        #city.areas
                    )
                ]

            local pos =
                getSafePosition(
                    area
                )

            if pos and
            #normalPool > 0 then

                local npcName =
                    normalPool[
                        math.random(
                            #normalPool
                        )
                    ]

                spawnNPC(
                    npcName,
                    pos
                )
            end
        end
    end

    InvasionSystem.totalWaveNpcs =
        #InvasionSystem.alive

    print("[Invasion] Wave " ..
        InvasionSystem.wave ..
        " spawned with " ..
        #InvasionSystem.alive ..
        " NPCs."
    )

    addEvent(function()

        if InvasionSystem.active then
            InvasionSystem.broadcastWaveProgress()
        end

    end, 3000)

    addEvent(checkWaveStatus, 2000, InvasionSystem.wave)

    return true
end

-- =====================================================
-- NEXT WAVE
-- =====================================================
function nextWave()
    local faction = InvasionFactions[InvasionSystem.faction]
    local currentWave = InvasionSystem.wave

    if not InvasionSystem.active
    or currentWave >= #faction.waves then

        doBroadcastMessage("Invasion finished!")

        setGlobalStorageValue(INVASION_STORAGE_ACTIVE, 0)
        setGlobalStorageValue(INVASION_STORAGE_WAVE, 0)
        setGlobalStorageValue(INVASION_STORAGE_DIFFICULTY, 100)
        setGlobalStorageValue(INVASION_STORAGE_FACTION, 0)
        InvasionSystem.active = false;

        return false
    end

    InvasionSystem.wave = InvasionSystem.wave + 1

    -- sincroniza com NPCs
    setGlobalStorageValue(
        INVASION_STORAGE_WAVE,
        InvasionSystem.wave
    )

    print(string.format(
        "[NEXT WAVE] wave=%d",
        InvasionSystem.wave
    ))

    doBroadcastMessage("More enemies are invading!")

    addEvent(spawnWave, 3000)

    return true
end

-- =====================================================
-- STOP
-- =====================================================
function stopInvasion()

    setGlobalStorageValue(INVASION_STORAGE_ACTIVE, 0)
    setGlobalStorageValue(INVASION_STORAGE_WAVE, 0)
    setGlobalStorageValue(INVASION_STORAGE_DIFFICULTY, 100)
    setGlobalStorageValue(INVASION_STORAGE_FACTION, 0)

    InvasionSystem.active = false;

    doBroadcastMessage("Invasion stopped.")
end

-- =====================================================
-- WAVE CHECK
-- =====================================================
function checkWaveStatus(waveId)

    if not InvasionSystem.active then
        return true
    end

    if waveId ~= InvasionSystem.wave then
        return true
    end

    local previousAlive =
        #InvasionSystem.alive

    local alive = {}

    for _, id in ipairs(
        InvasionSystem.alive
    ) do

        if isCreature(id) then
            table.insert(
                alive,
                id
            )
        end
    end

    InvasionSystem.alive =
        alive

    if #alive < previousAlive then
        InvasionSystem.broadcastWaveProgress()
    end

    if #alive == 0 then
        doBroadcastMessage("Wave " .. InvasionSystem.wave .. " defeated!")
        nextWave()
        return true
    end

    addEvent(checkWaveStatus, 2000, InvasionSystem.wave)
    return true
end