local gui = require("@Luwow/gui")

local function createControls(plainOldDataGuiTable: {gui.Descriptors}) : {[string]: gui.Controls}
	local controls: {[string]: gui.Controls} = {}
	for i, descriptor: any in ipairs(plainOldDataGuiTable) do
		local name = descriptor.Name or ""
		if descriptor.Type == "Window" then
			controls[name] = (gui :: any).createComponent(descriptor)
		else
			-- Validate parent for non-window control is specified and exists
			if descriptor.Parent == nil or typeof(descriptor.Parent) ~= "string" then
				error("Parent not specified for non-window control " .. descriptor.Name)
			end
			if controls[descriptor.Parent] == nil then
				error("Parent: " .. descriptor.Parent .. " not found while trying to create " .. name)
			end
			local parent = controls[descriptor.Parent] :: any
            if parent.add == nil or typeof(parent.add) ~= "function" then
                error("Parent: " .. descriptor.Parent .. " can not have children while adding " .. name)
            end
			descriptor.Parent = nil -- TODO: Remove this when GUI removes Parent details from descriptors.
			controls[name] = parent:add(descriptor)
		end
	end
	return controls
end

return {
    createControls = createControls
}