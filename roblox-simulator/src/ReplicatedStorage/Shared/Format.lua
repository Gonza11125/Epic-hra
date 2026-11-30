-- Formátování čísel: 1234 -> "1.23K", 572831 -> "572,831"
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

-- "1.50" -> "1.5", "2.00" -> "2", "500" zůstane "500"
function Format.Trim(s)
	if s:find("%.") then
		s = s:gsub("0+$", "")
		s = s:gsub("%.$", "")
	end
	return s
end

function Format.Short(n)
	n = tonumber(n) or 0
	if n < 1000 then
		if n == math.floor(n) then
			return tostring(n)
		end
		return string.format("%.1f", n)
	end
	local i = 1
	while n >= 1000 and i < #SUFFIXES do
		n = n / 1000
		i = i + 1
	end
	local s
	if n >= 100 then
		s = string.format("%d", math.floor(n))
	elseif n >= 10 then
		s = string.format("%.1f", math.floor(n * 10) / 10)
	else
		s = string.format("%.2f", math.floor(n * 100) / 100)
	end
	return Format.Trim(s) .. SUFFIXES[i]
end

function Format.Commas(n)
	n = math.floor(tonumber(n) or 0)
	if n >= 1e15 then
		return Format.Short(n)
	end
	local s = tostring(n)
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

function Format.Mult(n)
	n = tonumber(n) or 1
	if n >= 1000 then
		return "x" .. Format.Short(n)
	end
	return "x" .. Format.Trim(string.format("%.2f", n))
end

function Format.Time(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = seconds % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

function Format.Chance(p)
	if p >= 1 then
		return string.format("%g%%", math.floor(p * 10 + 0.5) / 10)
	end
	return string.format("%g%%", p)
end

return Format
