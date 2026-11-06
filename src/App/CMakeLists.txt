add_executable(LuwowStudio)
target_include_directories(LuwowStudio PRIVATE
    ${LUWOW_STUDIO}
    ${ENGINE_ROOT}
)
target_link_libraries(LuwowStudio PRIVATE
    Luwow.Engine
)
set_target_properties(LuwowStudio PROPERTIES OUTPUT_NAME studio)
target_sources(LuwowStudio PRIVATE
    getExecutablePath.h
    main.cpp
    ${RUN_SCRIPT_ROOT}/StaticModules.h
)
target_include_directories(LuwowStudio PRIVATE ${RUN_SCRIPT_ROOT})

# Libraries statically bound into runpackage, like runscript, the default source registers none
if(LUWOW_STATIC_MODULES_SOURCE)
    target_sources(LuwowStudio PRIVATE ${LUWOW_STATIC_MODULES_SOURCE})
    target_link_libraries(LuwowStudio PRIVATE ${LUWOW_STATIC_MODULE_TARGETS})
else()
    target_sources(LuwowStudio PRIVATE ${RUN_SCRIPT_ROOT}/StaticModules.cpp)
endif()

# Exports the Luau API so runpackage can load module DLLs
if(COMMAND luwow_enable_module_host)
    luwow_enable_module_host(LuwowStudio)
endif()
