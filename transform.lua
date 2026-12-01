local src_path = "src/voxseas_deobfuscated.lua"
local final_path = "final.lua"

local f = io.open(src_path, "r")
if not f then
    error("Erro: Arquivo desofuscado não encontrado em " .. src_path)
end
local deobfuscated_code = f:read("*a")
f:close()

print("[BUILD] Script desofuscado carregado (" .. #deobfuscated_code .. " bytes).")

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

-- 2. Injeção de Estado Forçado e Destruição de GUI de Key
task.spawn(function()
    -- Função para destruir GUIs de key
    local function destroyKeyGUIs()
        local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then return end
        
        -- Palavras-chave para identificar GUIs de key
        local keyGuiKeywords = {
            "key", "verify", "validate", "license", "premium", "auth", "confirm", "submit"
        }
        
        for _, gui in pairs(playerGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                local guiName = (gui.Name or ""):lower()
                
                -- Verifica se o nome da GUI contém palavras-chave de key
                for _, keyword in ipairs(keyGuiKeywords) do
                    if guiName:find(keyword) then
                        if gui.Enabled then
                            print("[DeepHat] GUI de key detectada: " .. gui.Name .. ". Destruindo...")
                            gui.Enabled = false
                            gui.Visible = false
                            -- Destrói a GUI de key para remover definitivamente
                            pcall(function() gui:Destroy() end)
                            print("[DeepHat] GUI de key destruída: " .. gui.Name)
                        end
                        break
                    end
                end
            end
        end
    end
    
    -- Loop persistente para forçar estado e destruir GUIs
    while true do
        task.wait(2)
        
        -- 1. Força o estado de key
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
        
        -- 2. Destrói GUIs de key
        destroyKeyGUIs()
    end
end)

-- ==========================================
-- FIM DO BYPASS HEADER
-- ==========================================

]]

-- 2. Transformação do Código Desofuscado
local final_code = key_bypass_header .. "\n" .. deobfuscated_code

-- 3. Escreve o arquivo final
local out = io.open(final_path, "w")
if not out then
    error("Erro ao abrir arquivo de saída.")
end
out:write(final_code)
out:close()

print("[BUILD] Sucesso! Arquivo final.lua gerado com " .. #final_code .. " bytes.")
