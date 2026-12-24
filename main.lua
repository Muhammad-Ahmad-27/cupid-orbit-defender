local cupid = require("cupid")

local U = {
  w = 1280,
  h = 720,
  score = 0,
  wave = 1,
  announce = true,
  inter = 5,
  cur = 0,
  cap = 3,
  time = 0
}

local P = {
  -- Positioning
  x = 640,
  y = 350,
  rad = 100,
  orad = 200,

  -- Game
  hp = 5,
  maxhp = 5,

  -- Color
  col = {0, 0, 1},
  ocol = {1, 1, 1}
}

local G = {
  -- Positioning
  ang = 0,
  rad = 10,
  v = math.rad(120),

  -- Game
  cur = 1,
  cd = {0, 0, 0},
  cdv = {0.45, 1, 2.5},

  -- Color
  col1 = {1, 0, 0},
  col0 = {1, 0.65, 0},

  -- Stop when shoot
  stopt = 0,
  stoptma = 0.25
}

local B = {
  -- Single Shot
  [1] = {
    v = 500,
    rad = 4,
    dmg = 1,
    col = {1, 1, 0}
  },

  -- Triple Shot
  [2] = {
    v = 400,
    rad = 4,
    dmg = 0.5,
    col = {0.5, 0, 0.5}
  },

  -- Cannon
  [3] = {
    v = 250,
    rad = 30,
    dmg = 3,
    col = {0, 1, 1}
  },
}

B.avl = {}

local C = {
  -- Asteroid
  [1] = {
    hp = 1,
    dmg = 1,
    score = 10,
    rad = 30,
    v = 65,
    col = {0.72, 0.68, 0.62}
  },

  -- Comet
  [2] = {
    hp = 1,
    dmg = 1,
    score = 20,
    rad = 12,
    v = 120,
    col = {0.75, 0.92, 1}
  },

  -- Reinforced Asteroid
  [3] = {
    hp = 3,
    dmg = 2,
    score = 35,
    rad = 30,
    v = 45,
    col = {0.48, 0.36, 0.24}
  },

  -- Splitter
  [4] = {
    hp = 2,
    dmg = 1,
    score = 30,
    rad = 35,
    v = 70,
    col = {0.92, 0.38, 0.48}
  },

  -- Broken Splitter
  [5] = {
    hp = 1,
    v = 95,
    dmg = 1,
    score = 5,
    rad = 20,
    col = {1, 0.72, 0.62}
  }
}

C.avl = {}
local expls = {}

