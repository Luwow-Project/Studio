add_executable(LuwowStudio)
target_include_directories(LuwowStudio PRIVATE
    ${LUWOW_STUDIO_ROOT}
    ${ENGINE_ROOT}
)
target_link_libraries(LuwowStudio PRIVATE
    Luwow.Engine
)
set_target_properties(LuwowStudio PROPERTIES OUTPUT_NAME runstudio)
target_sources(LuwowStudio PRIVATE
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

# All the script files which go into making Luwow Studio. Note that main.luau should be first
set(SCRIPTS
    ${LUWOW_SCRIPTS_ROOT}/main.luau
    ${LUWOW_SCRIPTS_ROOT}/utils.luau
    ${LUWOW_SCRIPTS_ROOT}/ApplicationDialog/dialog.luau
    ${LUWOW_SCRIPTS_ROOT}/ApplicationDialog/modules.luau
)

set(FINAL_NAME "studio")
set(FINAL_OUTPUT $<TARGET_FILE_DIR:LuwowStudio>/${FINAL_NAME}$<TARGET_FILE_SUFFIX:LuwowStudio>)
if(WIN32)
    add_custom_command(
        TARGET LuwowStudio POST_BUILD
        COMMAND $<TARGET_FILE:Luwow.Compile>
            -c ${CMAKE_SOURCE_DIR}/.config.luau
            -s ${SCRIPTS}
            -r $<TARGET_FILE:LuwowStudio>
            -e ${FINAL_OUTPUT}
            -w
    )
else()
    add_custom_command(
        TARGET LuwowStudio POST_BUILD
        COMMAND $<TARGET_FILE:Luwow.Compile>
            -c ${CMAKE_SOURCE_DIR}/.config.luau
            -s ${SCRIPTS}
            -r $<TARGET_FILE:LuwowStudio>
            -e ${FINAL_OUTPUT}
    )
endif()