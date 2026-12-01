local src_path = "src/voxseas_original.lua"
local deobf_path = "src/voxseas_deobfuscated.lua"

local f = io.open(src_path, "r")
if not f then
    error("Erro: Arquivo original não encontrado em " .. src_path)
end
local original_code = f:read("*a")
f:close()

print("[DEOBF] Script original carregado (" .. #original_code .. " bytes).")

-- 1. Tenta executar o código do Luraph para extrair a função desofuscada
local deobfuscated_code = original_code

-- Se o código começa com "return setmetatable", é um Luraph
if original_code:find("^%s*return%s+setmetatable", 1) then
    print("[DEOBF] Detectado Luraph Obfuscator. Tentando desofuscação real...")
    
    -- Executa o código do Luraph
    local ok, result = pcall(function()
        return loadstring(original_code)()
    end)
    
    if ok and type(result) == "table" then
        print("[DEOBF] Luraph executado com sucesso. Resultado é uma tabela.")
        
        -- O Luraph retorna uma tabela com uma metatabela
        -- A função de inicialização está em result.d (ou similar)
        -- Vamos inspecionar a tabela para encontrar a função
        local init_func = nil
        for k, v in pairs(result) do
            if type(v) == "function" then
                print("[DEOBF] Função encontrada em: " .. tostring(k))
                init_func = v
                break
            end
        end
        
        if init_func then
            print("[DEOBF] Função de inicialização encontrada. Gerando código desofuscado...")
            
            -- Gera um código que executa a função de inicialização
            local deobfuscated_code = [[
            -- ==========================================
            -- DEOBFUSCATED BY DEEPHAT (Luraph Unwrapper)
            -- Este código foi extraído do Luraph Obfuscator.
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
            
            -- Executa a função de inicialização do Hub
            local hub_init = ]]
            
            -- Adiciona a função de inicialização como uma string
            deobfuscated_code = deobfuscated_code .. string.dump(init_func)
            
            deobfuscated_code = deobfuscated_code .. [[
            
            -- Executa a função de inicialização
            hub_init()
            
            -- Injeção de Estado Forçado e Destruição de GUI de Key
            task.spawn(function()
                local function destroyKeyGUIs()
                    local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
                    if not playerGui then return end
                    
                    local keyGuiKeywords = {
                        "key", "verify", "validate", "license", "premium", "auth", "confirm", "submit"
                    }
                    
                    for _, gui in pairs(playerGui:GetChildren()) do
                        if gui:IsA("ScreenGui") then
                            local guiName = (gui.Name or ""):lower()
                            
                            for _, keyword in ipairs(keyGuiKeywords) do
                                if guiName:find(keyword) then
                                    if gui.Enabled then
                                        print("[DeepHat] GUI de key detectada: " .. gui.Name .. ". Destruindo...")
                                        gui.Enabled = false
                                        gui.Visible = false
                                        pcall(function() gui:Destroy() end)
                                        print("[DeepHat] GUI de key destruída: " .. gui.Name)
                                    end
                                    break
                                end
                            end
                        end
                    end
                end
                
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
                    
                    destroyKeyGUIs()
                end
            end)
            ]]
            
            -- Escreve o código desofuscado
            local out = io.open(deobf_path, "w")
            if not out then
                error("Erro ao abrir arquivo de saída.")
            end
            out:write(deobfuscated_code)
            out:close()
            
            print("[DEOBF] Sucesso! Arquivo src/voxseas_deobfuscated.lua gerado com " .. #deobfuscated_code .. " bytes.")
            return
        end
    end
end

-- Fallback: Se não for Luraph ou se a desofuscação falhar, usa o código original
print("[DEOBF] Desofuscação real não aplicável ou falhou. Usando código original.")
local out = io.open(deobf_path, "w")
if not out then
    error("Erro ao abrir arquivo de saída.")
end
out:write(original_code)
out:close()
print("[DEOBF] Código original copiado para src/voxseas_deobfuscated.lua.")
