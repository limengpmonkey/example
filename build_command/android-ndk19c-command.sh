#!/bin/bash

#set -x
set -o pipefail

lib="all"
OS="linux"
SOC="horizon-j6"
VERSION="N"

repositoryName="N"
repositoryExtranetURL="N"
rootPath=$(pwd)

ARGUMENTS_INSTALL=""

options=$(getopt -o h -l help,lib:,version:,os:,soc:, -- "$@")
 [ $? -eq 0 ] || {
    exit 1
}
eval set -- "$options"
while true; do
    case "$1" in
    -h | --help)
        get_help
        exit 0
        ;;
    --lib)
        shift;
        repository=$1
        ;;
     --os)
        shift;
        OS=$1
        ;;
     --soc)
        shift;
        SOC=$1
        ;;
      --version)
        shift;
        VERSION=$1
        ;;
    --)
        shift
        break
        ;;
    esac
    shift
done

android-ndk19c_build_env_prepared()
{
 
    local NDK=$1 

    if [ -z ${NDK} ]; then
        echo "please set env NDK before"
    fi

    export TOOLCHAIN=$NDK/toolchains/llvm/prebuilt/linux-x86_64
    export TARGET=aarch64-linux-android
    export API=28
    export AR=$TOOLCHAIN/bin/aarch64-linux-android-ar
    export CC=$TOOLCHAIN/bin/$TARGET$API-clang
    export AS=$CC
    export CXX=$TOOLCHAIN/bin/$TARGET$API-clang++
    export LD=$TOOLCHAIN/bin/aarch64-linux-android-ld
    export STRIP=$TOOLCHAIN/bin/aarch64-linux-android-strip
    export RANLIB=$TOOLCHAIN/bin/aarch64-linux-android-ranlib
    
    export nm=$TOOLCHAIN/bin/aarch64-linux-android-nm
    export READELF=$TOOLCHAIN/bin/aarch64-linux-android-readelf
    #export PATH=$PATH:/apollo/src/android-ndk-r19c/toolchains/llvm/prebuilt/linux-x86_64/bin
}

android-ndk19c_build_env_free()
{
    unset NDK
    unset TOOLCHAIN
    unset API
    unset AR
    unset AS
    unset CC
    unset CXX
    unset LD
    unset STRIP 
    
    if [ $1 = "openssl" ]; then
    
        unset ANDROID_NDK_HOME
        unset CFLAGS
    fi
}


release_path=${rootPath}/src/output
echo $release_path
cd ${rootPath}/src/${repository}
echo "current path:" 
pwd

export TARGET=aarch64-linux-android


echo "----------------begin to build: $repository -------- --------"
NDK_Path=${rootPath}/src/android-ndk-r19c
ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
export STRIP=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android-strip

if [ ${repository} = "apriltag" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "boost" ]; then
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            sed -i 's/using gcc/using clang : android : \/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android28-clang++ : <archiver>\/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android-ar :<ranlib>\/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android-ranlib /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            export CXXFLAGS="-isystem ${NDK_Path}/sysroot/usr/include/aarch64-linux-android -isystem ${NDK_Path}/sysroot/usr/include/c++/v1"
            android-ndk19c_build_env_prepared ${NDK_Path}
            ./b2 toolset=clang target-os=android architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context --without-python install -j16

