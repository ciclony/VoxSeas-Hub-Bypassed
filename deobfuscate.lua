-- LURAPH V15 DEOBFUSCATOR (Simplified for GitHub Actions)
-- Baseado em: https://github.com/larpcorrupt/luraph-v15-v14.x-deobfuscator

local src_path = "src/voxseas_original.lua"
local deobf_path = "src/voxseas_deobfuscated.lua"

local f = io.open(src_path, "r")
if not f then
    error("Erro: Arquivo original não encontrado em " .. src_path)
end
local original_code = f:read("*a")
f:close()

print("[DEOBF] Script original carregado (" .. #original_code .. " bytes).")

-- Verifica se é Luraph
if not original_code:find("^%s*return%s+setmetatable", 1) then
    print("[DEOBF] Código não parece ser Luraph. Usando código original.")
    local out = io.open(deobf_path, "w")
    out:write(original_code)
    out:close()
    return
end

print("[DEOBF] Detectado Luraph Obfuscator. Iniciando desofuscação...")

-- Executa o código do Luraph para obter a tabela de bytecode
local ok, luraph_table = pcall(function()
    return loadstring(original_code)()
end)

if not ok then
    print("[DEOBF] Erro ao executar Luraph: " .. tostring(luraph_table))
    -- Fallback: usa o código original
    local out = io.open(deobf_path, "w")
    out:write(original_code)
    out:close()
    return
end

print("[DEOBF] Tabela do Luraph obtida. Tipo: " .. type(luraph_table))

-- O Luraph v15 retorna uma tabela com a chave 'd' (function) e outras chaves
-- A função principal está em luraph_table.d
local main_func = luraph_table.d
if not main_func then
    print("[DEOBF] Função principal não encontrada em 'd'. Tentando outras chaves...")
    for k, v in pairs(luraph_table) do
        if type(v) == "function" then
            main_func = v
            print("[DEOBF] Função encontrada em: " .. tostring(k))
            break
        end
    end
end

if not main_func then
    print("[DEOBF] Nenhuma função encontrada na tabela do Luraph.")
    local out = io.open(deobf_path, "w")
    out:write(original_code)
    out:close()
    return
end

print("[DEOBF] Função principal encontrada. Gerando código desofuscado...")

-- Gera o código desofuscado usando string.dump
local dumped_code, err = string.dump(main_func)
if not dumped_code then
    print("[DEOBF] Erro ao fazer string.dump: " .. tostring(err))
    local out = io.open(deobf_path, "w")
    out:write(original_code)
    out:close()
    return
end

print("[DEOBF] Código desofuscado gerado com sucesso (" .. #dumped_code .. " bytes).")

-- Escreve o código desofuscado
local out = io.open(deobf_path, "w")
if not out then
    error("Erro ao abrir arquivo de saída.")
end
out:write(dumped_code)
out:close()
print("[DEOBF] Sucesso! Arquivo src/voxseas_deobfuscated.lua gerado.")
