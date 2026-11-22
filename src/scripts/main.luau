local gui = require("@Luwow/gui")
local fs = require("@Luwow/fs")

local guipod: {gui.Descriptor} = {
	{ Name = "Window", Type = "Window", Title = "Luwow Studio", Size = { 400, 400 }, },
	{ Name = "MenuBar", Type = "MenuBar", Parent = "Window", },
	{ Name = "FileMenu", Type = "Menu", Title = "&File", Parent = "MenuBar", },
	{ Name = "OpenFile", Type = "MenuItem", Title = "&Open File...", Parent = "FileMenu", },
	{ Name = "NameLabel", Type = "TextLabel", Text = "Name", Size = { 60, 20 }, Position = { 40, 40 }, Parent = "Window", },
	{ Name = "NameBox", Type = "TextBox", Text = "", Size = { 200, 24 }, Position = { 110, 38 }, Parent = "Window", },
	{ Name = "ContentsLabel", Type = "TextLabel", Text = "Contents",  Size = { 60, 20 },  Position = { 40, 80 }, Parent = "Window", },
	{ Name = "ContentsArea", Type = "TextArea", Text = "", Size = { 280, 100 }, Position = { 40, 104 }, Parent = "Window", },
}

local controls = {gui.Control}
for i, descriptor: any in ipairs(guipod) do
	local name = descriptor.Name or ""
	if descriptor.Type == "Window" then
		controls[name] = gui.createComponent(descriptor)
	else
		-- Validate parent for non-window control is specified and exists
		if descriptor.Parent == nil or typeof(descriptor.Parent) ~= "string" then
			error("Parent not specified for non-window control " .. descriptor.Name)
		end
		if controls[descriptor.Parent] == nil then
			error("Parent: " .. descriptor.Parent .. " not found while trying to create " .. name)
		end
		controls[name] = controls[descriptor.Parent]:add(descriptor)
	end
end

function dump(control: gui.Control, level: number?)
	if control == nil then return end
	local l = if level == nil then 0 else level
	local space = ""
	for i = 1, l do
		space = space .. "  "
	end
	if control.Name ~= nil then
		print(space .. control.Name)
	end
	for i, child in ipairs(control:getChildren() :: any) do
		dump((child :: any) :: gui.Control, l + 1)
	end
end
if dump then end

--dump(controls.Window) -- Show the tree of nodes in the Window control.

local function layout(size: {number})
	local newWidth = if size[1] - 160 < 1 then 1 else size[1] - 160
	controls.NameBox.Size = { newWidth, 24 }
	local newAreaWidth = if size[1] - 80 < 1 then 1 else size[1] - 80
	local newAreaHeight = if size[2] - 224 < 1 then 1 else size[2] - 224
	controls.ContentsArea.Size = { newAreaWidth, newAreaHeight }
end
controls.Window:bindToPropertyChanged("Size"):Connect(layout)
layout(controls.Window.Size) -- Layout the controls of the window before we show it.

controls.OpenFile.OnSelected:Connect(function()
	local paths = gui.showFileDialog({
		Type = "FileDialog" :: "FileDialog",
		Mode = "OpenFile" :: "OpenFile",
		Title = "Open File",
		Filters = {
			{ Name = "Text Files", Extensions = { "txt", "luau", "lua" } },
			{ Name = "All Files", Extensions = { "*" } },
		},
	}, controls.Window)
	if paths then
		controls.NameBox.Text = paths[1]
		controls.ContentsArea.Text = fs.readFile(paths[1])
	else
		print("Open file cancelled")
	end
end)

controls.Window:show()
