-- the opening: a pocket operator. Its own pattern runs over the sixteen
-- keys and each drum is drawn on its little LCD as it is struck; then the
-- keys break into squares that fly up to build the title, the LCD opens
-- out under it, and the title keeps the beat. Silent; any key skips it.

local Title = include("lib/title")

local S = {}

S.DUR = 3.3
local WORD = "no12"
local SC = 3
local TY = 9                        -- the title's ascender line
local T0, STEP = 0.25, 0.08         -- the first step, and each one after it
local FLY0, SPREAD, FLY = 1.55, 0.2, 0.4
local SUB0 = 2.25
-- the script's own pattern 1: kick, snare and hat (the steps count from 0)
local PAT = { [0] = "kick", [1] = "snare", [3] = "hat", [5] = "kick", [7] = "kick", [8] = "kick",
  [10] = "hat", [12] = "kick", [13] = "kick", [15] = "hat" }
local DECAY = { kick = 0.16, snare = 0.1, hat = 0.05 }
local BEAT = { kick = 1, snare = 0.6 }
-- the board, its LCD, its two knobs, its keys (corner, size, gap)
local BX, BY, BW, BH = 43, 1, 44, 62
local LX, LY, LW, LH = 47, 5, 26, 14
local KNOBS = { { 80, 8 }, { 80, 16 } }
local KX, KY, KS, KG = 48, 27, 6, 3
-- the trace once opened out under the title: left, middle, width, height
local WX, WY, WW, WH = 8, 44, 112, 7

local function ease(x) x = util.clamp(x, 0, 1); return 1 - (1 - x) ^ 3 end
local function lv(x) return util.clamp(math.floor(x + 0.5), 0, 15) end

-- the same scatter every time
local function hash(i, k)
  local h = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
  return h - math.floor(h)
end

-- the step sounding at t (the pattern loops) and how long ago it began
local function step_at(t)
  if t < T0 then return nil, 0 end
  local k = math.floor((t - T0) / STEP)
  return k, (t - T0) - k * STEP
end

-- the last drum struck before t: which, how long ago, on which step
local function last_hit(t)
  local k, a = step_at(t)
  if not k then return nil end
  for back = 0, math.min(k, 15) do
    local kind = PAT[(k - back) % 16]
    if kind then return kind, a + back * STEP, k - back end
  end
end

-- how hard the beat lands now, 0-1: the kicks, and the snare a little
local function thump(t)
  local k, a = step_at(t)
  if not k then return 0 end
  local w = BEAT[PAT[k % 16]]
  return w and w * math.exp(-a / 0.05) or 0
end

