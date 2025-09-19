local function sendStatusToDiscord()
    local players = GetPlayers()
    local playerCount = #players
    local maxPlayers = GetConvarInt("sv_maxclients", 32)

    local embed = {
        username = Config.BotName,
        embeds = {{
            title = "🟢 " .. Config.ServerName .. " is Online",
            description = string.format("**Players:** %d/%d", playerCount, maxPlayers),
            color = Config.EmbedColor,
            footer = {
                text = os.date("Last updated: %d %b %Y at %H:%M:%S")
            }
        }}
    }

    PerformHttpRequest(Config.WebhookURL, function(err, text, headers) end, "POST", json.encode(embed), {
        ["Content-Type"] = "application/json"
    })
end

-- Send status on server start
AddEventHandler("onResourceStart", function(resource)
    if resource == GetCurrentResourceName() then
        sendStatusToDiscord()
    end
end)

-- Send status periodically
Citizen.CreateThread(function()
    while true do
        sendStatusToDiscord()
        Citizen.Wait(Config.UpdateInterval)
    end
end)