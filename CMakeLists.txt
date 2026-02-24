cmake_minimum_required(VERSION 3.22)

project(embedded_systems_scaffold LANGUAGES C CXX ASM)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT DEFINED TARGET_PLATFORM)
  set(TARGET_PLATFORM embedded CACHE STRING "Build platform")
endif()

if(NOT TARGET_PLATFORM STREQUAL "embedded")
  message(FATAL_ERROR "This scaffold currently supports TARGET_PLATFORM=embedded only.")
endif()

if(NOT DEFINED BOARD)
  set(BOARD stm32f407g-discovery CACHE STRING "Board profile")
endif()

set(BOARD_DIR "${CMAKE_SOURCE_DIR}/boards/${BOARD}")
set(LINKER_SCRIPT "${BOARD_DIR}/linker.ld")
set(BOARD_PROFILE "${BOARD_DIR}/board.cmake")

if(NOT EXISTS "${LINKER_SCRIPT}")
  message(FATAL_ERROR "Linker script not found: ${LINKER_SCRIPT}")
endif()

if(NOT EXISTS "${BOARD_PROFILE}")
  message(FATAL_ERROR "Board profile not found: ${BOARD_PROFILE}")
endif()

include("${BOARD_PROFILE}")

if(NOT DEFINED BOARD_CPU)
  message(FATAL_ERROR "BOARD_CPU must be set by ${BOARD_PROFILE}")
endif()

set(BOARD_ARCH_FLAGS -mcpu=${BOARD_CPU} -mthumb)
if(DEFINED BOARD_FLOAT_ABI AND BOARD_FLOAT_ABI)
  list(APPEND BOARD_ARCH_FLAGS -mfloat-abi=${BOARD_FLOAT_ABI})
endif()
if(DEFINED BOARD_FPU AND BOARD_FPU)
  list(APPEND BOARD_ARCH_FLAGS -mfpu=${BOARD_FPU})
endif()

add_library(platform STATIC
  libs/platform/src/platform.cpp
)
target_include_directories(platform PUBLIC libs/platform/include)
target_compile_options(platform PRIVATE ${BOARD_ARCH_FLAGS})

add_executable(firmware.elf
  apps/blinky_stub/src/startup.c
  apps/blinky_stub/src/main.cpp
)
target_link_libraries(firmware.elf PRIVATE platform)
target_compile_options(firmware.elf PRIVATE
  ${BOARD_ARCH_FLAGS}
  -ffreestanding
  -fdata-sections
  -ffunction-sections
  $<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>
  $<$<COMPILE_LANGUAGE:CXX>:-fno-rtti>
  $<$<COMPILE_LANGUAGE:CXX>:-fno-threadsafe-statics>
)
target_link_options(firmware.elf PRIVATE
  ${BOARD_ARCH_FLAGS}
  -T${LINKER_SCRIPT}
  -Wl,-Map=${CMAKE_BINARY_DIR}/firmware.map
  -Wl,--gc-sections
  -nostartfiles
  -nostdlib
)
set_target_properties(firmware.elf PROPERTIES
  OUTPUT_NAME firmware
  SUFFIX .elf
)

if(CMAKE_OBJCOPY)
  add_custom_command(TARGET firmware.elf POST_BUILD
    COMMAND "${CMAKE_OBJCOPY}" -O binary "$<TARGET_FILE:firmware.elf>" "${CMAKE_BINARY_DIR}/firmware.bin"
    COMMENT "Generating firmware.bin"
  )
endif()

if(CMAKE_SIZE)
  add_custom_command(TARGET firmware.elf POST_BUILD
    COMMAND "${CMAKE_SIZE}" "$<TARGET_FILE:firmware.elf>"
    COMMENT "Firmware size"
  )
endif()
