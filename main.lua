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
  rot = math.rad(120)
}

function love.load()

end

function love.update(dt)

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
  local g1x = wnum.px + wnum.orbr * math.cos(wnum.gang)
  local g1y = wnum.py + wnum.orbr * math.sin(wnum.gang)
  local g2x = wnum.px + wnum.orbr * math.cos(wnum.gang + math.pi * (2 / 3))
  local g2y = wnum.py + wnum.orbr * math.sin(wnum.gang + math.pi * (2 / 3))
  local g3x = wnum.px + wnum.orbr * math.cos(wnum.gang + math.pi * (1 + 1 / 3))
  local g3y = wnum.py + wnum.orbr * math.sin(wnum.gang + math.pi * (1 + 1 / 3))
  love.graphics.circle("fill", g1x, g1y, wnum.gr)
  love.graphics.circle("fill", g2x, g2y, wnum.gr)
  love.graphics.circle("fill", g3x, g3y, wnum.gr)


end
