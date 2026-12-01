local src_path = "src/voxseas_deobfuscated.lua"
local final_path = "final.lua"

local f = io.open(src_path, "r")
if not f then
    error("Erro: Arquivo desofuscado não encontrado em " .. src_path)
end
local deobfuscated_code = f:read("*a")
f:close()

print("[BUILD] Script desofuscado carregado (" .. #deobfuscated_code .. " bytes).")

-- 1. Verifica se o código já tem o bypass
if deobfuscated_code:find("DEEPHAT AUTO-GENERATED KEY BYPASS") then
    print("[BUILD] Bypass já presente no código. Pulando injeção.")
    local out = io.open(final_path, "w")
    if not out then
        error("Erro ao abrir arquivo de saída.")
    end
    out:write(deobfuscated_code)
    out:close()
    print("[BUILD] Sucesso! Arquivo final.lua gerado com " .. #deobfuscated_code .. " bytes.")
    return
end

-- 2. Injeta o bypass no topo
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

]]

local final_code = key_bypass_header .. "\n" .. deobfuscated_code

-- 3. Escreve o arquivo final
local out = io.open(final_path, "w")
if not out then
    error("Erro ao abrir arquivo de saída.")
end
out:write(final_code)
out:close()

print("[BUILD] Sucesso! Arquivo final.lua gerado com " .. #final_code .. " bytes.")
