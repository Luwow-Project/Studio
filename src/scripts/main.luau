local gui = require("@Luwow/gui")
local fs = require("@Luwow/fs")

local window = gui.createComponent({
    Title = "Luwow Studio",
    Type = "Window" :: "Window",
    Position = { 0, 0 },
    Size = { 400, 400 },
})

function dump(name, node)
	if not node then return end
	print("Dumping " .. name)
	if node.Name then
		print("Node.Name: " .. node.Name)
	end
	local children = node:getChildren()
	if type(children) == "table" then
		for key, child in pairs(children) do
			print("key " .. tostring(key) .. " child:")
			dump(key, child)
		end
	end
end
if dump then end

local menuBar = window:add({
	Type = "MenuBar" :: "MenuBar",
	Name = "MenuBar",
	Children = {
		{
			Type = "Menu" :: "Menu",
			Name = "FileMenu",
			Title = "&File",
			Children = {
				{
					Type = "MenuItem" :: "MenuItem",
					Name = "Demo",
					Title = "&Demo",
				},
				{
					Type = "MenuItem" :: "MenuItem",
					Name = "OpenFile",
					Title = "&Open File...",
				},
			},
		},
	},
})

local fileMenu = menuBar:getChildren()[1] :: gui.Menu
local openFile = fileMenu:getChildren()[2] :: gui.MenuItem

local _nameLabel = window:add({
  Type = "TextLabel" :: "TextLabel",
  Text = "Name",
  Size = { 60, 20 },
  Position = { 40, 40 },
})

local nameBox = window:add({
  Type = "TextBox" :: "TextBox",
  Text = "",
  Size = { 200, 24 },
  Position = { 110, 38 },
})

local _notesLabel = window:add({
  Type = "TextLabel" :: "TextLabel",
  Text = "Notes",
  Size = { 60, 20 },
  Position = { 40, 80 },
})

local notesArea = window:add({
  Type = "TextArea" :: "TextArea",
  Text = "",
  Size = { 280, 100 },
  Position = { 40, 104 },
})

local function layout(size: {number})
	local newWidth = if size[1] - 160 < 1 then 1 else size[1] - 160
	nameBox.Size = { newWidth, 24 }
	local newAreaWidth = if size[1] - 80 < 1 then 1 else size[1] - 80
	local newAreaHeight = if size[2] - 224 < 1 then 1 else size[2] - 224
	notesArea.Size = { newAreaWidth, newAreaHeight }
end
window:bindToPropertyChanged("Size"):Connect(layout)
layout(window.Size) -- Layout the controls of the window before we show it.

nameBox:bindToPropertyChanged("Text"):Connect(function(text)
  --print("Name changed: " .. text)
end)

notesArea:bindToPropertyChanged("Text"):Connect(function(text)
  --print("Notes changed (" .. #text .. " chars)")
end)

openFile.OnSelected:Connect(function()
	local paths = gui.showFileDialog({
		Type = "FileDialog" :: "FileDialog",
		Mode = "OpenFile" :: "OpenFile",
		Title = "Open File",
		Filters = {
			{ Name = "Text Files", Extensions = { "txt", "luau", "lua" } },
			{ Name = "All Files", Extensions = { "*" } },
		},
	}, window)
	if paths then
		nameBox.Text = paths[1]
		notesArea.Text = fs.readFile(paths[1])
	else
		print("Open file cancelled")
	end
end)

window:show()
