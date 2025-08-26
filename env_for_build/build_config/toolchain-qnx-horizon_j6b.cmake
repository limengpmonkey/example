
SET(CMAKE_SYSTEM_NAME QNX)  #支持Linux，QNX，WindowsCE，Android
# set(CMAKE_SYSTEM_VERSION 7.0.0)
set(CMAKE_SYSTEM_PROCESSOR aarch64le) # value : x86_64 AMD64 aarch64 arm.*
# set(QNX_ARCH aarch64)
set(QNX_HOST $ENV{QNX_HOST})
set(QNX_TARGET $ENV{QNX_TARGET})

# specify the cross compiler
set(CMAKE_C_COMPILER ${QNX_HOST}/usr/bin/aarch64-unknown-nto-qnx8.0.0-gcc)
#set(CMAKE_C_COMPILER_TARGET gcc_ntoaarch64le)
set(CMAKE_CXX_COMPILER ${QNX_HOST}/usr/bin/aarch64-unknown-nto-qnx8.0.0-g++)
#set(CMAKE_CXX_COMPILER_TARGET "gcc_ntoaarch64le_gpp")

# set(CMAKE_C_FLAGS_INIT "-Vgcc/8.3.0,gcc_ntoaarch64le")
# set(CMAKE_CXX_FLAGS_INIT "-Vgcc/8.3.0,gcc_ntoaarch64le_cxx")

set(CMAKE_SYSROOT $ENV{QNX_TARGET})
# set(CMAKE_C_FLAGS "--sysroot=${CMAKE_SYSROOT}")
# set(CMAKE_CXX_FLAGS "--sysroot=${CMAKE_SYSROOT}")
#set(CMAKE_CXX_FLAGS "--sysroot=${CMAKE_SYSROOT} -std=c++03 -Wno-deprecated")

# set(CMAKE_EXE_LINKER_FLAGS "-lsocket")

 add_definitions("-D_QNX_SOURCE -DASIO_HAS_PTHREADS")
# add_definitions("-std=c++11")

SET(CMAKE_FIND_ROOT_PATH $ENV{QNX_TARGET})
SET(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
SET(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

