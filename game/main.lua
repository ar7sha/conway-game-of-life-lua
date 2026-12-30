function p(n, m)
	Width = love.graphics.getWidth()
	Height = love.graphics.getHeight()
	if m == "w" then
		return (n * Width) / 100
	elseif m == "h" then
		return (n * Height) / 100
	end
end

function range(stop)
	local start = 0
	return function()
		start = start + 1
		if start <= stop then
			return start
		end
	end
end

Cells = {}
Cell = {}
Cell.__index = Cell

function Cell:new(x, y, alive)
	local obj = {
		x = x,
		y = y,
		alive = alive
	}
	setmetatable(obj, self)
	table.insert(Cells, obj)
	return obj
end

function live()
	for _, m in ipairs(Cells) do
		local n = 0
		for _, i in ipairs(Cells) do
			if m.x == i.x and m.y == i.y then
				goto continue
			end
			if i.x >= m.x - 1 and i.x <= m.x + 1 and i.y >= m.y - 1 and i.y <= m.y + 1 then
				if i.alive == true then
					n = n + 1
				end
			end
			::continue::
		end
		if m.alive == true then
			if n < 2 then
				m.alive = false
			elseif n >= 2 and n <= 3 then
				m.alive = true
			elseif n > 3 then
				m.alive = false
			end
		elseif m.alive == false then
			if n == 3 then
				m.alive = true
			end
		end
	end
end

function create()
	for x in range(20) do
		for y in range(20) do
			Cell:new(x, y, false)
		end
	end
end

function alive(n)
	n = n or 100
	for i = 1, n do
		love.math.setRandomSeed(os.time() * 1000 + math.floor(love.timer.getTime() * 1e6))
		local j = love.math.random(i, #Cells)
		Cells[i], Cells[j] = Cells[j], Cells[i]
		Cells[i].alive = true
	end
end

function love.load()
	local r, b, g, a = love.math.colorFromBytes(34, 76, 28, 0.8)
	love.graphics.setBackgroundColor(r, g, b, a)
	create()
	alive()
end

function draw_pg()
	love.graphics.setColor(1, 1, 1)
	local x = 0
	while x <= 100 do
		love.graphics.line(p(x, "w"), 0, p(x, "w"), p(100, "h"))
		x = x + 5
	end
	local y = 0
	while y <= 100 do
		love.graphics.line(0, p(y, "h"), p(100, "w"), p(y, "h"))
		y = y + 5
	end
end

function draw_cells()
	local r, g, b, a = love.math.colorFromBytes(68, 117, 61)
	love.graphics.setColor(r, g, b)
	function c(col, row)
		col = col * 5
		row = row * 5
		return p(col, "w"), p(row, "h")
	end

	function draw_cell(x, y)
		i, j = c(x, y)
		love.graphics.rectangle("fill", i, j, p(5, "w"), p(5, "h"))
	end

	for _, i in ipairs(Cells) do
		if i.alive == true then
			draw_cell(i.x, i.y)
		end
	end
end

local timer = 0
local INTERVAL = 1
function love.update(dt)
	timer = timer + dt
	if timer >= INTERVAL then
		timer = timer - INTERVAL
		live()
	end
end

function love.draw()
	draw_cells()
	draw_pg()
end
