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
  rad = 50,
  orad = 150,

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
  col0 = {1, 0.65, 0}
}

local B = {
  -- Single Shot
  [1] = {
    v = 500,
    rad = 2,
    dmg = 1,
    col = {1, 1, 0}
  },

  -- Triple Shot
  [2] = {
    v = 400,
    rad = 2,
    dmg = 0.5,
    col = {0.5, 0, 0.5}
  },

  -- Cannon
  [3] = {
    v = 250,
    rad = 10,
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
    rad = 17,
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
    rad = 20,
    v = 45,
    col = {0.48, 0.36, 0.24}
  },

  -- Splitter
  [4] = {
    hp = 2,
    dmg = 1,
    score = 30,
    rad = 18,
    v = 70,
    col = {0.92, 0.38, 0.48}
  },

  -- Broken Splitter
  [5] = {
    hp = 1,
    v = 95,
    dmg = 1,
    score = 5,
    rad = 10,
    col = {1, 0.72, 0.62}
  }
}

C.avl = {}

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

  -- x, y, vx, vy, type, hp, state
  table.insert(C.avl, #C.avl + 1, {x, y, vx, vy, typ, C[typ].hp, true})
end

function explode(x, y)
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
              table.insert(C.avl, #C.avl + 1, {fx, fy, fvx, fvy, 5, C[5].hp, true})
            end
          end
          U.score = U.score + C[typ].score
          C.avl[i][7] = false
        end
      end
    end
  end
end

function love.load()
  bigFont = love.graphics.newFont(72)
  smallFont = love.graphics.newFont(12)
end

function love.update(dt)

  if (P.hp == 0) then
    return
  end

  -- Update Gun Position and Cooldown
  G.ang = G.ang + G.v * dt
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
                  local fx = sx + (-ny * 14 * k)
                  local fy = sy + (nx * 14 * k)
                  local fdx = P.x - fx
                  local fdy = P.y - fy
                  local flen = math.sqrt(fdx * fdx + fdy * fdy)
                  local fvx = fdx / flen * C[5].v
                  local fvy = fdy / flen * C[5].v
                  table.insert(C.avl, #C.avl + 1, {fx, fy, fvx, fvy, 5, C[5].hp, true})
                end
              end
              U.score = U.score + C[C.avl[j][5]].score
              C.avl[j][7] = false
            end
          end
          break
        end
      end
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

    if (cur == 0) then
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
    love.graphics.setFont(smallFont)
    return
  end

  -- Planet
  love.graphics.setColor(P.col)
  love.graphics.circle("fill", P.x, P.y, P.rad)

  -- Orbit
  love.graphics.setColor(P.ocol)
  love.graphics.circle("line", P.x, P.y, P.orad)

  -- Print Debugs
  for i = 1, 3 do
    local cd = (math.floor(G.cd[i] * 100)) / 100
    love.graphics.print("Gun " .. i .. ": " .. cd, 0, (i - 1) * 20)
  end

  love.graphics.print("Planet HP: " .. P.hp, 0, 60)
  love.graphics.print("Score: " .. U.score, 0, 80)

  -- Guns
  for i = 1, 3 do
    if i == G.cur then
      love.graphics.setColor(G.col1)
    else
      love.graphics.setColor(G.col0)
    end
    local ang = G.ang + math.pi * (2 / 3) * (i - 1)
    local gx = P.x + P.orad * math.cos(ang)
    local gy = P.y + P.orad * math.sin(ang)
    love.graphics.circle("fill", gx, gy, G.rad)
  end

  -- Bullets
  for i = 1, #B.avl do
    local typ = B.avl[i][5]
    love.graphics.setColor(B[typ].col)
    love.graphics.circle("fill", B.avl[i][1], B.avl[i][2], B[typ].rad)
  end

  -- Enemies
  love.graphics.setColor(0.83, 0.83, 0.83)
  for i = 1, #C.avl do
    local typ = C.avl[i][5]
    love.graphics.setColor(C[typ].col)
    love.graphics.circle("fill", C.avl[i][1], C.avl[i][2], C[typ].rad)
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
    return
  end

  -- Chnage active Gun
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

  -- Debugging
  if (key == "r") then
    spawn()
  end

end
