
# this is required
set(CMAKE_SYSTEM_NAME QNX)  #支持Linux，QNX，WindowsCE，Android
#set(CMAKE_SYSTEM_VERSION 7.0.0)
set(CMAKE_SYSTEM_PROCESSOR aarch64) # value : x86_64 AMD64 aarch64 arm.*
set(QNX_ARCH aarch64)
set(QNX_HOST $ENV{QNX_HOST})
set(QNX_TARGET $ENV{QNX_TARGET})

# specify the cross compiler
set(CMAKE_C_COMPILER ${QNX_HOST}/usr/bin/aarch64-unknown-nto-qnx7.1.0-gcc-8.3.0)
set(CMAKE_C_COMPILER_TARGET gcc_ntoaarch64le)
set(CMAKE_CXX_COMPILER ${QNX_HOST}/usr/bin/aarch64-unknown-nto-qnx7.1.0-gcc-8.3.0)
set(CMAKE_CXX_COMPILER_TARGET gcc_ntoaarch64le_cxx)


 unset(CMAKE_CXX_FLAGS CACHE)
 add_definitions("-D_QNX_SOURCE -DASIO_HAS_PTHREADS")
# add_definitions("-std=c++11")

SET(CMAKE_FIND_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR}/src/gtest)
SET(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM ${CMAKE_CURRENT_SOURCE_DIR}/src/gtest)
SET(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ${CMAKE_CURRENT_SOURCE_DIR}/src/gtest)
SET(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ${CMAKE_CURRENT_SOURCE_DIR}/src/gtest)