local function key_xy(i)
  return KX + (i % 4) * (KS + KG), KY + (i // 4) * (KS + KG)
end

-- a key's light: dim, lit as its step comes round, bright as it sounds
local function key_level(i, t)
  local k, a = step_at(t)
  local l = 3
  if not k then return l end
  if k % 16 == i then l = 8 end
  if PAT[i] and k >= i then
    l = math.max(l, 3 + 12 * math.exp(-(((k - i) % 16) * STEP + a) / 0.09))
  end
  return l
end

-- a drum as the LCD draws it: its shape along the trace (u 0-1), -1..1
local function wave(kind, u, seed)
  if kind == "kick" then
    -- a low sine, falling in pitch as it dies
    return math.sin(2 * math.pi * (3.2 * u - 1.2 * u * u)) * math.exp(-1.8 * u)
  end
  local n = hash(math.floor(u * 56), seed) * 2 - 1
  if kind == "snare" then
    -- a burst of noise over a tone
    return (0.75 * n + 0.35 * math.sin(2 * math.pi * 6 * u)) * math.exp(-2.6 * u)
  end
  -- the hat: a short hiss
  return 0.6 * n * math.exp(-7 * u)
end

-- the trace: the last drum struck, shrinking as it dies
local function trace(x0, cy, w, h, t, l)
  local kind, a, k = last_hit(t)
  local amp = kind and math.exp(-a / DECAY[kind]) or 0
  local n = math.max(4, math.floor(w))
  screen.level(lv(l))
  for i = 0, n do
    local y = (amp > 0.02) and wave(kind, i / n, k) * amp * h or 0
    local px, py = x0 + i * w / n, math.floor(cy - y) + 0.5
    if i == 0 then screen.move(px, py) else screen.line(px, py) end
  end
  screen.stroke()
end

-- the board: its edge, the LCD's glass, the knobs
local function board(f)
  if f <= 0 then return end
  screen.level(lv(4 * f))
  screen.rect(BX + 0.5, BY + 0.5, BW - 1, BH - 1)
  screen.stroke()
  screen.level(lv(1.5 * f))
  screen.rect(LX, LY, LW, LH)
  screen.fill()
  screen.level(lv(6 * f))
  screen.rect(LX + 0.5, LY + 0.5, LW - 1, LH - 1)
  screen.stroke()
  for _, k in ipairs(KNOBS) do
    screen.move(k[1] + 3, k[2])
    screen.circle(k[1], k[2], 3)
    screen.move(k[1], k[2])
    screen.line(k[1] - 1.5, k[2] - 2.5)
    screen.stroke()
  end
end

-- every key is four squares of the title's size: each square of the title
-- comes from one of them, the ones left over fade where they are
local cells, x0, spare
local function layout()
  if cells then return end
  cells = Title.cell_list(WORD, SC)
  x0 = math.floor(64 - Title.cells(WORD) * SC / 2)
  local used = {}
  for n, c in ipairs(cells) do
    local m = ((n - 1) * 37) % 64
    used[m] = true
    c.key = m // 4
    local kx, ky = key_xy(c.key)
    c.fx, c.fy = kx + (m % 2) * SC, ky + ((m // 2) % 2) * SC
    c.t = FLY0 + (c[1] / (Title.cells(WORD) * SC)) * SPREAD + hash(n, 1) * 0.08
  end
  spare = {}
  for m = 0, 63 do
    if not used[m] then
      local kx, ky = key_xy(m // 4)
      spare[#spare + 1] = { key = m // 4, x = kx + (m % 2) * SC, y = ky + ((m // 2) % 2) * SC }
    end
  end
end

function S.draw(t)
  layout()
  screen.clear()
  screen.aa(0)
  screen.line_width(1)
  local fade = 1
  if t > S.DUR - 0.4 then fade = util.clamp((S.DUR - t) / 0.4, 0, 1) end
  local gone = util.clamp((t - FLY0) / 0.3, 0, 1)
  -- the board, fading as its keys leave it
  board((1 - gone) * fade)
  -- the trace: in the LCD, then opened out under the title
  local o = (t > FLY0) and ease((t - FLY0) / 0.5) or 0
  local tx, tw = LX + 2 + (WX - LX - 2) * o, LW - 4 + (WW - LW + 4) * o
  local ty, th = LY + LH / 2 + (WY - LY - LH / 2) * o, LH / 2 - 2.5 + (WH - LH / 2 + 2.5) * o
  screen.aa(1)
  trace(tx, ty, tw, th, t, (11 - 3 * o) * fade)
  screen.aa(0)
  -- the squares left over
  for _, s in ipairs(spare) do
    screen.level(lv(key_level(s.key, t) * (1 - gone) * fade))
    screen.rect(s.x, s.y, SC, SC)
    screen.fill()
  end
  -- the others fly to the title, and keep the beat there
  local beat = thump(t)
  local dy = (beat > 0.5) and 1 or 0
  for _, c in ipairs(cells) do
    local u = (t - c.t) / FLY
    local x, y, l
    if u <= 0 then
      x, y, l = c.fx, c.fy, key_level(c.key, t)
    elseif u < 1 then
      local e = ease(u)
      x = c.fx + (x0 + c[1] - c.fx) * e
      y = c.fy + (TY + c[2] - c.fy) * e - math.sin(e * math.pi) * 8
      l = 9 + 6 * e
    else
      x, y = x0 + c[1], TY + c[2] + dy
      l = 11 + 4 * math.max(beat, math.exp(-(u - 1) * FLY / 0.12))
    end
    screen.level(lv(l * fade))
    screen.rect(math.floor(x + 0.5), math.floor(y + 0.5), SC, SC)
    screen.fill()
  end
  -- the line under it
  if t > SUB0 then
    screen.font_face(1)
    screen.font_size(8)
    screen.level(lv(util.clamp((t - SUB0) / 0.35, 0, 1) * 8 * fade))
    screen.move(64, 63)
    screen.text_center("sixteen steps in your pocket")
  end
end

-- the grid's keypad plays along, softly, and fades with the opening
function S.grid(g, t, cols, rows)
  g:all(0)
  local w = 2 * (math.min(cols, rows) // 8)
  local f = util.clamp(S.DUR - t, 0, 1)
  for i = 0, 15 do
    local l = lv(key_level(i, t) * 0.45 * f)
    local c, r = i % 4, i // 4
    for dx = 0, w - 1 do
      for dy = 0, w - 1 do g:led(1 + c * w + dx, 1 + r * w + dy, l) end
    end
  end
  g:refresh()
end

return S
