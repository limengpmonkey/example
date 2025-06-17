
SET(CMAKE_SYSTEM_NAME Linux)  #支持Linux，QNX，WindowsCE，Android
# set(CMAKE_SYSTEM_VERSION 7.0.0)
set(CMAKE_SYSTEM_PROCESSOR aarch64) # value : x86_64 AMD64 aarch64 arm.*

SET(TOOLCHAIN_PATH /apollo/src/sdk/sysroots/x86_64-oesdk-linux/usr)

# specify the cross compiler
SET(CMAKE_C_COMPILER "${TOOLCHAIN_PATH}/bin/aarch64-oe-linux/aarch64-oe-linux-gcc")
SET(CMAKE_CXX_COMPILER "${TOOLCHAIN_PATH}/bin/aarch64-oe-linux/aarch64-oe-linux-g++")

# set(CMAKE_CXX_FLAGS "-mfix-cortex-a53-835769 ${CMAKE_CXX_FLAGS}")

# add_definitions("-std=c++11")
add_definitions("-pthread")
add_definitions("-ldl")
add_definitions("-fPIC")

set(CMAKE_SYSROOT "/apollo/src/sdk/sysroots/aarch64-oe-linux")


SET(CMAKE_FIND_ROOT_PATH /apollo/src/sdk/sysroots/aarch64-oe-linux)
SET(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
SET(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
