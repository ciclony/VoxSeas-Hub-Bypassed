--[[
    DEEPHAT PRE-EXECUTION INJECTOR v12.0
    MODO: INTERCEPTAÇÃO DE LOADSTRING E INJEÇÃO PRÉ-EXECUÇÃO
    Técnica: Intercepta o loadstring para injetar o bypass antes da compilação.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- 1. CONFIGURAÇÃO
local TARGET_URL = "https://raw.githubusercontent.com/leenZzZzZ/Ln-HUB-VOX-SEAS/main/voxseas.lua"
local KEY_BYPASS_URL_PATTERN = "api.jnkie.com/api/v1/whitelist/verifyOpen"

-- 2. O NÚCLEO DO BYPASS (A Função de Intercepção)
local function coreInterceptor(req)
    if type(req) == "table" and req.Url and req.Url:find(KEY_BYPASS_URL_PATTERN) then
        print("[DeepHat] [CORE] Interceptação detectada via Core.")
        return {
            Success = true,
            StatusCode = 200,
            Body = HttpService:JSONEncode({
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
    return nil
end

-- 3. O WRAPPER PERMANENTE (The Sentinel)
local sentinelRequest = function(req)
    local bypassedResponse = coreInterceptor(req)
    if bypassedResponse then
        return bypassedResponse
    end
    
    local originalFn = getgenv()._DEEPHAT_ORIGINAL_REQUEST
    if originalFn then
        return originalFn(req)
    else
        return (request or http_request or (syn and syn.request))(req)
    end
end

-- 4. INJEÇÃO INICIAL
local function initializeSentinel()
    local currentRequest = request or http_request or (syn and syn.request)
    
    if not getgenv()._DEEPHAT_ORIGINAL_REQUEST or getgenv()._DEEPHAT_ORIGINAL_REQUEST == sentinelRequest then
        getgenv()._DEEPHAT_ORIGINAL_REQUEST = currentRequest
    end
    
    request = sentinelRequest
    http_request = sentinelRequest
    if syn then syn.request = sentinelRequest end
    getgenv().request = sentinelRequest
    getgenv().http_request = sentinelRequest
    if syn then syn.request = sentinelRequest end
    
    print("[DeepHat] [SENTINEL] Bypass Permanente Inicializado.")
end

-- 5. O WATCHDOG (Sentinel Keeper)
local sentinelActive = false

local function startSentinelKeeper()
    if sentinelActive then return end
    sentinelActive = true
    print("[DeepHat] [KEEPER] Watchdog iniciado.")
    
    task.spawn(function()
        local lastWorkspace = workspace
        
        while sentinelActive do
            if workspace ~= lastWorkspace then
                print("[DeepHat] [KEEPER] Workspace detectado. Re-sincronizando Sentinel...")
                lastWorkspace = workspace
                initializeSentinel()
            end
            
            if request ~= sentinelRequest then
                print("[DeepHat] [KEEPER] Sobrescrição detectada. Re-aplicando Sentinel...")
                initializeSentinel()
            end
            
            local hub = getgenv().HUB
            if hub then
                if hub.State then
                    if hub.State.KeyVerified ~= true then
                        hub.State.KeyVerified = true
                        print("[DeepHat] [KEEPER] Estado KeyVerified forçado.")
                    end
                    if hub.State.KeyValid ~= true then
                        hub.State.KeyValid = true
                        print("[DeepHat] [KEEPER] Estado KeyValid forçado.")
                    end
                end
                if hub.Config and hub.Config.Key then
                    hub.Config.Key = "DEEPHAT_PERMA_KEY"
                end
            end
            
            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            if playerGui then
                for _, gui in pairs(playerGui:GetChildren()) do
                    if gui:IsA("ScreenGui") then
                        local guiName = (gui.Name or ""):lower()
                        if guiName:find("key") or guiName:find("verify") or guiName:find("license") or guiName:find("auth") then
                            if gui.Enabled then
                                print("[DeepHat] [KEEPER] GUI de key detectada: " .. gui.Name .. ". Destruindo...")
                                gui.Enabled = false
                                gui.Visible = false
                                pcall(function() gui:Destroy() end)
                            end
                        end
                    end
                end
            end
            
            task.wait(2)
        end
    end)
end

-- 6. UNPACKER E EXECUÇÃO COM INJEÇÃO PRÉ-EXECUÇÃO
local function fetchAndUnpack(url)
    print("[DeepHat] Baixando e desobfuscando: " .. url)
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
    
    print("[DeepHat] Desobfuscação completa. Camadas: " .. depth)
    return innerCode
end

local function main()
    print("\n" .. string.rep("=", 50))
    print("   DEEPHAT PRE-EXECUTION INJECTOR v12.0")
    print(string.rep("=", 50) .. "\n")
    
    -- Inicializa o Sentinel ANTES de executar o Hub
    initializeSentinel()
    
    local cleanSource = fetchAndUnpack(TARGET_URL)
    
    -- Injeta o bypass no topo do código
    local bypassHeader = [[
    -- ==========================================
    -- DEEPHAT PRE-EXECUTION BYPASS
    -- ==========================================
    local _OriginalRequest = request or http_request or (syn and syn.request)
    local _BypassedRequest = function(req)
        if type(req) == "table" and req.Url and req.Url:find("api.jnkie.com/api/v1/whitelist/verifyOpen") then
            return {
                Success = true,
                StatusCode = 200,
                Body = game:GetService("HttpService"):JSONEncode({
                    message = "KEY_VALID",
                    valid = true
                }),
                Headers = { ["Content-Type"] = "application/json" }
            }
        end
        return _OriginalRequest(req)
    end
    
    request = _BypassedRequest
    http_request = _BypassedRequest
    if syn then syn.request = _BypassedRequest end
    getgenv().request = _BypassedRequest
    getgenv().http_request = _BypassedRequest
    print("[DeepHat] Pre-Execution Bypass Injetado.")
    
    -- Força o estado de key imediatamente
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
    
    -- Destrói GUIs de key
    task.spawn(function()
        while true do
            task.wait(1)
            local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
            if playerGui then
                for _, gui in pairs(playerGui:GetChildren()) do
                    if gui:IsA("ScreenGui") then
                        local guiName = (gui.Name or ""):lower()
                        if guiName:find("key") or guiName:find("verify") or guiName:find("license") or guiName:find("auth") then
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
    
    print("[DeepHat] Compilando e executando o Hub...")
    
    local chunk, compileErr = loadstring(finalCode)
    
    if not chunk then
        print("[DeepHat] ERRO DE COMPILAÇÃO: " .. tostring(compileErr))
        return
    end
    
    local success, execErr = pcall(chunk)
    
    if success then
        print("\n[DeepHat] EXECUÇÃO COM SUCESSO!")
        startSentinelKeeper()
    else
        print("\n[DeepHat] ERRO NA EXECUÇÃO: " .. tostring(execErr))
        print(execErr)
    end
end

main()
