dofile(getDataDir() .. "lib/invasion_cities_config.lua")
dofile(getDataDir() .. "lib/invasion_factions_config.lua")
dofile(getDataDir() .. "lib/invasion_system.lua")
function onSay(cid, words, param)

    param = string.lower(param or "")

    local args = string.explode(param, " ")
    local action = args[1]

    if action == "start" then

        local faction = string.lower(args[2])
        local city = string.lower(args[3])

        if not faction or not city then
            doPlayerSendCancel(cid, "Use: /invasion start rocket saffron")
            return true
        end

        startInvasion(faction, city)
        return true
    end

    if action == "stop" then
        stopInvasion()
        return true
    end

    if action == "wave" then
        nextWave()
        return true
    end

    doPlayerSendCancel(cid, "Commands: start, stop, wave")
    return true
end