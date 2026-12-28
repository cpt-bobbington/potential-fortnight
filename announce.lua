local dfpwm = require("cc.audio.dfpwm")
local speaker = peripheral.find("speaker")
local decoder = dfpwm.make_decoder()

local REDSTONE_SIDE = "back" -- "top", "bottom", "left", "right", "front", "back"

local STOPS = {
    { en = "en_sobravia_hq.dfpwm",  it = "it_sob_hq.dfpwm" },       -- 1. Sobravia HQ
    { en = "en_sob_taiga.dfpwm",    it = "it_sob_taiga.dfpwm" },    -- 2. Sobravia Taiga
    { en = "en_aurelia_stn.dfpwm",  it = "it_aurelia.dfpwm" },      -- 3. Aurelia
    { en = "en_suntransmono.dfpwm", it = "it_suntransmono.dfpwm" }, -- 4. Sunset Transport Mono
    { en = "en_cbl_vil.dfpwm",      it = "it_cbl.dfpwm" },          -- 5. CBL Northern Village
    { en = "en_thhm_sv2.dfpwm",     it = "it_thhm_sv2.dfpwm" },     -- 6. THHM Base
}

local fallbackStop = 1
local lastPower = 0

local function playChime()
    speaker.playNote("chime", 1.0, 12)
    sleep(0.35)
    speaker.playNote("chime", 1.0, 8)
    sleep(0.35)
    speaker.playNote("chime", 1.0, 5)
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

print("Ready! Listening for analog stops 1-6 on " .. REDSTONE_SIDE .. "...")

while true do
    os.pullEvent("redstone")
    local power = rs.getAnalogInput(REDSTONE_SIDE)

    if power > 0 and lastPower == 0 then
        local index
        if power >= 1 and power <= #STOPS then
            index = power
        else
            index = fallbackStop
            fallbackStop = (fallbackStop % #STOPS) + 1
        end

        local stop = STOPS[index]
        print("Power " .. power .. " -> Stop " .. index .. ": " .. stop.en)

        playChime()
        playFile(stop.en)
        sleep(0.4)
        playFile(stop.it)

        -- Re-read after playback so a held signal doesn't re-trigger
        power = rs.getAnalogInput(REDSTONE_SIDE)
    end

    lastPower = power
end
