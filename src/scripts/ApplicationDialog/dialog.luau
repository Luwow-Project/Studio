local gui = require("@Luwow/gui")
local fs = require("@Luwow/fs")
local modules = require("@App/ApplicationDialog/modules")
local utils = require("@App/utils")

const lineEnding = "\r\n" -- Used by Microsoft Windows. For other OSes, it's maybe better to use "\n"
const osScriptExtension = ".bat" -- Windows

local function createApplicationDialog() : gui.Window
    local notSpecifiedText = "[Not Specified]"
    local createAppDialog: {gui.Descriptors} = {
        { Name = "Dialog", Type = "Window", Title = "Luwow Studio - Create Application", Size = { 500, 450 }, },
        { Name = "StaticBox", Type = "Checkbox", Caption = "Static Bound Libraries", Checked = false, Position = { 20, 20 }, Size = { 100, 20 }, Parent = "Dialog", },
        { Name = "LibraryLabel", Type = "TextLabel", Text = "Your libraries", Position = { 20, 45 }, Size = { 200, 20 }, Parent = "Dialog", },
        { Name = "LibraryList", Type = "ListView", Position = { 20, 70 }, Size = { 200, 150 }, Parent = "Dialog", },
        { Name = "AddLibraryLabel", Type = "TextLabel", Text = "Available libraries", Position = { 220, 45 }, Size = { 200, 20 }, Parent = "Dialog", },
        { Name = "AddLibraryList", Type = "ListView", Position = { 220, 70 }, Size = { 200, 150 }, Parent = "Dialog", },
        { Name = "RemoveLibraryButton", Type = "Button", Caption = "Remove Library", Position = { 20, 225 }, Size = { 150, 20 }, Parent = "Dialog", },
        { Name = "AddLibraryButton", Type = "Button", Caption = "Add Library", Position = { 220, 225 }, Size = { 150, 20 }, Parent = "Dialog", },
        { Name = "DestinationLabel", Type = "TextLabel", Text = "Desination folder:", Position = { 20, 250 }, Size = { 200, 20 }, Parent = "Dialog", },
        { Name = "DestinationBox", Type = "TextBox", Text = notSpecifiedText, Enabled = false, Position = { 20, 275 }, Size = { 400, 20 }, Parent = "Dialog", },
        { Name = "DestinationButton", Type = "Button", Caption = "Select Destination", Position = { 20, 300 }, Size = { 150, 20 }, Parent = "Dialog", },
        { Name = "Create", Type = "Button", Caption = "Create Application", Position = { 20, 325 }, Size = { 150, 20 }, Parent = "Dialog", },
        { Name = "Status", Type = "TextLabel", Text = "Status:", Position = { 20, 350 }, Size = { 400, 20 }, Parent = "Dialog", },
    }
    local dialog = utils.createControls(createAppDialog) :: {
        Dialog: gui.Window,
        StaticBox: gui.Checkbox,
        LibraryLabel: gui.TextLabel,
        LibraryList: gui.ListView,
        AddLibraryLabel: gui.TextLabel,
        AddLibraryList: gui.ListView,
        RemoveLibraryButton: gui.Button,
        AddLibraryButton: gui.Button,
        DestinationLabel: gui.TextLabel,
        DestinationBox: gui.TextBox,
        DestinationButton: gui.Button,
        Create: gui.Button,
        Status: gui.TextLabel,
    }

    local knownLibraries = {}
    for _, module in modules do
        if module.type == "library" then
            table.insert(knownLibraries, module.alias)
        end
    end
    dialog.AddLibraryList.Items = knownLibraries
    dialog.AddLibraryButton.OnPressed:Connect(function()
        local selectedIndex = dialog.AddLibraryList.SelectedIndex
        if not #selectedIndex then return end
        local item = dialog.AddLibraryList.Items[selectedIndex[1]]
        local listItems = dialog.LibraryList.Items
        for _, listItem in ipairs(listItems) do
            if item == listItem then return end
        end
        listItems[#listItems + 1] = item
        dialog.LibraryList.Items = listItems
    end)

    dialog.RemoveLibraryButton.OnPressed:Connect(function()
        local selectedIndex = dialog.LibraryList.SelectedIndex
        if not #selectedIndex then return end
        local item = dialog.LibraryList.Items[selectedIndex[1]]
        local listItems = {}
        for _, listItem in ipairs(dialog.LibraryList.Items) do
            if item ~= listItem then table.insert(listItems, listItem) end
        end
        dialog.LibraryList.Items = listItems
        dialog.LibraryList.SelectedIndex = {}
    end)

    dialog.DestinationButton.OnPressed:Connect(function()
        local destination = gui.showFileDialog({
            Type = "FileDialog",
            Mode = "OpenFolder",
            Title = "Select Application Destination",
        })
        if not destination or not destination[1] then
            dialog.Status.Text = "Status: Cancelled selecting destination."
            return
        end
        if fs.exists(destination[1]) then
            -- Maybe todo: Confirm user wants to overwrite folder
        end
        dialog.DestinationBox.Text = destination[1]
        dialog.Status.Text = "Status: Selected destination folder."
    end)

    dialog.Create.OnPressed:Connect(function()
        if dialog.DestinationBox.Text == notSpecifiedText then
            dialog.Status.Text = "Status: You must select a destination folder first."
            return
        end

        local destination = dialog.DestinationBox.Text
        if not fs.exists(destination) then
            dialog.Status.Text = "Status: Your destination does not exist."
            return
        end

        local staticBound = dialog.StaticBox.Checked
        local librariesByAlias = {}
        for _, library in ipairs(dialog.LibraryList.Items) do
            table.insert(librariesByAlias, library)
        end

        -- Step 1: Fetch statically bound libraries
        local externs = {}
        local libraryModules = {}
        if staticBound then
            -- Determine external modules needed:
            for _, module in modules do
                if module.type ~= "extern" then continue end
                if module.neededFor ~= nil then
                    local needed = false
                    for _, alias in ipairs(librariesByAlias) do
                        if alias == module.neededFor then
                            needed = true
                        end
                    end
                    if not needed then continue end
                end
                table.insert(externs, module)
            end

            for _, module in modules do
                if module.type ~= "library" then continue end
                for _, alias in ipairs(librariesByAlias) do
                    if module.alias == alias then
                        table.insert(libraryModules, module)
                    end
                end
            end

            -- Step 2: write scripts for downloading
            local setupScript = "git init"
            for _, module in externs do
                setupScript = setupScript .. lineEnding .. "git submodule add " .. module.url .. " " .. module.path
            end
            for _, module in libraryModules do
                setupScript = setupScript .. lineEnding .. "git submodule add " .. module.url .. " " .. module.path
            end

            fs.writeFile(destination .. "/setup" .. osScriptExtension, setupScript)

            -- Step 2: write CMakeLists
        end
        dialog.Dialog:close()
    end)

    return dialog.Dialog
end

return {
    createApplicationDialog = createApplicationDialog
}