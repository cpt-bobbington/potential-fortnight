local dfpwm = require("cc.audio.dfpwm")
local speaker = peripheral.find("speaker")
local decoder = dfpwm.make_decoder()

-- CONFIG: Change REDSTONE_SIDE if your redstone enters from another side
local REDSTONE_SIDE = "back" -- "top", "bottom", "left", "right", "front", "back"

-- All 6 stops in exact clockwise loop order
local STOPS = {
    { en = "en_sobravia_hq.dfpwm",  it = "it_sob_hq.dfpwm" },       -- 1. Sobravia HQ
    { en = "en_sob_taiga.dfpwm",    it = "it_sob_taiga.dfpwm" },    -- 2. Sobravia Taiga
    { en = "en_aurelia_stn.dfpwm",  it = "it_aurelia.dfpwm" },      -- 3. Aurelia
    { en = "en_suntransmono.dfpwm", it = "it_suntransmono.dfpwm" }, -- 4. Sunset Transport Mono
    { en = "en_cbl_vil.dfpwm",      it = "it_cbl.dfpwm" },          -- 5. CBL Northern Village
    { en = "en_thhm_sv2.dfpwm",     it = "it_thhm_sv2.dfpwm" },     -- 6. THHM Base
}

local currentStop = 1

local function playChime()
    speaker.playNote("chime", 1.0, 12) -- High
    sleep(0.35)
    speaker.playNote("chime", 1.0, 8)  -- Mid
    sleep(0.35)
    speaker.playNote("chime", 1.0, 5)  -- Low
    sleep(0.6)
end

local function playFile(filename)
    local file = fs.open(filename, "rb")
    if not file then
        print("Missing file: " .. filename)
        return
    end
    while true do
        local chunk = file.read(16 * 1024)
        if not chunk then break end
        local buffer = decoder(chunk)
        while not speaker.playAudio(buffer) do
            os.pullEvent("speaker_audio_empty")
        end
    end
    file.close()
end

print("Ready! Waiting for redstone on " .. REDSTONE_SIDE .. " (Starting at stop " .. currentStop .. ")...")

while true do
    os.pullEvent("redstone")
    if rs.getInput(REDSTONE_SIDE) then
        local stop = STOPS[currentStop]
        print("Playing stop " .. currentStop .. ": " .. stop.en)
        
        playChime()
        playFile(stop.en)
        sleep(0.4)
        playFile(stop.it)
        
        -- Move to the next stop, and loop back to 1 after stop 6
        currentStop = currentStop + 1
        if currentStop > #STOPS then
            currentStop = 1
        end
        
        -- Wait until redstone turns OFF so it doesn't double-trigger
        while rs.getInput(REDSTONE_SIDE) do
            os.pullEvent("redstone")
        end
    end
end
