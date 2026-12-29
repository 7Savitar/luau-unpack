return function(text, size)
	local byte, clock, wait, out, probs = string.byte, os.clock, task and task.wait, buffer.create(size), table.create(7164, .5)
	local read, write, copy = buffer.readu8, buffer.writeu8, buffer.copy
	local tick = clock()
	local range, code, pos, state, a, b, c, d, n, prev, steps = 94 ^ 7, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0
	for i = 1, 7 do
		code = code * 94 + byte(text, i) - 33
	end
	local function fill()
		local e, f, g, h = byte(text, pos, pos + 3)
		range *= 78074896
		code = code * 78074896 + ((e * 94 + f) * 94 + g) * 94 + h - 27703995
		pos += 4
	end
	local function bit(i)
		local p = probs[i]
		local bound = range * p // 1
		local v = 0
		if code < bound then
			range = bound
			probs[i] = p + (.9995 - p) / 32
		else
			range -= bound
			code -= bound
			probs[i] = p + (.0005 - p) / 32
			v = 1
		end
		if range < 830584 then
			fill()
		end
		return v
	end
	local function tree(base, count)
		local m = 1
		for _ = 1, count do
			m += m + bit(base + m)
		end
		return m - 2 ^ count
	end
	local function back(base, count)
		local m, v = 1, 0
		for i = 1, count do
			local x = bit(base + m)
			m += m + x
			v += x * 2 ^ i / 2
		end
		return v
	end
	local function length(base)
		return if bit(base) < 1 then tree(base + 2, 3) + 2 elseif bit(base + 1) < 1 then tree(base + 10, 3) + 10 else tree(base + 18, 8) + 18
	end
	while n < size do
		steps += 1
		if steps % 999 < 1 and wait and clock() - tick > .012 then
			wait()
			tick = clock()
		end
		if bit(1 + state) < 1 then
			local base, m = 1021 + prev // 32 * 768, 1
			if state > 6 then
				local match = read(out, n - a - 1)
				repeat
					local x = match // 128
					match = match % 128 * 2
					local v = bit(base + 256 + x * 256 + m)
					m += m + v
				until v ~= x or m > 255
			end
			while m < 256 do
				local i = base + m
				local p = probs[i]
				local bound = range * p // 1
				m += m
				if code < bound then
					range = bound
					probs[i] = p + (.9995 - p) / 32
				else
					range -= bound
					code -= bound
					probs[i] = p + (.0005 - p) / 32
					m += 1
				end
				if range < 830584 then
					fill()
				end
			end
			prev = m - 256
			write(out, n, prev)
			n += 1
			state = if state < 4 then 0 elseif state < 10 then state - 3 else state - 6
		else
			local count = 1
			if bit(13 + state) < 1 then
				b, c, d = a, b, c
				count = length(473)
				state = if state < 7 then 7 else 10
				a = tree(9 + (if count < 5 then count else 5) * 64 - 64, 6)
				if a > 3 then
					local slot, k = a, a // 2 - 1
					a = (2 + a % 2) * 2 ^ k
					if slot < 14 then
						a += back(329 + a - slot, k)
					else
						k -= 4
						while k > 0 do
							local w = if k < 8 then k else 8
							k -= w
							range //= 2 ^ w
							local v = code // range
							code -= v * range
							a += v * 2 ^ (k + 4)
							if range < 830584 then
								fill()
							end
						end
						a += back(457, 4)
					end
				end
			else
				local short
				if bit(25 + state) < 1 then
					short = bit(61 + state) < 1
				elseif bit(37 + state) < 1 then
					a, b = b, a
				elseif bit(49 + state) < 1 then
					a, b, c = c, a, b
				else
					a, b, c, d = d, a, b, c
				end
				if short then
					state = if state < 7 then 9 else 11
				else
					count = length(747)
					state = if state < 7 then 8 else 11
				end
			end
			local from = n - a - 1
			if a + 1 < count then
				for i = 0, count - 1 do
					write(out, n + i, read(out, from + i))
				end
			else
				copy(out, n, out, from, count)
			end
			n += count
			prev = read(out, n - 1)
		end
	end
	return buffer.tostring(out)
end
