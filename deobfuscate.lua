local src_path = "src/voxseas_original.lua"
local deobf_path = "src/voxseas_deobfuscated.lua"

local f = io.open(src_path, "r")
if not f then
    error("Erro: Arquivo original não encontrado em " .. src_path)
end
local original_code = f:read("*a")
f:close()

print("[DEOBF] Script original carregado (" .. #original_code .. " bytes).")

-- 1. Extrai o código interno se houver loadstring
local inner_code = original_code
local depth = 0
local max_depth = 10

while depth < max_depth do
    local changed = false
    
    -- Padrão 1: loadstring(game:HttpGet("URL"))
    local http_match = inner_code:match('loadstring%(%s*game:HttpGet%("%([^"]*%)"%)%s*%)')
    if http_match then
        print("[DEOBF] Camada " .. (depth + 1) .. ": HttpGet aninhado. Baixando: " .. http_match)
        local http_response = game and game:HttpGet(http_match) or nil
        if http_response then
            inner_code = http_response
            depth = depth + 1
            changed = true
        end
    end
    
    -- Padrão 2: loadstring("CÓDIGO")
    local string_match = inner_code:match('loadstring%(%s*"((?:[^"\\]|\\.)*)"')
    if string_match then
        print("[DEOBF] Camada " .. (depth + 1) .. ": String inline.")
        local decoded = string_match:gsub('\\n', '\n'):gsub('\\t', '\t'):gsub('\\"', '"'):gsub('\\\\', '\\')
        inner_code = decoded
        depth = depth + 1
        changed = true
    end
    
    -- Padrão 3: loadstring([==[CÓDIGO]==])
    local long_string_match = inner_code:match('loadstring%(%s*%[==%[(.-)%]==%]')
    if long_string_match then
        print("[DEOBF] Camada " .. (depth + 1) .. ": Long string.")
        inner_code = long_string_match
        depth = depth + 1
        changed = true
    end
    
    if not changed then break end
end

print("[DEOBF] Desofuscação completa. Camadas: " .. depth)

-- 2. Escreve o código desofuscado
local out = io.open(deobf_path, "w")
if not out then
    error("Erro ao abrir arquivo de saída.")
end
out:write(inner_code)
out:close()

print("[DEOBF] Sucesso! Arquivo src/voxseas_deobfuscated.lua gerado com " .. #inner_code .. " bytes.")
