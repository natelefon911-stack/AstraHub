-- language: Lua, file: astrahub_loader_all.lua, target: Roblox (Luau / Delta mobile)
-- Единый лоадер: Doors, Evade, Ink Game, 99 Nights, Studlands, VD, Forsaken.
-- 99 Nights лобби (79546208627805) — уведомление, не кик.
-- Любой другой плейс — кик "get out!".

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local StarterGui = game:GetService("StarterGui")

local BASE = "https://raw.githubusercontent.com/natelefon911-stack/AstraHub/refs/heads/main/"

local PLACES = {
    [6839171747] = {
        name = "Doors",
        url = BASE .. "AstraHub.lua",
    },
    [9872472334] = {
        name = "Evade",
        url = BASE .. "AstraHub_E3.lua",
    },
    [125009265613167] = {
        name = "Ink Game",
        url = BASE .. "AstraHub_InkGame_v6.lua",
    },
    [126509999114328] = {
        name = "99 Nights",
        url = BASE .. "AstraHub_99NightsInTheForest.lua",
    },
    [12337261447] = {
        name = "Studlands",
        url = BASE .. "AstraHub_StudLands_v2.lua",
    },
    [93978595733734] = {
        name = "Violence District",
        url = BASE .. "AstraHub_Vd_V3.lua",
    },
    [18687417158] = {
        name = "Forsaken",
        url = BASE .. "AstraHub_Forsaken_V2.lua",
    },
}

local NIGHTS_LOBBY_ID = 79546208627805
local KICK_MESSAGE = "get out!"

-- ── 99 NIGHTS: ЛОББИ ───────────────────────────────────────────────────────
if game.PlaceId == NIGHTS_LOBBY_ID then
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "AstraHub | 99 Nights",
            Text = "Заходи в игру — хаб загрузится автоматически. [Сейчас ты в лобби]",
            Duration = 10,
        })
    end)
    return
end

-- ── ГЕЙТ ───────────────────────────────────────────────────────────────────
local target = PLACES[game.PlaceId]
if not target then
    task.wait(0.1)
    LocalPlayer:Kick(KICK_MESSAGE)
    return
end

local function fetch(url)
    local src = nil
    pcall(function() src = game:HttpGet(url) end)
    if not src or src == "" or src:match("404: Not Found") then
        local req = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
        if req then
            pcall(function()
                local res = req({ Url = url, Method = "GET" })
                if res and res.Body and res.Body ~= "" and not res.Body:match("404: Not Found") then
                    src = res.Body
                end
            end)
        end
    end
    return src
end

task.defer(function()
    local src = fetch(target.url)
    if not src or src == "" then
        warn(("[AstraHub] не загрузился хаб для %s (%s)"):format(target.name, target.url))
        return
    end
    local chunk, err = loadstring(src)
    if not chunk then
        warn("[AstraHub] ошибка компиляции: " .. tostring(err))
        return
    end
    local ok, runErr = pcall(chunk)
    if not ok then
        warn("[AstraHub] ошибка выполнения: " .. tostring(runErr))
    end
end)