function spawn()
  -- Choose a random side and type
  local D = math.random(1, 4)
  local typ = 1
  if U.wave >= 3 then typ = math.random(1, 2) end
  if U.wave >= 4 then typ = math.random(1, 3) end
  if U.wave >= 5 then typ = math.random(1, 4) end
  -- Get x, y, vx, vy accordingly
  local x = nil
  local y = nil

  if (D == 1) then
    x = 0
    y = math.random(0, 720)
  elseif (D == 2) then
    x = 1280
    y = math.random(0, 720)
  elseif (D == 3) then
    x = math.random(0, 1280)
    y = 0
  else
    x = math.random(0, 1280)
    y = 720
  end

  local dx = P.x - x
  local dy = P.y - y
  local len = math.sqrt(dx * dx + dy * dy)
  local vx = dx / len * C[typ].v
  local vy = dy / len * C[typ].v

  -- x, y, vx, vy, type, hp,
  local stang = math.random() * math.pi * 2
  local vs = math.rad(math.random(40, 90))
  local dir = math.random(1, 2)
  if (dir == 2) then
    vs = vs * -1
  end
  table.insert(C.avl, #C.avl + 1, {x, y, vx, vy, typ, C[typ].hp, true, stang, vs})
end

function expl(x, y, size)
  table.insert(expls, {x, y, 0, size or 1})
end

function explode(x, y)
  expl(x, y, 1.3)
  local n = #C.avl
  for i = 1, n do
    if (C.avl[i][7]) then
      local typ = C.avl[i][5]
      local overlap = cupid.circlesOverlap(
        x, y, 65,
        C.avl[i][1], C.avl[i][2], C[typ].rad
      )

      if overlap then
        C.avl[i][6] = math.max(0, C.avl[i][6] - B[3].dmg)
        if C.avl[i][6] == 0 then
          if typ == 4 then
            local sx = C.avl[i][1]
            local sy = C.avl[i][2]
            local dx = P.x - sx
            local dy = P.y - sy
            local len = math.sqrt(dx * dx + dy * dy)
            local nx = dx / len
            local ny = dy / len
            for j = -1, 1, 2 do
              local fx = sx + (-ny * 14 * j)
              local fy = sy + (nx * 14 * j)
              local fdx = P.x - fx
              local fdy = P.y - fy
              local flen = math.sqrt(fdx * fdx + fdy * fdy)
              local fvx = fdx / flen * C[5].v
              local fvy = fdy / flen * C[5].v
              local stang = math.random() * math.pi * 2
              local vs = math.rad(math.random(40, 90))
              if math.random(1, 2) == 2 then
                vs = -vs
              end
              table.insert(C.avl, #C.avl + 1, {fx, fy, fvx, fvy, 5, C[5].hp, true, stang, vs})
            end
          end
          U.score = U.score + C[typ].score
          expl(C.avl[i][1], C.avl[i][2])
          C.avl[i][7] = false
        end
      end
    end
  end
end

function love.load()
  bigFont = love.graphics.newFont(72)
  smallFont = love.graphics.newFont(12)
  hudFont = love.graphics.newFont(24)

  -- Sprites
  planetspr = cupid.sprite("sprites/planet.png")
  gunSpr = cupid.sprite("sprites/gun.png")
  shot1spr = cupid.sprite("sprites/shot1.png")
  shot2spr = cupid.sprite("sprites/shot2.png")
  shot3spr = cupid.sprite("sprites/shot3.png")
  asteroidspr = cupid.sprite("sprites/asteroid.png")
  cometspr = cupid.sprite("sprites/comet.png")
  armoredspr = cupid.sprite("sprites/armored.png")
  splitSpr = cupid.sprite("sprites/splitter.png")
  fragspr = cupid.sprite("sprites/fragment.png")
  explspr = cupid.sprite("sprites/explode.png")

  P.ang = 0

  P.hp = P.maxhp
  U.score = 0
  U.wave = 1
  U.announce = true
  U.inter = 5
  U.cur = 0
  U.cap = 3
  U.time = 0

  G.ang = 0
  G.cur = 1
  for i = 1, 3 do
    G.cd[i] = 0
  end

  B.avl = {}
  C.avl = {}
  expls = {}
  G.stopt = 0
end

function love.update(dt)
  P.ang = P.ang + math.rad(24) * dt

  if (P.hp == 0) then
    return
  end

  -- Update Gun Position and Cooldown
  if G.stopt > 0 then
    G.stopt = math.max(0, G.stopt - dt)
  else
    G.ang = G.ang + G.v * dt
  end

  for i = 1, 3 do
    G.cd[i] = math.max(0, G.cd[i] - dt)
  end

  -- Announce
  if U.announce then
    U.inter = U.inter - dt
      if (U.inter <= 0) then
        U.announce = false
        U.cur = 0
        U.cap = 3 + math.floor((U.wave - 1) * 0.75)
        U.time = 1.5
      end
  end

  -- Bullet Removal
  for i = #B.avl, 1, -1 do
    if (B.avl[i][6] == false) then
      table.remove(B.avl, i)
    end
  end

  -- Enemy removal
  for i = #C.avl, 1, -1 do
    if (C.avl[i][7] == false) then
      table.remove(C.avl, i)
    end
  end

  -- Enemy Creation
  if (U.announce == false and U.cur < U.cap) then
    U.time = U.time - dt
    if (U.time <= 0) then
      spawn()
      U.cur = U.cur + 1
      U.time = 1.5
    end
  end

  -- Rotate the sprites
  for i = 1, #C.avl do
    local typ = C.avl[i][5]
    if (typ == 1 or typ == 3 or typ == 4 or typ == 5) then
      C.avl[i][8] = C.avl[i][8] + C.avl[i][9] * dt
    end
  end

  -- Bullet Creation
  local cur = G.cur
  if love.keyboard.isDown("space") and G.cd[cur] == 0 then

    -- Angle, Position, Velocity
    local ang = G.ang + math.pi * (2 / 3) * (cur - 1)
    local x = P.x + P.orad * math.cos(ang)
    local y = P.y + P.orad * math.sin(ang)

    -- x, y, vx, vy, typ, state
    if (cur == 2) then
      for i = -1, 1 do
        local angle = ang + i * math.rad(15)
        local vx = B[cur].v * math.cos(angle)
        local vy = B[cur].v * math.sin(angle)
        table.insert(B.avl, #B.avl + 1, {x, y, vx, vy, cur, true})
      end
    else
      local vx = B[cur].v * math.cos(ang)
      local vy = B[cur].v * math.sin(ang)
      table.insert(B.avl, #B.avl + 1, {x, y, vx, vy, cur, true})
    end
    G.cd[cur] = G.cdv[cur]
    G.stopt = G.stoptma
  end

  -- Update bullet position
  for i = 1, #B.avl do
    for j = 1, 2 do
      B.avl[i][j] = B.avl[i][j] + B.avl[i][j + 2] * dt
    end
  end

  -- Update celestial body position
  for i = 1, #C.avl do
    for j = 1, 2 do
      C.avl[i][j] = C.avl[i][j] + C.avl[i][j + 2] * dt
    end
  end

  -- Bullet out of range
  for i = 1, #B.avl do
    if (B.avl[i][1] < 0 or U.w < B.avl[i][1]) then
      if (B.avl[i][5] == 3 and B.avl[i][6]) then
        explode(B.avl[i][1], B.avl[i][2])
      end
      B.avl[i][6] = false
    elseif (B.avl[i][2] < 0 or U.h < B.avl[i][2]) then
      if (B.avl[i][5] == 3 and B.avl[i][6]) then
        explode(B.avl[i][1], B.avl[i][2])
      end
      B.avl[i][6] = false
    end
  end

  -- Enemy hits planet
  for i = 1, #C.avl do
    local dx = C.avl[i][1] - P.x
    local dy = C.avl[i][2] - P.y
    local len = math.sqrt(dx * dx + dy * dy)

    if (C.avl[i][7] and len - C[C.avl[i][5]].rad <= P.rad) then
      P.hp = math.max(0, P.hp - C[C.avl[i][5]].dmg)
      expl(C.avl[i][1], C.avl[i][2])
      C.avl[i][7] = false
    end
  end

  -- Bullet hits enemy
  for i = 1, #B.avl do
    if B.avl[i][6] then
      for j = 1, #C.avl do

        local typ = B.avl[i][5]
        local overlap = cupid.circlesOverlap(
          B.avl[i][1], B.avl[i][2], B[typ].rad,
          C.avl[j][1], C.avl[j][2], C[C.avl[j][5]].rad
        )

        if (C.avl[j][7] and overlap) then
          B.avl[i][6] = false

          if typ == 3 then
            explode(B.avl[i][1], B.avl[i][2])
          else
            C.avl[j][6] = math.max(0, C.avl[j][6] - B[typ].dmg)
            if (C.avl[j][6] == 0) then
              if (C.avl[j][5] == 4) then
                local sx = C.avl[j][1]
                local sy = C.avl[j][2]
                local dx = P.x - sx
                local dy = P.y - sy
                local len = math.sqrt(dx * dx + dy * dy)
                local nx = dx / len
                local ny = dy / len
                for k = -1, 1, 2 do
                  local fx = sx + (-ny * 20 * k)
                  local fy = sy + (nx * 20 * k)
                  local fdx = P.x - fx
                  local fdy = P.y - fy
                  local flen = math.sqrt(fdx * fdx + fdy * fdy)
                  local fvx = fdx / flen * C[5].v
                  local fvy = fdy / flen * C[5].v
                  local stang = math.random() * math.pi * 2
                  local vs = math.rad(math.random(40, 90))
                  if math.random(1, 2) == 2 then
                    vs = -vs
                  end
                  table.insert(C.avl, #C.avl + 1, {fx, fy, fvx, fvy, 5, C[5].hp, true, stang, vs})
                end
              end
              U.score = U.score + C[C.avl[j][5]].score
              expl(C.avl[j][1], C.avl[j][2])
              C.avl[j][7] = false
            end
          end
          break
        end
      end
    end
  end

  -- expls
  for i = #expls, 1, -1 do
    expls[i][3] = expls[i][3] + dt
    if expls[i][3] >= 0.35 then
      table.remove(expls, i)
    end
  end

  -- Next Wave
  if (not U.announce) and U.cur >= U.cap then
    local cur = 0
    for i = 1, #C.avl do
      if (C.avl[i][7]) then
        cur = cur + 1
      end
    end

    if (cur == 0 and P.hp > 0) then
      U.wave = U.wave + 1
      P.hp = P.maxhp
      U.announce = true
      U.inter = 5
    end
  end

end

function love.draw()

  love.graphics.clear(0, 0, 0)

  -- Stop if GameOver
  if (P.hp == 0) then
    love.graphics.setFont(bigFont)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Game Over", 0, 300, U.w, "center")
    love.graphics.setFont(hudFont)
    love.graphics.printf("Score: " .. U.score, 0, 390, U.w, "center")
    love.graphics.printf("Press R to restart", 0, 430, U.w, "center")
    return
  end

  -- Planet
  love.graphics.setColor(1, 1, 1)
  local mul = (P.rad * 2) / planetspr.width
  love.graphics.draw(
    planetspr.image,
    planetspr.quads[1],
    P.x,
    P.y,
    P.ang,
    mul,
    mul,
    planetspr.width / 2,
    planetspr.height / 2
  )

  -- Orbit
  love.graphics.setColor(P.ocol)
  love.graphics.circle("line", P.x, P.y, P.orad)

  -- Guns
  for i = 1, 3 do
    local ang = G.ang + math.pi * (2 / 3) * (i - 1)
    local gx = P.x + P.orad * math.cos(ang)
    local gy = P.y + P.orad * math.sin(ang)

    love.graphics.setColor(1, 1, 1)
    local mul = 4
    love.graphics.draw(
      gunSpr.image,
      gunSpr.quads[1],
      gx,
      gy,
      ang,
      mul,
      mul,
      gunSpr.width / 2,
      gunSpr.height / 2
    )

    if (i == G.cur) then
      love.graphics.setColor(1, 0.85, 0.3)
      love.graphics.setLineWidth(4)
      love.graphics.circle("line", gx, gy, 30)
      love.graphics.setLineWidth(1)
    end

  end

  -- Bullets
  for i = 1, #B.avl do
    local typ = B.avl[i][5]
    if typ == 1 then
      local ang = math.atan2(B.avl[i][4], B.avl[i][3])
      love.graphics.setColor(1, 1, 1)
      local mul = 2
      love.graphics.draw(
        shot1spr.image,
        shot1spr.quads[1],
        B.avl[i][1],
        B.avl[i][2],
        ang,
        mul,
        mul,
        16,
        16
      )
    elseif typ == 2 then
      local ang = math.atan2(B.avl[i][4], B.avl[i][3])
      love.graphics.setColor(1, 1, 1)
      local mul = 2
      love.graphics.draw(
        shot2spr.image,
        shot2spr.quads[1],
        B.avl[i][1],
        B.avl[i][2],
        ang,
        mul,
        mul,
        16,
        16
      )
    else
      love.graphics.setColor(1, 1, 1)
      local mul = B[3].rad * 2
      mul = mul / shot3spr.width
      love.graphics.draw(
        shot3spr.image,
        shot3spr.quads[1],
        B.avl[i][1],
        B.avl[i][2],
        0,
        mul,
        mul,
        16,
        16
      )
    end
  end

  -- Enemies
  love.graphics.setColor(0.83, 0.83, 0.83)
  for i = 1, #C.avl do
    local typ = C.avl[i][5]

    if (typ == 1) then
      love.graphics.setColor(1, 1, 1)
      local mul = (C[1].rad * 2) / asteroidspr.width
      love.graphics.draw(
        asteroidspr.image,
        asteroidspr.quads[1],
        C.avl[i][1],
        C.avl[i][2],
        C.avl[i][8],
        mul,
        mul,
        16,
        16
      )
    elseif (typ == 2) then
      local ang = math.atan2(C.avl[i][4], C.avl[i][3])
      love.graphics.setColor(1, 1, 1)
      local mul = 2
      love.graphics.draw(
        cometspr.image,
        cometspr.quads[1],
        C.avl[i][1],
        C.avl[i][2],
        ang,
        mul,
        mul,
        22,
        16
      )
    elseif (typ == 3) then
      love.graphics.setColor(1, 1, 1)
      local mul = (C[3].rad * 2) / armoredspr.width
      love.graphics.draw(
        armoredspr.image,
        armoredspr.quads[1],
        C.avl[i][1],
        C.avl[i][2],
        C.avl[i][8],
        mul,
        mul,
        16,
        16
      )
    elseif (typ == 4) then
      love.graphics.setColor(1, 1, 1)
      local mul = (C[4].rad * 2) / splitSpr.width
      love.graphics.draw(
        splitSpr.image,
        splitSpr.quads[1],
        C.avl[i][1],
        C.avl[i][2],
        C.avl[i][8],
        mul,
        mul,
        16,
        16
      )
    elseif (typ == 5) then
      love.graphics.setColor(1, 1, 1)
      local mul = 1.8
      love.graphics.draw(
        fragspr.image,
        fragspr.quads[1],
        C.avl[i][1],
        C.avl[i][2],
        C.avl[i][8],
        mul,
        mul,
        16,
        16
      )
    end
  end

  -- expls
  for i = 1, #expls do
    local p = expls[i][3] / 0.35
    local mul = (0.8 + p * 2.4) * (expls[i][4] or 1)
    love.graphics.setColor(1, 1, 1, 1 - p)
    love.graphics.draw(
      explspr.image,
      explspr.quads[1],
      expls[i][1],
      expls[i][2],
      0,
      mul,
      mul,
      16,
      16
    )
  end
  love.graphics.setColor(1, 1, 1, 1)

  -- HUD

  love.graphics.setFont(hudFont)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Wave " .. U.wave, 16, 16)
  love.graphics.print("Score " .. U.score, 16, 48)
  love.graphics.print("Planet", 16, 88)

  for i = 1, P.maxhp do
    if i <= P.hp then
      love.graphics.setColor(0.3, 0.85, 0.45)
    else
      love.graphics.setColor(0.25, 0.25, 0.25)
    end
    love.graphics.rectangle("fill", 16 + (i - 1) * 28, 120, 22, 22)
  end

  local name = {"Single", "Triple", "Cannon"}
  for i = 1, 3 do
    if i == G.cur then
      love.graphics.setColor(G.col1)
    else
      love.graphics.setColor(1, 1, 1)
    end
    local s = name[i]
    if G.cd[i] == 0 then
      s = s .. " ready"
    else
      s = s .. " " .. ((math.floor(G.cd[i] * 100)) / 100)
    end
    love.graphics.print(s, 16, 160 + (i - 1) * 28)
  end

  -- Wave announcement
  if U.announce then
    love.graphics.setFont(bigFont)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Wave " .. U.wave, 0, 300, U.w, "center")
    love.graphics.setFont(smallFont)
  end

end

function love.keypressed(key)

  if (P.hp == 0) then
    if (key == "r") then
      love.load()
    end
    return
  end

  -- Change active Gun
  if (key == "e") then
    G.cur = (G.cur % 3) + 1
  end

  if (key == "q") then
    G.cur = ((G.cur + 1) % 3) + 1
  end

  if (key == "1") then
    G.cur = 1
  end

  if (key == "2") then
    G.cur = 2
  end

  if (key == "3") then
    G.cur = 3
  end

end
