-- Notice: This file is for Luau-LSP to be able to provide Luwow Studio help in IDEs
-- It is recommended that if you make your own application that you use this same form.
return {
    luau = {
        languagemode = "strict",
        aliases = {
            -- This is relative to the directory where .config.luau is located.
            Luwow = "./build/generated/types",
            App = "./src/scripts"
        },
        -- This is used by the compiler to find the libraries when packed.
        -- It is ignored if you bundle static libraries into your binary.
        dlls = "./build/bin/Release/libraries"
    }
}
