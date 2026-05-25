local STORAGE_NPC_SUMMON = 987654321

local usedPokemons = {}
local targetPlayer = nil
local startedBattle = false
local lastSupportAction = 0


local function getClosestPlayer()
    local spectators =
        getSpectators(
            getCreaturePosition(getNpcId()),
            8,
            8,
            false
        )

    if spectators then
        for _, pid in pairs(spectators) do
            if isPlayer(pid) then
                return pid
            end
        end
    end

    return nil
end

local function getInvasionMultiplier()
    local active =
        getGlobalStorageValue(INVASION_STORAGE_ACTIVE)

    local wave =
        getGlobalStorageValue(INVASION_STORAGE_WAVE)

    local cityDifficulty =
        getGlobalStorageValue(INVASION_STORAGE_DIFFICULTY)

    if active ~= 1 then
        return 1
    end

    if wave < 1 then
        wave = 1
    end

    if cityDifficulty < 1 then
        cityDifficulty = 100
    end

    cityDifficulty = cityDifficulty / 100

    local waveScale =
        1 + ((wave - 1) * 0.15)

    local multiplier =
        cityDifficulty * waveScale

    return multiplier
end

function applyInvasionScale(cid, multiplier)
    if not isCreature(cid) then
        return false
    end

    -- ===== VIDA =====
    local baseHp = getCreatureMaxHealth(cid)
    local scaledHp = math.floor(baseHp * multiplier)

    setCreatureMaxHealth(cid, scaledHp)
    doCreatureAddHealth(cid, scaledHp)

    -- ===== STATUS =====
    local offense = tonumber(getOffense(cid)) or 0
    local defense = tonumber(getDefense(cid)) or 0
    local vitality = tonumber(getVitality(cid)) or 0
    local specialAttack = tonumber(getSpecialAttack(cid)) or 0

    local scaledOffense = math.floor(offense * multiplier)
    local scaledDefense = math.floor(defense * multiplier)
    local scaledVitality = math.floor(vitality * multiplier)
    local scaledSpecialAttack = math.floor(specialAttack * multiplier)

    setPlayerStorageValue(cid, 1001, scaledOffense)
    setPlayerStorageValue(cid, 1002, scaledDefense)
    setPlayerStorageValue(cid, 1004, scaledVitality)
    setPlayerStorageValue(cid, 1005, scaledSpecialAttack)

    doRegainSpeed(cid)

    return true
end

local function createInvasionPokemon(poke)
    local summon = doCreateMonsterNick(
        getNpcId(),
        poke,
        poke,
        getClosestFreeTile(
            getNpcId(),
            getCreaturePosition(getNpcId())
        ),
        true
    )

    if not summon then
        return false
    end

    -- impede adjustWildPoke
    setPlayerStorageValue(
        summon,
        STORAGE_NPC_SUMMON,
        1
    )

    local multiplier =
        getInvasionMultiplier()

    -- espera spawn finalizar
    addEvent(function()

        if not isCreature(summon) then
            return
        end

        applyInvasionScale(
            summon,
            multiplier
        )

    end, 50)

    return summon
end

function getCurrentInvasionFaction()
    local storageFaction =
        getGlobalStorageValue(
            INVASION_STORAGE_FACTION
        )

    for key, faction in pairs(
        InvasionFactions
    ) do
        if faction.id ==
            storageFaction then

            return faction
        end
    end

    return nil
end

local function getNpcPokemonPool()
    local faction =
        getCurrentInvasionFaction()

    if not faction then
        print(
            "[INV NPC] No faction found"
        )
        return nil
    end

    local npcName =
        getNpcName()

    local npcConfig =
        faction.npcs[npcName]

    if not npcConfig then
        print(string.format(
            "[INV NPC] NPC '%s' not found in faction",
            npcName
        ))
        return nil
    end

    return npcConfig.pokemons
end

local function summonNextPokemon()
    local pokemonPool =
        getNpcPokemonPool()

    if not pokemonPool then
        print(
            "[INV NPC] Missing pokemonPool for " ..
            getNpcName()
        )
        return false
    end

    for _, poke in ipairs(
        pokemonPool
    ) do

        if not isInArray(
            usedPokemons,
            poke
        ) then

            local summon =
                createInvasionPokemon(
                    poke
                )

            if summon then
                table.insert(
                    usedPokemons,
                    poke
                )

                if targetPlayer then
                    selfAttackedCreature(
                        targetPlayer
                    )
                end

                return true
            end
        end
    end

    return false
