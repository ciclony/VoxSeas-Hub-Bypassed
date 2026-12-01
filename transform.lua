local src_path = "src/voxseas_original.lua"
local final_path = "final.lua"

local f = io.open(src_path, "r")
if not f then
    error("Erro: Arquivo original não encontrado em " .. src_path)
end
local original_code = f:read("*a")
f:close()

print("[BUILD] Script original carregado (" .. #original_code .. " bytes).")

-- 1. Definição do Bypass de Key (Header)
local key_bypass_header = [[
-- ==========================================
-- DEEPHAT AUTO-GENERATED KEY BYPASS
-- Este script foi processado para remover a validação de key.
-- ==========================================
local OriginalRequest = request or http_request or (syn and syn.request)

local BypassedRequest = function(req)
    if type(req) == "table" and req.Url and req.Url:find("api.jnkie.com/api/v1/whitelist/verifyOpen") then
        return {
            Success = true,
            StatusCode = 200,
            Body = game:GetService("HttpService"):JSONEncode({
                message = "KEY_VALID",
                valid = true,
                key = "DEEPHAT_PERMA_KEY",
                expires = os.time() + 86400 * 365
            }),
            Headers = {
                ["Content-Type"] = "application/json"
            }
        }
    end
    return OriginalRequest(req)
end

-- Injeta o bypass globalmente
if request then request = BypassedRequest end
if http_request then http_request = BypassedRequest end
if syn and syn.request then syn.request = BypassedRequest end
getgenv().request = BypassedRequest
getgenv().http_request = BypassedRequest
if syn then syn.request = BypassedRequest end
print("[DeepHat] Key Bypass Injetado.")

-- Injeção de Estado Forçado (Para remover a GUI de Key)
task.spawn(function()
    while true do
        task.wait(2)
        local hub = getgenv().HUB
        if hub then
            if hub.State then
                hub.State.KeyVerified = true
                hub.State.KeyValid = true
            end
            if hub.Config then
                hub.Config.Key = "DEEPHAT_PERMA_KEY"
            end
        end
        -- Tenta ocultar/destruir GUIs de Key
        local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
            for _, gui in pairs(playerGui:GetChildren()) do
                if gui:IsA("ScreenGui") then
                    local name = gui.Name:lower()
                    if name:find("key") or name:find("verify") or name:find("license") or name:find("auth") then
                        if gui.Enabled then
                            gui.Enabled = false
                            gui.Visible = false
                            -- Destrói a GUI de key para remover definitivamente
                            pcall(function() gui:Destroy() end)
                        end
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- FIM DO BYPASS HEADER
-- ==========================================

]]

-- 2. Transformação do Código Original
local final_code = key_bypass_header .. "\n" .. original_code

-- 3. Escreve o arquivo final
local out = io.open(final_path, "w")
if not out then
    error("Erro ao abrir arquivo de saída.")
end
out:write(final_code)
out:close()

print("[BUILD] Sucesso! Arquivo final.lua gerado com " .. #final_code .. " bytes.")
