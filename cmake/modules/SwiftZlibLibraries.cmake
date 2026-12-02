# LZ77, Zlib and GZip as Swift libraries, shared or static as BUILD_SHARED_LIBS says, installed
# where the Swift resource directory keeps a system's libraries and modules.

option(BUILD_SHARED_LIBS "Build shared libraries" ON)

set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_Swift_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/swift)

# The Swift resource directory's name for the system: `linux`.
if(NOT SWIFT_SYSTEM_NAME)
    string(TOLOWER "${CMAKE_SYSTEM_NAME}" SWIFT_SYSTEM_NAME)
endif()

# The directory of the resource directory that holds modules for the target's architecture.
# When cross compiling, set this (or CMAKE_SYSTEM_PROCESSOR) to the target's.
if(NOT SWIFT_SYSTEM_ARCH)
    set(SWIFT_SYSTEM_ARCH "${CMAKE_SYSTEM_PROCESSOR}")
endif()

set(SWIFTZLIB_INSTALL_LIBDIR "lib/swift/${SWIFT_SYSTEM_NAME}" CACHE STRING
    "Where libraries install, under the prefix")
set(SWIFTZLIB_INSTALL_SWIFTMODULEDIR "${SWIFTZLIB_INSTALL_LIBDIR}/${SWIFT_SYSTEM_ARCH}" CACHE STRING
    "Where Swift modules install, under the prefix")

# Adds one of the Swift libraries, named for its module, from the Swift sources in
# Sources/<name>.
function(swiftzlib_add_library name)
    file(GLOB sources CONFIGURE_DEPENDS ${PROJECT_SOURCE_DIR}/Sources/${name}/*.swift)
    add_library(${name} ${sources})
    target_compile_options(${name} PRIVATE -parse-as-library)
    set_target_properties(${name} PROPERTIES
        INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_Swift_MODULE_DIRECTORY})
    install(TARGETS ${name}
        ARCHIVE DESTINATION ${SWIFTZLIB_INSTALL_LIBDIR}
        LIBRARY DESTINATION ${SWIFTZLIB_INSTALL_LIBDIR}
        RUNTIME DESTINATION bin)
    install(FILES
            ${CMAKE_Swift_MODULE_DIRECTORY}/${name}.swiftmodule
            ${CMAKE_Swift_MODULE_DIRECTORY}/${name}.swiftdoc
        DESTINATION ${SWIFTZLIB_INSTALL_SWIFTMODULEDIR}
        OPTIONAL)
endfunction()

swiftzlib_add_library(LZ77)

swiftzlib_add_library(Zlib)
target_link_libraries(Zlib PUBLIC LZ77)

swiftzlib_add_library(GZip)
target_link_libraries(GZip PUBLIC LZ77)
