--!nonstrict

local active = false
local busy = false

local function render()
  barWidget.setGlyph(if active then "router" else "router-off")
  barWidget.setGlyphColor(if active then "primary" else "")
  barWidget.setTooltip(if busy then "Hotspot: working" elseif active then "Hotspot: on" else "Hotspot: off")
end

-- The connection, not the unit, tells whether the access point is really up.
local function refresh()
  noctalia.runAsync("nmcli -g GENERAL.STATE connection show hotspot", function(result)
    active = result.stdout:match("^activated") ~= nil
    render()
  end)
end

function update()
  if not busy then
    refresh()
  end
end

function onClick()
  if busy then
    return
  end
  busy = true
  render()
  -- restart, because the unit stays active when the access point drops.
  local verb = if active then "stop" else "restart"
  noctalia.runAsync("systemctl " .. verb .. " hotspot.service", function(result)
    busy = false
    if result.exitCode ~= 0 then
      noctalia.notifyError("Hotspot failed", "See journalctl -u hotspot")
    end
    refresh()
  end, 30000)
end

noctalia.setUpdateInterval(3000)
render()
refresh()
