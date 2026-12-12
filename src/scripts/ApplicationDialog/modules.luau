export type extern = {
    type: "extern",
    path: string,
    url: string,
    neededFor: string?,
}

export type library = {
    type: "library",
    path: string,
    url: string,
    alias: string,
    description: string,
    dllFrom: string,
}

local modules: {extern | library} = {
    -- External Modules
    {
        type = "extern",
        path = "extern/core",
        url = "https://github.com/Luwow-Project/Core",
    },
    {
        type = "extern",
        path = "extern/luau",
        url = "https://github.com/luau-lang/luau",
    },
    {
        type = "extern",
        neededFor = "@Luwow/task",
        path = "extern/libuv",
        url = "https://github.com/libuv/libuv",
    },
    -- Luwow libraries
    {
        type = "library",
        path = "libraries/fs",
        url = "https://github.com/Luwow-Project/Filesystem",
        alias = "@Luwow/fs",
        description = "A filesystem library for the Luwow project.",
        dllFrom = "Release-Libraries",
    },
    {
        type = "library",
        path = "libraries/io",
        url = "https://github.com/Luwow-Project/IO",
        alias = "@Luwow/io",
        description = "An input/output library for the Luwow Project.",
        dllFrom = "Release-Libraries",
    },
    {
        type = "library",
        path = "libraries/gui",
        url = "https://github.com/Luwow-Project/GUI",
        alias = "@Luwow/gui",
        description = "Cross-platform GUI library for Luwow-Project",
        dllFrom = "Release-Libraries",
    },
    {
        type = "library",
        path = "libraries/net",
        url = "https://github.com/Luwow-Project/Net",
        alias = "@Luwow/net",
        description = "A TCP and UDP networking library for Luwow-Project.",
        dllFrom = "Release-Libraries",
    },
    {
        type = "library",
        path = "libraries/task",
        url = "https://github.com/Luwow-Project/Task",
        alias = "@Luwow/task",
        description = "A task library module for Luwow.",
        dllFrom = "Release-Libraries",
    },
    {
        type = "library",
        path = "libraries/signal",
        url = "https://github.com/Luwow-Project/Signal",
        alias = "@Luwow/signal",
        description = "A lightwieght signal library for the Luwow Project.",
        dllFrom = "Release-Libraries",
    },
}

return modules