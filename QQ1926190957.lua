local BASE_MAIN = "https://raw.githubusercontent.com/FengYu-X/_Hub_/refs/heads/X/"

local BASE_GAME = "https://raw.githubusercontent.com/FengYu-X/Max/refs/heads/X/"

local MAIN_SCRIPT = "Main.lua"

local SCRIPTS = {
    [18687417158] = "fsk.lua",

local function build(base, name)
    if base == nil or base == "" then
        return nil
    end
    if base:sub(-1) ~= "/" then
        base = base .. "/"
    end
    return base .. name
end

local placeId  = game.PlaceId
local fileName = SCRIPTS[placeId]
local isMain   = false

local url
if fileName then
    url = build(BASE_GAME, fileName) or build(BASE_MAIN, fileName)
    print("[Loader] PlaceId 命中: " .. tostring(placeId) .. " -> " .. fileName)
else
    fileName = MAIN_SCRIPT
    isMain   = true
    url = build(BASE_MAIN, MAIN_SCRIPT)
    print("[Loader] PlaceId 未命中: " .. tostring(placeId) .. " -> 直接走主脚本 " .. fileName)
end

if not url then
    warn("[Loader] 链接为空，无法下载: " .. fileName)
    return
end

local function download(target)
    local nocache = target .. "?t=" .. tostring(math.floor(os.time() or tick()))
    local ok, content = pcall(function()
        return game:HttpGet(nocache)
    end)
    if ok and content and #content > 0 then
        return content
    end

    local ok2, content2 = pcall(function()
        return game:HttpGet(target)
    end)
    if ok2 and content2 and #content2 > 0 then
        return content2
    end

    return nil
end

print("[Loader] 下载: " .. url)
local scriptContent = download(url)

if not scriptContent then
    warn("[Loader] 下载失败: " .. url)
    if isMain then
        warn("[Loader] 主脚本下载失败，检查 BASE_MAIN 和 MAIN_SCRIPT 是否正确")
    end
    return
end

local compiler = loadstring or load
local fn, err = compiler(scriptContent)
if not fn then
    warn("[Loader] 编译失败: " .. tostring(err))
    return
end

print("[Loader] 开始执行: " .. fileName)

local ok, runErr = pcall(fn)
if not ok then
    warn("[Loader] 脚本运行出错: " .. tostring(runErr))
end
