-- DevilX loader: script first, then the logo, then start
local BASE = "https://raw.githubusercontent.com/refore-death/Scripts/main"
local SCRIPT_URL = BASE .. "/animations.vis"
local LOGO_URL = BASE .. "/devilx_logo.png"
local LOGO_FILE = "devilx_logo.png" -- the script reads this exact name

local function fetch(url)
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and #body > 0 then return body end
    return nil, tostring(body)
end

local function isPng(data)
    return type(data) == "string"
        and data:sub(1, 8) == "\137PNG\r\n\26\n"
        and data:sub(-8) == "IEND\174B`\130"
end

-- 1. script
local source, err = fetch(SCRIPT_URL)
if not source then
    warn("[DevilX loader] script download failed: " .. tostring(err))
    return
end
local chunk, compileError = loadstring(source, "=DevilX")
if not chunk then
    warn("[DevilX loader] script did not compile: " .. tostring(compileError))
    return
end

-- 2. logo: any failure here only means the text logo is shown
if type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" then
    local ok, problem = pcall(function()
        if isfile(LOGO_FILE) and isPng(readfile(LOGO_FILE)) then return end
        local data, why = fetch(LOGO_URL)
        if not isPng(data) then error(why or "response is not a complete PNG", 0) end
        writefile(LOGO_FILE, data)
    end)
    if not ok then warn("[DevilX loader] logo skipped: " .. tostring(problem)) end
end

-- 3. start
chunk()
