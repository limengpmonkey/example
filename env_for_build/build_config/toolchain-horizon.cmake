############### 设置环境变量 ########################
# export PATH=$PATH:/apollo/toolchain/horizon/gcc-ubuntu-9.3.0-2020.03-x86_64-aarch64-linux-gnu/bin
# export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/apollo/toolchain/horizon/gcc-ubuntu-9.3.0-2020.03-x86_64-aarch64-linux-gnu/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH/aarch64-linux-gnu/lib
####################################################

SET(CMAKE_SYSTEM_NAME Linux)  #支持Linux，QNX，WindowsCE，Android
# set(CMAKE_SYSTEM_VERSION 7.0.0)
set(CMAKE_SYSTEM_PROCESSOR aarch64) # value : x86_64 AMD64 aarch64 arm.*

SET(TOOLCHAIN_PATH /apollo/src/appsdk/toolchain/arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu)

# specify the cross compiler
SET(CMAKE_C_COMPILER "${TOOLCHAIN_PATH}/bin/aarch64-none-linux-gnu-gcc")
SET(CMAKE_CXX_COMPILER "${TOOLCHAIN_PATH}/bin/aarch64-none-linux-gnu-g++")

# set(CMAKE_CXX_FLAGS "-mfix-cortex-a53-835769 ${CMAKE_CXX_FLAGS}")

# add_definitions("-std=c++11")
add_definitions("-pthread")
add_definitions("-ldl")
add_definitions("-fPIC")

set(CMAKE_SYSROOT "${TOOLCHAIN_PATH}/aarch64-none-linux-gnu/libc")

SET(CMAKE_FIND_ROOT_PATH /apollo/src)
SET(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
SET(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
