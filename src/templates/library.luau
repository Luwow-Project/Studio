-- Luwow Studio C++ Library Template
local template = {
    Name = "Luau C++ Library"
}

-- Default for CMakeLists
template.CMakeLists = [[
  TODO: Copy/Paste CMakeLists.txt file from GUI and put it here.
]]

template.LibraryType = [[-- This is the type system for TemplateName
-- Notice: The contents of this types file enables Luau-LSP and Luau compiler to
-- call your native methods properly.

local TemplateName = {}

--[=[
    Description of what functionNameHere does.

	@param firstParamNameHere Description of the first parameter.
	@param nextParamNameHere Description of the next parameter.
    @return Description of the return value here.
]=]
function TemplateName.functionNameHere(firstParamNameHere: any, nextParamNameHere: any): ()
    return nil :: any
end

return table.freeze(TemplateName)
]]

export type TemplateOptions = {
    Name: string,
}

-- Helper method to replace all occurrences of toFind with replaceWith in source
function replaceAll(source: string, options: TemplateOptions): string
    -- TODO: find/replace all TemplateName -> options.Name
    return source
end

function template:generate(templateOptions: TemplateOptions) : {}
    local realizedTemplate = {}
    realizedTemplate.CMakeLists = replaceAll(template.CMakeLists, templateOptions)
    realizedTemplate.scripts = {}
    realizedTemplate.scripts[templateOptions.Name .. ".luau"] = replaceAll(template.LibraryType, templateOptions)
    return realizedTemplate
end

return template