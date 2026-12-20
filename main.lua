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
  cur = 0,
  rot = math.rad(120)
}

function love.load()

end

function love.update(dt)
  wnum.gang = wnum.gang + wnum.rot * dt
  wnum.gang = wnum.gang % (2 * math.pi)
end

function love.draw()
  love.graphics.clear(0, 0, 0)

  -- Planet
  love.graphics.setColor(0, 1, 0)
  love.graphics.circle("fill", wnum.px, wnum.py, wnum.pr)

  -- Orbit
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("line", wnum.px, wnum.py, wnum.orbr)

  -- Guns
  love.graphics.setColor(1, 0, 0)

  for i = 0, 2 do
    if (i == wnum.cur) then
      love.graphics.setColor(1, 0, 0)
    else
      love.graphics.setColor(0, 0, 1)
    end
    gx = wnum.px + wnum.orbr * math.cos(wnum.gang + math.pi * (2 / 3) * i)
    gy = wnum.py + wnum.orbr * math.sin(wnum.gang + math.pi * (2 / 3) * i)
    love.graphics.circle("fill", gx, gy, wnum.gr)
  end
end

function love.keypressed(key)
  if (key == "q") then
    wnum.cur = wnum.cur + 2
  end 

  if (key == "e") then
    wnum.cur = wnum.cur + 1
  end

  if (key == "1") then
    wnum.cur = 1
  end

  if (key == "2") then
    wnum.cur = 2
  end

  if (key == "3") then
    wnum.cur = 3
  end

  wnum.cur = wnum.cur % 3
end