end

local function getLowestHealthAlly()

    local npcPos =
        getThingPos(getNpcId())

    local spectators =
        getSpectators(
            npcPos,
            8,
            8,
            false
        )

    if not spectators then
        return nil
    end

    local lowest = nil
    local lowestPercent = 100

    for _, cid in ipairs(spectators) do

        if isCreature(cid) and
           getPlayerStorageValue(
                cid,
                STORAGE_NPC_SUMMON
           ) == 1 then

            local hp =
                getCreatureHealth(cid)

            local maxHp =
                getCreatureMaxHealth(cid)

            if maxHp > 0 then

                local percent =
                    (hp / maxHp) * 100

                if percent < lowestPercent then
                    lowest = cid
                    lowestPercent = percent
                end
            end
        end
    end

    return lowest, lowestPercent
end

local function healTarget(target)

    if not isCreature(target) then
        return false
    end

    local min =
        getCreatureMaxHealth(target) * 0.45

    local max =
        getCreatureMaxHealth(target) * 0.70

    local amount =
        math.random(min, max)

    doCreatureAddHealth(
        target,
        amount
    )

    doSendMagicEffect(
        getThingPos(target),
        132
    )

    doSendAnimatedText(
        getThingPos(target),
        "+" .. amount,
        65
    )

    return true
end

local function supportUsePotion(target)

    if not isCreature(target) then
        return false
    end

    local percent =
        (getCreatureHealth(target) /
        getCreatureMaxHealth(target))
        * 100

    local amount = 0
    local potionName = "Potion"

    if percent <= 20 then
        amount = 30000
        potionName = "Hyper Potion"

    elseif percent <= 45 then
        amount = 15000
        potionName = "Great Potion"

    else
        amount = 5000
        potionName = "Super Potion"
    end

    doCreatureSay(
        getNpcId(),
        getCreatureName(target) ..
        ", take this " ..
        potionName .. "!",
        TALKTYPE_MONSTER
    )

    doCreatureAddHealth(
        target,
        amount
    )

    doSendMagicEffect(
        getThingPos(target),
        14
    )

    doSendAnimatedText(
        getThingPos(target),
        potionName .. "!",
        COLOR_RED
    )

    print(string.format(
        "[MEDIC] %s used %s on %s (+%d HP)",
        getCreatureName(getNpcId()),
        potionName,
        getCreatureName(target),
        amount
    ))

    return true
end

local function getNpcConfig()

    local faction =
        getCurrentInvasionFaction()

    if not faction then
        return nil
    end

    return faction.npcs[
        getNpcName()
    ]
end

function onThink()

    local npcId = getNpcId()
    local summons =
        getCreatureSummons(npcId)

    if not startedBattle then
        targetPlayer =
            getClosestPlayer()

        if targetPlayer and
            isPlayer(targetPlayer) then

            startedBattle = true
            selfFocus(targetPlayer)
        end
    end

    if startedBattle then

        if not isPlayer(
            targetPlayer
        ) then

            targetPlayer = nil
            startedBattle = false
            selfFocus(0)

            return true
        end
        if #summons == 0 then

            local hasMore =
                summonNextPokemon()

            if not hasMore then
                print(string.format(
                    "[INV NPC] %s defeated",
                    getCreatureName(npcId)
                ))

                doRemoveCreature(
                    npcId
                )
            end
        else
            local summon =
                summons[1]

            local playerSummons =
                getCreatureSummons(
                    targetPlayer
                )

            -- se player tiver poke, ataca o poke
            if #playerSummons > 0 then

                selfAttackedCreature(
                    playerSummons[1]
                )

            -- senão ataca o player
            else

                selfAttackedCreature(
                    targetPlayer
                )
            end
        end
    end

    local npcConfig =
        getNpcConfig()

    if npcConfig and
    npcConfig.support then

        -- cooldown do medic
        if os.time() - lastSupportAction < 5 then
            return true
        end

        local ally, hp =
            getLowestHealthAlly()

        -- só cura aliado realmente machucado
        if ally and hp < 55 then

            lastSupportAction = os.time()

            -- chance menor de agir
            if math.random(1,100) <= 20 then
                supportUsePotion(ally)
            else
                healTarget(ally)
            end
        end

        return true
    end

    return true
end