local wnum = {
  w = 1280,
  h = 720,
  px = 640,
  py = 360,
  pr = 52,
  orbr = 150,
  php = 5,
  gang = 0,
  gr = 10,
  br = 2,
  bv = 500,
  rot = math.rad(120)
}

local gun = {
  cur = 1,
  cd = {0, 0, 0},
  cdv = {0.45, 1, 2.5}
}

local shot = {}

function love.load()

end

function love.update(dt)
  wnum.gang = wnum.gang + wnum.rot * dt
  wnum.gang = wnum.gang % (2 * math.pi)

  for i = 1, 3 do
    gun.cd[i] = math.max(0, gun.cd[i] - dt)
  end

  if love.keyboard.isDown("space") and gun.cd[gun.cur] == 0 then
    local ang = wnum.gang + math.pi * (2 / 3) * (gun.cur - 1)
    local bx = wnum.px + wnum.orbr * (math.cos(ang))
    local by = wnum.py + wnum.orbr * (math.sin(ang))
    local vx = math.cos(ang) * wnum.bv
    local vy = math.sin(ang) * wnum.bv
    if (gun.cur == 2) then
      vx = vx - 100 * math.cos(ang)
      vy = vy - 100 * math.sin(ang)
    end

    if (gun.cur == 3) then
      vx = vx - 250 * math.cos(ang)
      vy = vy - 250 * math.sin(ang)
    end

    table.insert(shot, #shot + 1, {bx, by, vx, vy, (gun.cur == 3)})
    gun.cd[gun.cur] = gun.cdv[gun.cur]

    if gun.cur == 2 then
      ang = wnum.gang + math.pi * (2 / 3) * (gun.cur - 1)
      bx = wnum.px + wnum.orbr * (math.cos(ang))
      by = wnum.py + wnum.orbr * (math.sin(ang))
      ang = ang - math.rad(15)
      vx = math.cos(ang) * (wnum.bv - 100)
      vy = math.sin(ang) * (wnum.bv - 100)
      table.insert(shot, #shot + 1, {bx, by, vx, vy, false})

      ang = wnum.gang + math.pi * (2 / 3) * (gun.cur - 1)
      bx = wnum.px + wnum.orbr * (math.cos(ang))
      by = wnum.py + wnum.orbr * (math.sin(ang))
      ang = ang + math.rad(15)
      vx = math.cos(ang) * (wnum.bv - 100)
      vy = math.sin(ang) * (wnum.bv - 100)
      table.insert(shot, #shot + 1, {bx, by, vx, vy, false})
    end

  end

  -- Bullet
  -- 1: x
  -- 2: y
  -- 3: vx
  -- 4: vy

  for i = 1, #shot do
    shot[i][1] = shot[i][1] + shot[i][3] * dt
    shot[i][2] = shot[i][2] + shot[i][4] * dt
  end

  for i = #shot, 1, -1 do
    if not (0 < shot[i][1] and wnum.w > shot[i][1] and 0 < shot[i][2] and wnum.h > shot[i][2]) then
      table.remove(shot, i)
    end
  end

end

function love.draw()
  love.graphics.clear(0, 0, 0)

  -- Planet
  love.graphics.setColor(0, 1, 0)
  love.graphics.circle("fill", wnum.px, wnum.py, wnum.pr)

  -- Orbit
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("line", wnum.px, wnum.py, wnum.orbr)

  -- Print Cooldowns
  for i = 1, 3 do
    local cd = (math.floor(gun.cd[i] * 100)) / 100
    love.graphics.print("Gun " .. i .. ": " .. cd, 0, (i - 1) * 20)
  end

  -- Guns
  -- 1: Single
  -- 2: Triple
  -- 3: Gun

  for i = 1, 3 do
    if (i == gun.cur) then
      love.graphics.setColor(1, 0, 0)
    else
      love.graphics.setColor(0, 0, 1)
    end
    local gx = wnum.px + wnum.orbr * math.cos(wnum.gang + math.pi * (2 / 3) * (i - 1))
    local gy = wnum.py + wnum.orbr * math.sin(wnum.gang + math.pi * (2 / 3) * (i - 1))
    love.graphics.circle("fill", gx, gy, wnum.gr)
  end

  -- Bullet
  -- 1: x
  -- 2: y
  -- 3: vx
  -- 4: vy

  love.graphics.setColor(1, 1, 0)
  for i = 1, #shot do
    love.graphics.setColor(1, 1, 0)
    local rad = wnum.br
    if (shot[i][5] == true) then
      rad = rad * 4
      love.graphics.setColor(1, 0.65, 0)
    end
    love.graphics.circle("fill", shot[i][1], shot[i][2], rad)
  end

end

function love.keypressed(key)
  if (key == "q") then
    gun.cur = (gun.cur + 1) % 3 + 1
  end

  if (key == "e") then
    gun.cur = (gun.cur) % 3 + 1
  end

  if (key == "1") then
    gun.cur = 1
  end

  if (key == "2") then
    gun.cur = 2
  end

  if (key == "3") then
    gun.cur = 3
  end

end
