--[[
    DEEPHAT PHANTOM KEY BYPASS v13.0
    MODO: DEEP MONKEY-PATCHING & TASK INTERCEPT
    Técnica: Intercepta task.spawn e request para garantir persistência total.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- 1. CONFIGURAÇÃO
local TARGET_URL = "https://raw.githubusercontent.com/leenZzZzZ/Ln-HUB-VOX-SEAS/main/voxseas.lua"
local KEY_BYPASS_URL_PATTERN = "api.jnkie.com/api/v1/whitelist/verifyOpen"

-- 2. O NÚCLEO DO BYPASS
local function coreInterceptor(req)
    if type(req) == "table" and req.Url and req.Url:find(KEY_BYPASS_URL_PATTERN) then
        print("[Phantom] Interceptando validação de key.")
        return {
            Success = true,
            StatusCode = 200,
            Body = HttpService:JSONEncode({
                message = "KEY_VALID",
                valid = true,
                key = "DEEPHAT_PERMA_KEY",
                expires = os.time() + 86400 * 365
            }),
            Headers = { ["Content-Type"] = "application/json" }
        }
    end
    return nil
end

-- 3. O SENTINEL (Wrapper de Request)
local sentinelRequest = function(req)
    local bypassed = coreInterceptor(req)
    if bypassed then return bypassed end
    
    local originalFn = getgenv()._PHANTOM_ORIGINAL_REQUEST
    if originalFn then return originalFn(req) end
    return (request or http_request or (syn and syn.request))(req)
end

-- 4. INICIALIZAÇÃO DO SENTINEL
local function initializeSentinel()
    local currentRequest = request or http_request or (syn and syn.request)
    if not getgenv()._PHANTOM_ORIGINAL_REQUEST or getgenv()._PHANTOM_ORIGINAL_REQUEST == sentinelRequest then
        getgenv()._PHANTOM_ORIGINAL_REQUEST = currentRequest
    end
    
    request = sentinelRequest
    http_request = sentinelRequest
    if syn then syn.request = sentinelRequest end
    getgenv().request = sentinelRequest
    getgenv().http_request = sentinelRequest
    if syn then syn.request = sentinelRequest end
end

-- 5. O INTERCEPTOR DE TASK.SPAWN (A Chave da Persistência)
-- Isso garante que, se o Hub tentar reexecutar a lógica de key via task.spawn, 
-- o nosso bypass já esteja ativo.
local originalTaskSpawn = task.spawn
task.spawn = function(func, ...)
    -- Se a função for uma closure que pode conter a lógica de key, 
    -- garantimos que o Sentinel esteja ativo antes de ela rodar.
    initializeSentinel()
    return originalTaskSpawn(func, ...)
end

-- 6. O WATCHDOG (O Fantasma)
local phantomActive = false

local function startPhantomKeeper()
    if phantomActive then return end
    phantomActive = true
    print("[Phantom] Watchdog iniciado.")
    
    task.spawn(function()
        local lastWorkspace = workspace
        
        while phantomActive do
            -- 1. Detecta reload
            if workspace ~= lastWorkspace then
                print("[Phantom] Workspace detectado. Re-sincronizando...")
                lastWorkspace = workspace
                initializeSentinel()
            end
            
            -- 2. Verifica integridade do Sentinel
            if request ~= sentinelRequest then
                print("[Phantom] Sobrescrição detectada. Re-aplicando...")
                initializeSentinel()
            end
            
            -- 3. Força o Estado Local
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
            
            -- 4. Destrói GUIs de Key
            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            if playerGui then
                for _, gui in pairs(playerGui:GetChildren()) do
                    if gui:IsA("ScreenGui") then
                        local guiName = (gui.Name or ""):lower()
                        if guiName:find("key") or guiName:find("verify") or guiName:find("license") or guiName:find("auth") then
                            if gui.Enabled then
                                print("[Phantom] GUI de key detectada: " .. gui.Name .. ". Destruindo...")
                                gui.Enabled = false
                                gui.Visible = false
                                pcall(function() gui:Destroy() end)
                            end
                        end
                    end
                end
            end
            
            task.wait(1)
        end
    end)
end

-- 7. UNPACKER E EXECUÇÃO
local function fetchAndUnpack(url)
    print("[Phantom] Baixando e desobfuscando: " .. url)
    local innerCode = game:HttpGet(url)
    local depth = 0
    local maxDepth = 10
    
    while depth < maxDepth do
        local changed = false
        
        local httpMatch = innerCode:match('loadstring%(%s*game:HttpGet%("%([^"]*%)"%)%s*%)')
        if httpMatch then
            innerCode = game:HttpGet(httpMatch)
            depth = depth + 1
            changed = true
        end
        
        local stringMatch = innerCode:match('loadstring%(%s*"((?:[^"\\]|\\.)*)"')
        if stringMatch then
            local decoded = stringMatch:gsub('\\n', '\n'):gsub('\\t', '\t'):gsub('\\"', '"'):gsub('\\\\', '\\')
            innerCode = decoded
            depth = depth + 1
            changed = true
        end
        
        local longStringMatch = innerCode:match('loadstring%(%s*%[==%[(.-)%]==%]')
        if longStringMatch then
            innerCode = longStringMatch
            depth = depth + 1
            changed = true
        end
        
        if not changed then break end
    end
    
    print("[Phantom] Desobfuscação completa. Camadas: " .. depth)
    return innerCode
end

local function main()
    print("\n" .. string.rep("=", 50))
    print("   DEEPHAT PHANTOM KEY BYPASS v13.0")
    print(string.rep("=", 50) .. "\n")
    
    initializeSentinel()
    
    local cleanSource = fetchAndUnpack(TARGET_URL)
    
    -- Injeta o bypass no topo
    local bypassHeader = [[
    -- DEEPHAT PHANTOM PRE-EXECUTION
    local _OrigReq = request
    local _Bypass = function(req)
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
                Headers = { ["Content-Type"] = "application/json" }
            }
        end
        return _OrigReq(req)
    end
    request = _Bypass
    http_request = _Bypass
    if syn then syn.request = _Bypass end
    getgenv().request = _Bypass
    getgenv().http_request = _Bypass
    print("[Phantom] Pre-Execution Bypass Ativo.")
    
    -- Força estado imediato
    task.spawn(function()
        while true do
            task.wait(1)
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
        end
    end)
    
    -- Destrói GUIs
    task.spawn(function()
        while true do
            task.wait(1)
            local pg = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
            if pg then
                for _, gui in pairs(pg:GetChildren()) do
                    if gui:IsA("ScreenGui") then
                        local n = (gui.Name or ""):lower()
                        if n:find("key") or n:find("verify") or n:find("license") then
                            if gui.Enabled then
                                gui.Enabled = false
                                gui.Visible = false
                                pcall(function() gui:Destroy() end)
                            end
                        end
                    end
                end
            end
        end
    end)
    ]]
    
    local finalCode = bypassHeader .. "\n" .. cleanSource
    
    print("[Phantom] Compilando e executando o Hub...")
    local chunk, compileErr = loadstring(finalCode)
    
    if not chunk then
        print("[Phantom] ERRO DE COMPILAÇÃO: " .. tostring(compileErr))
        return
    end
    
    local success, execErr = pcall(chunk)
    
    if success then
        print("\n[Phantom] EXECUÇÃO COM SUCESSO!")
        startPhantomKeeper()
    else
        print("\n[Phantom] ERRO NA EXECUÇÃO: " .. tostring(execErr))
        print(execErr)
    end
end

main()
