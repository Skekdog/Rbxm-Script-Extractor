local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

local inputPath = process.args[1]

local file = fs.readFile(inputPath)

local function walk(instance: roblox.Instance): ()
	if instance:IsA("ModuleScript") or instance:IsA("Script") or instance:IsA("LocalScript") then
		local moduleScript = (instance :: any) :: ModuleScript
		local replaced = instance:GetFullName():gsub("%.", "\\")
		local split = replaced:split("\\")
		local folder = table.concat(split, "\\", 1, #split - 1)

		local fileName = split[#split]

		local index = 0
		while fs.isDir(folder .. index) do
			index += 1
		end

		folder ..= if index > 0 then index else ""

		print(folder)
		if not fs.isDir(folder) then
			fs.writeDir(folder)
		end

		replaced = folder .. (if folder ~= "" then "\\" else "") .. fileName

		index = 0
		while fs.isFile(replaced .. index .. ".luau") do
			index += 1
		end

		replaced ..= if index > 0 then index else "" .. "." .. instance.ClassName .. ".luau"

		fs.writeFile(replaced, moduleScript.Source)
	end
	for _, v in instance:GetChildren() do
		walk(v)
	end
end

for _, v in roblox.deserializeModel(file) do
	walk(v)
end