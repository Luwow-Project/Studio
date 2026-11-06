-- Luwow Studio C++ Bundled Application
local template = {
    Name = "Luwow Dynamic Linked Application"
}

-- Default for CMakeLists
template.CMakeLists = [[
  TODO: Copy/Paste CMakeLists.txt file from Luwow Studio and put it here.
]]

-- Folder for VSCode project files
template[".vscode"] = {
    [""] = [[]]
}

local known_submodules = {
    ["extern/core"] = {
        path = "extern/core",
        url = "https://github.com/Luwow-Project/Core",
    },
    ["extern/luau"] = {
        path = "extern/luau",
        url = "https://github.com/luau-lang/luau",
    },
    ["libraries/gui"] = {
        path = "libraries/gui",
        url = "https://github.com/Luwow-Project/GUI",
    },
    ["libraries/task"] = {
        path = "libraries/task",
        url = "https://github.com/Luwow-Project/Task",
    },
    ["libraries/fs"] = {
        path = "libraries/fs",
        url = "https://github.com/Luwow-Project/Filesystem",
    },
    ["libraries/signal"] = {
        path = "libraries/signal",
        url = "https://github.com/Luwow-Project/Signal",
    },
    ["libraries/net"] = {
        path = "libraries/net",
        url = "https://github.com/Luwow-Project/Net",
    },
    ["extern/libuv"] = {
        path = "extern/libuv",
        url = "https://github.com/libuv/libuv",
    },
}

function template.registerSubmodules(submodules: {[string]: {path: string, url: string}})
    for name, module in submodules do
        --os.execute
        print("git submodule add " .. module.url .. " " .. module.path)
    end
end

export type TemplateOptions = {
    Name: string,
}

function template:generate(templateOptions: TemplateOptions) : {}
    local realizedTemplate = {}
    realizedTemplate.CMakeLists = template.CMakeLists
    -- TODO: Replace all Template with templateOptions.Name
    -- TODO: Replace all TEMPLATE with templateOptions.ALL_CAPS_NAME
    -- ...
    -- TODO: Download latest Luwow-Project release from https://github.com/Luwow-Project/Release/releases/latest
    -- Replace the redirect ending in tag/v####.##.## to get the download URLs.
    return realizedTemplate
end

return template