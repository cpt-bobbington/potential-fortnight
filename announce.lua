local dfpwm = require("cc.audio.dfpwm")
local speaker = peripheral.find("speaker")
local decoder = dfpwm.make_decoder()

-- CONFIG: Change REDSTONE_SIDE and IT_FILE if needed
local REDSTONE_SIDE = "back"            -- "top", "bottom", "left", "right", "front", "back"
local EN_FILE = "en_sobravia_hq.dfpwm"  -- Your English file
local IT_FILE = "it_sobravia_hq.dfpwm"  -- Update to match your Italian filename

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

print("Ready! Waiting for redstone on " .. REDSTONE_SIDE .. "...")

while true do
    os.pullEvent("redstone")
    if rs.getInput(REDSTONE_SIDE) then
        playChime()
        playFile(EN_FILE)
        sleep(0.4)
        playFile(IT_FILE)
        
        -- Wait until redstone turns OFF so it doesn't repeat while a train sits still
        while rs.getInput(REDSTONE_SIDE) do
            os.pullEvent("redstone")
        end
    end
end
