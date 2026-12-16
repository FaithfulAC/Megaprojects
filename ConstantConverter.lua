-- this is written in actual lua b/c visual studio blah blah blah

local orglen = nil;
local unpack = table.unpack or unpack

local function determineRandomNumber(num)
	if not orglen then
        orglen = #tostring(num)
	end

	local new = tostring(math.random(9, 9*(10^orglen)))
	local new2 = new-num
	if math.random(3) == 3 then
	  local lol = math.random(1, 10^orglen)
	  new = "(_" .. tostring(math.random(1, 1e6)*1e6) .. " or (function(...) return ... and " .. tostring(new-lol) .. "+" .. tostring(lol) .. "; end)(" .. tostring(math.random(1, 10^orglen)) .. "))"
	end
	if math.random(7) == 7 then
		return tostring(new).." - "..tostring(new2);
	else
		return tostring(new).." - ("..tostring(determineRandomNumber(new2))..")";
	end
end

local function bulkDetermineRandomNumber(...)
	local tbl = {...}

	for i, v in pairs(tbl) do
		tbl[i] = determineRandomNumber(v)
	end

	return unpack(tbl);
end

local ReplaceStringWithUgly = function(str)
    str = string.reverse(str)
    local new = "reverse(char(" .. table.concat({bulkDetermineRandomNumber(string.byte(str, 1, #str))}, ", ") .. "))" .. ("--[[%s]]"):format(string.reverse(str))
    return new
end

-------
-- Characters and operators to randomly choose from
local letters = "abcdefghijklmnopqrstuvwxyz"
local operators = {"and", "or"}
local comparators = {"==", "~="}

-- Get a random letter
local function randChar(exempt)
	local index = math.random(1, #letters)
	local char = letters:sub(index, index)
	
	if exempt and exempt == char then
		repeat
			index = math.random(1, #letters)
			char = letters:sub(index, index)
		until exempt ~= char
	end
	
	return char;
end

local function randTableIndex(targetChar)
  local foriMax = math.random(1, 4)
  local targetIndex = math.random(1, foriMax)
  
  local str = '({'
  for i = 1, foriMax do
    if i == targetIndex then
      str = str .. "'" .. targetChar .. "'"
    else
      str = str .. "'" .. randChar() .. "'"
    end
    
    if i ~= foriMax then
      str = str .. ", "
    end
  end
  
  str = str .. "})[" .. targetIndex .. "]"
  return str;
end

-- Get a random operator
local function randOp()
	return operators[math.random(1, #operators)]
end

-- Get a random comparator
local function randCmp()
	return comparators[math.random(1, #comparators)]
end

local function generateAndOr(targetChar)
	local amountBeforeResultingTarget = math.random(1, 10)
	local amountAfterResultingTarget = math.random(1, 10)
	
	local newStr = ''
	
	for i = 1, amountBeforeResultingTarget do
		if math.random(4) <= 3 then
			if math.random(8) == 8 then
				newStr = newStr .. '(function(...) return ... end)("' .. randChar() .. '") and '
			else
				newStr = newStr .. '"' .. randChar() .. '" and '
			end
		else
			newStr = newStr .. '(__' .. randChar() .. ') or '
		end
	end
	
	newStr = newStr .. '"' .. targetChar .. '" or '
	
	for i = 1, amountAfterResultingTarget do
		if i == amountAfterResultingTarget then
			if math.random(2) == 2 then
				if math.random(10) == 10 then
					newStr = newStr .. '(function(...) return ... end)("' .. randChar() .. '")'
				else
					newStr = newStr .. '"' .. randChar() .. '"'
				end
			else
				newStr = newStr .. '(__' .. randChar() .. ')'
			end
		else
			if math.random(2) == 2 then
				if math.random(15) == 15 then
					newStr = newStr .. '(function(...) return ... end)("' .. randChar() .. '") and '
				else
					newStr = newStr .. '"' .. randChar() .. '" and '
				end
			else
				newStr = newStr .. '(__' .. randChar() .. randChar() .. ') or '
			end
		end
	end
	
	return newStr;
end

local function generateComp(targetChar)
	local amountBeforeResultingTarget = math.random(1, 10)
	local amountAfterResultingTarget = math.random(1, 10)

	local newStr = ''

	for i = 1, amountBeforeResultingTarget do
		local char1 = randChar()
		local comp = randCmp()
		
		local char2;
		
		if comp == comparators[1] then -- means (==)
			char2 = char1
		elseif comp == comparators[2] then -- means (~=)
			char2 = randChar(char1)
		end
		
		if math.random(5) == 5 then
		  newStr = newStr .. randTableIndex(char1) .. ' ' .. comp .. ' "' .. char2 .. '" and '
		else
		  newStr = newStr .. '"' .. char1 .. '" ' .. comp .. ' "' .. char2 .. '" and '
		end
	end

	newStr = newStr .. '"' .. targetChar .. '" or '

	for i = 1, amountAfterResultingTarget do
		if i == amountAfterResultingTarget then
			local char1 = randChar()
			local comp = randCmp()

			local char2;

			if comp == comparators[1] then -- means (==)
				char2 = char1
			elseif comp == comparators[2] then -- means (~=)
				char2 = randChar(char1)
			end

			newStr = newStr .. '"' .. char1 .. '" ' .. comp .. ' "' .. char2 .. '" and "' .. randChar() .. '"'
		else
			local char1 = randChar()
			local comp = randCmp()

			local char2;

			if comp == comparators[1] then -- means (==)
				char2 = char1
			elseif comp == comparators[2] then -- means (~=)
				char2 = randChar(char1)
			end

			newStr = newStr .. '"' .. char1 .. '" ' .. comp .. ' "' .. char2 .. '" and '
		end
	end

	return newStr;
end

local function generateRandomExpression(targetChar, depth)
	if depth <= 0 then
		return '"' .. targetChar .. '"'
	end

	local exprType = math.random(1, 3)

	if exprType == 1 then
		return generateAndOr(targetChar)
	elseif exprType == 2 then
		return generateComp(targetChar)
	elseif exprType == 3 then
		return "(" .. generateRandomExpression(targetChar, depth-1) .. ") or (" .. generateRandomExpression(targetChar, depth-1) .. ")"
	end
end

local function stringToExtremeBoolean(input)
	local result = {}
	numToSkip = 0

	for i = 1, #input do
		if numToSkip > 0 then
			numToSkip = numToSkip - 1
		else
			local char = input:sub(i, i)
			local expr;
			if (char ~= "\\") then
				expr = "(" .. generateRandomExpression(char, 3 + math.random(0, 2)) .. ")"
			else
				local numByte = ""

				for j = 0, 2 do
					if tonumber(input:sub(i + 1, i + 1 + j)) then
						numByte = input:sub(i + 1, i + 1 + j)
					elseif j ~= 0 then
						numToSkip = j
						break
					end
				end

				if #numByte > 0 then
					expr = '"\\' .. numByte .. '"'
				else
					expr = '"\\' .. input:sub(i + 1, i + 1) .. '"'
					numToSkip = 1
				end
			end
			table.insert(result, expr)
		end
	end

	return table.concat(result, " .. ")
end
-------

local print = print or io.write
print("Converting sample.txt ...\n")

local output = {}

local file = assert(io.open("sample.txt", "r"))
io.input(file)

for line in io.lines() do
    --print(line)

	line = line:gsub('%b""', function(a)
		if #a == 2 then return "''--[[string contains nothing]]" end
		a = a:sub(2, #a-1)
		--return ReplaceStringWithUgly(a)
		return "("..stringToExtremeBoolean(a)..")"
	end)

	--[[line = line:gsub("%d+", function(a)
		return "(" .. determineRandomNumber(tonumber(a)) .. ")"
	end)]]

    table.insert(output, line)
end

file:close()

--[[local file = assert(io.open("__ANTIDECOMPILEADDITION.txt", "r")) -- nonexistent on github ahahahaha!

if file then
	io.input(file)
	for line in io.lines() do
    	table.insert(output, line)
	end
	file:close()
end]]

local file = assert(io.open("converted.txt", "w"))
file:write(table.concat(output, "\n"))

print("Done")
