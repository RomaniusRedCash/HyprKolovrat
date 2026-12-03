monitosList = {
    [0] = {name = "DVI-I-1", mode = "1920x1080@60"},
    [1] = {name = "DP-1", mode = "1920x1080@144"},
    [2] = {name = "HDMI-A-1", mode = "1920x1200@60"},
}

for i, mon in pairs(monitosList) do
    hl.monitor({
        output = mon.name,
        mode = mon.mode,
        position = 1920 * i .. "x0",
        scale = 1,
    })
end

for i, mon in pairs(monitosList) do
    for j = 1,10 do
        hl.workspace_rule({ workspace = tostring(i * 10 + j), monitor = mon.name, persistent = true })
    end
end