elif [ ${repository} = "eigen" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_TESTING=OFF
            
elif [ ${repository} = "glog" ]; then
            cd ../gflags
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            make -j4
            make install
            
            cd ../../glog
            echo "building glog...."
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DBUILD_SHARED_LIBS=ON -DHAVE_EXECINFO_H=False -DBUILD_TESTING=False -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "gtest" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 
         
elif [ ${repository} = "jsoncpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28  -DJSONCPP_WITH_TESTS=OFF

elif [ ${repository} = "libyuv" ]; then             
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_PLATFORM=android-28 -DCMAKE_CXX_FLAGS="-march=armv8-a -mfpu=neon -mfloat-abi=softfp"
            
elif [ ${repository} = "log4cplus" ]; then
           mv ${rootPath}/src/catch/* ./catch
           mv ${rootPath}/src/threadpool/* ./threadpool
           
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "protobuf" ]; then
            android-ndk19c_build_env_prepared ${NDK_Path}
            ./autogen.sh            
            ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET 
#manual
elif [ ${repository} = "vsomeip" ]; then
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using clang : android : \/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android28-clang++ : <archiver>\/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android-ar :<ranlib>\/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android-ranlib /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            export CXXFLAGS="-isystem ${NDK_Path}/sysroot/usr/include/aarch64-linux-android -isystem ${NDK_Path}/sysroot/usr/include/c++/v1"
            android-ndk19c_build_env_prepared ${NDK_Path}
            ./b2 toolset=clang target-os=android architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context install -j16
            
            cd ../gtest
            #sed -i '142s/^/#/' googletest/CMakeLists.txt 
            #sed -i '143s/^/#/' googletest/CMakeLists.txt
            #sed -i '144s/^/#/' googletest/CMakeLists.txt
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gtest -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
           
           make -j4
           make install
            
            cd ../../vsomeip
            
            #sed -i '24i#define BOOST_ASIO_DISABLE_STD_ALLOCATOR 1' implementation/endpoints/src/client_endpoint_impl.cpp
            #sed -i '16i#include <boost/asio/detail/recycling_allocator.hpp>' implementation/endpoints/src/client_endpoint_impl.cpp
            sed -i 's/-pthread//g' CMakeLists.txt
            cd $(mkdir build && echo build)
            
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DGTEST_ROOT=${rootPath}/src/gtest -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_SYSTEM_LIBRARY=${release_path}/boost/lib/libboost_system.so -DBoost_THREAD_LIBRARY=${release_path}/boost/lib/libboost_thread.so -DBoost_FILESYSTEM_LIBRARY=${release_path}/boost/lib/libboost_filesystem.so

elif [ ${repository} = "x264" ]; then
             android-ndk19c_build_env_prepared ${NDK_Path}
             mv ./extras/inttypes.h ./extras/inttypes.h.bak
             mv ./extras/stdint.h ./extras/stdint.h.bak
             export AS=$CC
           # sed -i '124i#include <stdint.h>' common/common.h
          # sed -i 's/%.o: %.S/%.o: %.s/g' Makefile
            ./configure --prefix=${release_path}/${repository} --enable-pic --enable-shared --host=$TARGET
            
elif [ ${repository} = "x265" ]; then
            
            cd source
            sed -i 's/pthread//g' CMakeLists.txt
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev -DENABLE_STATIC=OFF -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DENABLE_ASSEMBLY=OFF -DENABLE_PIC=ON -DHAVE_PTHREAD=OFF

 elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

    
elif [ ${repository} = "abseil-cpp" ]; then
             sed -i 's/#define ABSL_OPTION_USE_STD_STRING_VIEW 2/#define ABSL_OPTION_USE_STD_STRING_VIEW 0/g' ./absl/base/options.h
             cd $(mkdir build && echo build)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DTHREADS_PREFER_PTHREAD_FLAG=OFF -DCMAKE_CXX_FLAGS="${CMAKE_CXX_FLAGS} -D_REENTRANT" -DCMAKE_CXX_STANDARD=17 -DCMAKE_CXX_STANDARD_REQUIRED=ON -DBUILD_TESTING=OFF

elif [ ${repository} = "benchmark" ]; then
            cd $(mkdir build && echo build)

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBENCHMARK_ENABLE_TESTING=OFF

elif [ ${repository} = "CLI11" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "openssl" ]; then
            android-ndk19c_build_env_prepared ${NDK_Path}
            export ANDROID_NDK_ROOT=${NDK_Path}
            
            export ANDROID_NDK_HOME=${NDK_Path}
            PATH=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config android-arm64
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/${repository}

elif [ ${repository} = "libevent" ]; then
    	    cd ../openssl
            android-ndk19c_build_env_prepared ${NDK_Path}
            export ANDROID_NDK_ROOT=${NDK_Path}
            export ANDROID_NDK_HOME=${NDK_Path}
            PATH=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config android-arm64
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/openssl no-docs
            make -j16
            make install       
    	    
    	    cd ../libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib:$LD_LIBRARY_PATH

    	    cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so

 elif [ ${repository} = "thrift" ]; then
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using clang : android : \/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android28-clang++ : <archiver>\/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android-ar :<ranlib>\/apollo\/src\/android-ndk-r19c\/toolchains\/llvm\/prebuilt\/linux-x86_64\/bin\/aarch64-linux-android-ranlib /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            export CXXFLAGS="-isystem ${NDK_Path}/sysroot/usr/include/aarch64-linux-android -isystem ${NDK_Path}/sysroot/usr/include/c++/v1"
            android-ndk19c_build_env_prepared ${NDK_Path}
            ./b2 toolset=clang target-os=android architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context --without-python install -j16

    	    cd ../openssl
            android-ndk19c_build_env_prepared ${NDK_Path}
            export ANDROID_NDK_ROOT=${NDK_Path}
            export ANDROID_NDK_HOME=${NDK_Path}
            PATH=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config android-arm64
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/openssl no-docs
            make -j16
            make install       
    	    
    	    cd ../libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib:$LD_LIBRARY_PATH

    	    cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libevent -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so

            make -j16
            make install
           
            cd ../../thrift
           sudo apt-get update
           sudo apt-get install -y bison flex byacc build-essential
           cd $(mkdir BUILD && echo BUILD)
    	   cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_ROOT=${release_path}/boost -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -Wno-dev -DBoost_SYSTEM_LIBRARY=${release_path}/boost/lib/libboost_system.so -DBoost_THREAD_LIBRARY=${release_path}/boost/lib/libboost_thread.so -DBoost_FILESYSTEM_LIBRARY=${release_path}/boost/lib/libboost_filesystem.so -DBoost_UNIT_TEST_FRAMEWORK_LIBRARY=${release_path}/boost/lib/libboost_unit_test_framework.so -DBoost_CHRONO_LIBRARY=${release_path}/boost/lib/libboost_chrono.so -DBoost_DATE_TIME_LIBRARY=${release_path}/boost/lib/libboost_date_time.so -DBoost_ATOMIC_LIBRARY=${release_path}/boost/lib/libboost_atomic.so -DLIBEVENT_ROOT=${release_path}/libevent -DOPENSSL_ROOT_DIR=${release_path}/openssl -DBUILD_TESTING=OFF -DBUILD_JAVA=OFF -DBUILD_JAVASCRIPT=OFF -DBUILD_NODEJS=OFF -DCMAKE_CXX_STANDARD=17 -DBUILD_TUTORIALS=OFF -DWITH_LIBEVENT=ON -DWITH_OPENSSL=ON -DBUILD_CPP=ON -DWITH_ZLIB=ON -DANDROID_STL=c++_shared -DANDROID_NATIVE_API_LEVEL=28 -DLIBEVENT_LIBRARIES=${release_path}/libevent/lib/libevent-2.1.so -DLIBEVENT_INCLUDE_DIRS=${release_path}/libevent/include -DBoost_PROGRAM_OPTIONS_LIBRARY=${release_path}/boost/lib/libboost_program_options.so -DBoost_RANDOM_LIBRARY=${release_path}/boost/lib/libboost_random.so
#manual    
elif [ ${repository} = "ceres-solver" ]; then
            cd ../gflags
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            make -j4
            make install
            
            cd ../../glog
            echo "building glog...."
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DBUILD_SHARED_LIBS=ON -DHAVE_EXECINFO_H=False -DBUILD_TESTING=False -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            make -j4
            make install
            cd ../../eigen
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            make -j4
            make install
           
           cd ../../ceres-solver
           sudo apt-get update
           sudo apt-get install libeigen3-dev -y
           export CMAKE_PREFIX_PATH=${release_path}/eigen/share/eigen3/cmake:$CMAKE_PREFIX_PATH
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Dglog_DIR=${release_path}/glog/lib/cmake/glog -DGLOG_INCLUDE_DIR=${release_path}/glog/include -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake/Eigen3Config.cmake -DGLOG_LIBRARY=${release_path}/glog/lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_TESTING=OFF -DBUILD_EXAMPLES=OFF -DEIGENSPARSE=OFF

elif [ ${repository} = "gflags" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "civetweb" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "json" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DJSON_BuildTests=OFF -DJSON_MultipleHeaders=ON

elif [ ${repository} = "osqp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "protobuf" ]; then
            android-ndk19c_build_env_prepared ${NDK_Path}
            ./autogen.sh
            ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET

elif [ ${repository} = "sqlite" ]; then
            android-ndk19c_build_env_prepared ${NDK_Path}
            cd ../tcl8.6.0/unix
            export tcl_cv_strtod_buggy=1
            export ac_cv_func_strtod=yes

            ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --host=$TARGET --disable-symbols CFLAGS="-fPIC" 
            make -j4 
            make install
            cd ../../sqlite
            ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=$TARGET --with-tcl=${release_path}/tcl/lib --enable-static=no

elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "uuid" ]; then
             android-ndk19c_build_env_prepared ${NDK_Path}
             sudo apt-get update
             sudo apt install autoconf automake libtool
             sudo ln -s /usr/bin/aclocal /usr/bin/aclocal-1.13
             sudo ln -s /usr/bin/automake /usr/bin/automake-1.13
             autoscan
             aclocal
             autoconf
             automake --add-missing
             sleep 2s
             export CFLAGS='-Wno-implicit-function-declaration'
            ./configure --prefix=${release_path}/${repository} --host=$TARGET --enable-shared=yes --build x86_64-linux-gnu 

elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28

elif [ ${repository} = "curl" ]; then
            cd ../openssl
            android-ndk19c_build_env_prepared ${NDK_Path}
            export ANDROID_NDK_ROOT=${NDK_Path}
            export ANDROID_NDK_HOME=${NDK_Path}
            PATH=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config android-arm64
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/openssl no-docs
            make -j16
            make install 

           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/${repository} --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http

elif [ ${repository} = "jemalloc" ]; then
              ./autogen.sh 
               android-ndk19c_build_env_prepared ${NDK_Path}
              ./configure --prefix=${release_path}/${repository} --with-pic --host=$TARGET --disable-static --enable-shared --enable-cxx --enable-prof --disable-prof-libgcc --disable-prof-gcc

elif [ ${repository} = "sophus" ]; then
           cd ../eigen
           cd $(mkdir build && echo build)
           echo "eigen build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
           make -j4
           make install
           
           cd ../../fmt
           cd $(mkdir BUILD && echo BUILD)
           echo "fmt build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/fmt -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
           make -j4
           make install
           
           cd ../../sophus
           cd $(mkdir BUILD && echo BUILD)
           echo "sophus build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -Dfmt_DIR=${release_path}/fmt/lib/cmake/fmt

elif [[ ${repository} == "aws-sdk-cpp" ]]; then
            cd ../zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            
            make -j4
            make install
            
            cd ../../openssl
            android-ndk19c_build_env_prepared ${NDK_Path}
            export ANDROID_NDK_ROOT=${NDK_Path}
            export ANDROID_NDK_HOME=${NDK_Path}
            PATH=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config android-arm64
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/openssl no-docs
            make -j16
            make install 

           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http
            make -j16
            make install

            cd ../aws-sdk-cpp
            cd $(mkdir build && echo build)
            cmake .. -DBUILD_ONLY="core;s3;kms;s3-encryption" -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_PREFIX_PATH=${release_path} -DENABLE_TESTING=OFF -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DCURL_INCLUDE_DIR=${release_path}/curl/include -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so  -Dcrypto_SHARED_LIBRARY=${release_path}/openssl/lib/libcrypto.so -Dcrypto_INCLUDE_DIR=${release_path}/openssl/include -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            
elif [ ${repository} = "FFmpeg" ]; then
            android-ndk19c_build_env_prepared ${NDK_Path}
            cd ../x264 
            mv ./extras/inttypes.h ./extras/inttypes.h.bak
            mv ./extras/stdint.h ./extras/stdint.h.bak
            export AS=$CC
           # sed -i '124i#include <stdint.h>' common/common.h
          # sed -i 's/%.o: %.S/%.o: %.s/g' Makefile
            ./configure --prefix=${release_path}/x264 --enable-pic --enable-shared --host=$TARGET
           make -j4
           make install
           echo "build FFmpeg....."
           cd ../FFmpeg
           android-ndk19c_build_env_prepared ${NDK_Path}
           export ANDROID_NDK_HOME=${NDK_Path}
          # $CC -v
          # sed -i 's/-Wl,-soname,//g' ./configure
         ## sed -i "53,74s/^/\/\//" ./libavutil/libm.h
         ##  sed -i "365,385s/^/\/\//" ./libavutil/libm.h
         ##  sed -i "81,279s/^/\/\//" ./libavutil/libm.h
          
          ## sed -i "25,45s/^/\/\//" ./libavutil/time_internal.h
          ./configure --disable-static --enable-shared --prefix=${release_path}/${repository}  --enable-libx264 --enable-gpl --extra-cflags="-I${release_path}/x264/include -I${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/sysroot/usr/include -Ugetenv -DHAVE_CBRT=0 -DHAVE_ERF=0 -DHAVE_HYPOT=0 -fPIC"  --extra-ldflags="-L${release_path}/x264/lib -L${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/sysroot/usr/lib" --enable-cross-compile --arch=aarch64 --target-os=android  --disable-programs --cc=$CC --cxx=$CXX --ar=$AR --as=$AS --ld=$LD --nm=$nm --ranlib=$RANLIB --disable-avdevice --disable-avfilter --disable-hardcoded-tables --disable-optimizations --disable-doc --disable-avcodec
          
         ## sed -i "17s/^/\/\//" ./config.h
          
            # --toolchain=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin #--cross-prefix=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android-  --sysroot=${NDK_Path}/toolchains/llvm/prebuilt/linux-x86_64/sysroot 


else
    echo "test"
fi
        
make -j4
make install $ARGUMENTS_INSTALL

if [ ${repository} != "nanopb" ] && [ ${repository} != "qpOASES" ]; then
    echo "Remove all symbols not needed by relocations..." 
        $STRIP --strip-unneeded ${release_path}/${repository}/lib/*.so*
    if [ -d ${release_path}/${repository}/lib64 ]; then
        $STRIP --strip-unneeded ${release_path}/${repository}/lib64/*.so*
    fi
fi



