-- Six-byte Genesis object entries, X/Y words followed by object and subtype.
-- Keep the original relative order, including the shipped out-of-order pairs.
local function overlay(source, records)
	local input = assert(io.open("objpos/" .. source .. ".bin", "rb"))
	local data = assert(input:read("*a"))
	input:close()
	assert(#data >= 6 and #data % 6 == 0 and data:sub(-6, -5) == "\255\255",
		"Expected six-byte object records and an end marker in " .. source)
	local dest = {}
	local present = {}
	for i = 1, #data, 6 do
		present[data:sub(i, i+5)] = true
	end
	local next_entry = 1
	for i = 1, #data, 6 do
		local x = data:byte(i)*256 + data:byte(i+1)
		while records[next_entry] and records[next_entry][1] < x do
			local r = records[next_entry]
			local entry = string.char(math.floor(r[1]/256), r[1]%256,
				math.floor(r[2]/256), r[2]%256, r[3], r[4])
			if not present[entry] then
				dest[#dest+1] = entry
				present[entry] = true
			end
			next_entry = next_entry + 1
		end
		dest[#dest+1] = data:sub(i, i+5)
	end
	assert(next_entry > #records, "Missing end marker in " .. source)
	local output = assert(io.open("objpos/CB_" .. source .. ".bin", "wb"))
	assert(output:write(table.concat(dest)))
	assert(output:close())
end

-- Pass 3. Use assembler switches independently without parsing sonic.asm in Lua.
-- Every input row is preserved, including the terminator and equal-X ordering.
local function test_layout(name, insertions)
	local file = assert(io.open("objpos/" .. name .. ".bin", "rb"))
	local bytes = assert(file:read("*a"))
	file:close()
	local out = assert(io.open("objpos/CB_" .. name .. "_test.inc", "w"))
	local index = 1
	for i = 1, #bytes, 6 do
		local x = bytes:byte(i)*256 + bytes:byte(i+1)
		while insertions[index] and insertions[index][1] < x do
			local r = insertions[index]
			out:write(string.format("\tif %s\n\tdc.w $%04X,$%04X,$%04X\n\tendif\n",r[4],r[1],r[2],r[3]))
			index = index+1
		end
		out:write(string.format("\tdc.b $%02X,$%02X,$%02X,$%02X,$%02X,$%02X\n",bytes:byte(i,i+5)))
	end
	assert(index > #insertions)
	assert(out:close())
end

return function()
	-- Demonstration positions only. The four ENEMY placements match the isolated test.
	test_layout("ghz1", {
		{0x00C0,0x03C0,0x1D00,"CB_SwitchDoor"},
		{0x00F0,0x0378,0x0200,"CB_EnemyTest"},
		{0x0128,0x03B0,0x0500,"CB_SwitchDoor"},
		{0x019C,0x0370,0x0300,"CB_EnemyTest"},
		{0x01B0,0x0398,0x1900,"CB_RollingBall"},
		{0x01D4,0x0370,0x0301,"CB_EnemyTest"},
		{0x01FC,0x0370,0x0302,"CB_EnemyTest"},
		{0x0260,0x0310,0x180D,"CB_Diagonal"},
		{0x0320,0x02D0,0x180E,"CB_Diagonal"},
		{0x03A0,0x0280,0x0401,"CB_FHole"},
		{0x0410,0x02B0,0x1708,"CB_SpikeBridge"}
	})
	-- New demo locations. No surviving coordinates for either spawn.
	overlay("ghz1", {{0x01B0, 0x0398, 0x19, 0}})
	for _, revision in ipairs({"", " (JP1)"}) do
		overlay("mz1" .. revision, {{0x01C0, 0x0250, 0xCF, 0}})
		-- Code Book, object-layout comparison, ZONE2ACT and ZONE6ACT.
		overlay("lz1" .. revision, {{0x1098, 0x8210, 0x36, 0x40}})
		overlay("sbz1" .. revision, {{0x22B8, 0x02E0, 0x4B, 0}})
	end
	overlay("ghz2", {{0x1A40, 0x0218, 0x18, 1}, {0x1B30, 0x01E8, 0x18, 3}})
	-- Both entries already exist in REV00.
	overlay("lz3 (JP1)", {{0x1320, 0x0410, 0x57, 0x26}, {0x1520, 0x04E0, 0xE0, 0}})
	overlay("sbz2", {
		-- Only the count and bounds of these five bonuses survive.
		{0x1EC0, 0x0578, 0xFD, 3}, {0x1ED8, 0x0558, 0xFD, 3},
		{0x1EF0, 0x0540, 0xFD, 1}, {0x1F08, 0x0558, 0xFD, 3},
		{0x1F20, 0x0578, 0xFD, 2}, {0x1F40, 0x0550, 0x4B, 0}
	})
end
