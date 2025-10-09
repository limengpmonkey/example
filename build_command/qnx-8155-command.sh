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
export STRIP=/apollo/src/sdp/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx7.0.0-strip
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

qnx-8155_build_env_prepared()
{
 
   export qnx_ROOT=/apollo/src/sdp
   export qnx_COMPILE_TOOLCHAIN=${qnx_ROOT}/host/linux/x86_64/usr/bin
 
    if [ $1 = "adolc" ]; then
        export CC=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-gcc
        export CXX=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-g++
    else
        export CC="${qnx_COMPILE_TOOLCHAIN}/qcc -Vgcc_ntoaarch64le"
        export CXX="${qnx_COMPILE_TOOLCHAIN}/q++ -Vgcc_ntoaarch64le_cxx"
    fi
    export CPP=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-cpp
    export AS=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-as
    export LD=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-ld
    export STRIP=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-strip
    export RANLIB=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-ranlib
    export OBJCOPY=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-objcopy
    export OBJDUMP=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-objump
    export READELF=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-readelf
    export AR=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-ar
    export NM=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-nm
    
    export LD_LIBRARY_PATH=${qnx_ROOT}/target/qnx7/aarch64le/lib:${qnx_ROOT}/target/qnx7/aarch64le/usr/lib:$LD_LIBRARY_PATH
       #cp ${sa8620_ROOT}/sysroots/aarch64-oe-linux/lib/ld-linux-aarch64.so.1 /lib/ld-linux-aarch64.so.1
       mkdir -p /usr/lib
       sudo cp /apollo/3rdparty/source/qnx/sdp/target/qnx7/aarch64le/usr/lib/ldqnx-64.so.2 /usr/lib/
    export PATH=$PATH:${qnx_COMPILE_TOOLCHAIN}
    
    export CFLAGS="-fPIC"
    export CXXFLAGS="-fPIC"
    echo "CC:$CC"
    echo "CXX:$CXX"
}


release_path=${rootPath}/src/output
echo $release_path
cd ${rootPath}/src/${repository}
echo "current path:" 
pwd
# export TARGET=aarch64-qnx-qnx
export TARGET=aarch64-unknown-nto-qnx7.0.0


echo "----------------begin to build: $repository -------- --------"

# 
if [ ${repository} = "apriltag" ]; then
             # sudo apt-get update
             # sudo apt-get install python3-dev -y
             # python3 -m pip install numpy --target=$QNX_TARGET/aarch64le/usr/bin/python3.8/site-packages
             # qnx-8155_build_env_prepared apriltag
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DPYTHON_INCLUDE_DIR=$QNX_TARGET/aarch64le/usr/include -DPYTHON_LIBRARY=$QNX_TARGET/aarch64le/usr/lib/libpython2.7.so
            
elif [ ${repository} = "boost" ]; then
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            sed -i 's/using gcc/using qcc : : qcc --sysroot=\/apollo\/src\/sdp\/target\/qnx7  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>qcc ; /g' project-config.jam    
            sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam
    
            qnx-8155_build_env_prepared boost
 ./b2 toolset=qcc target-os=qnxnto architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -Wc,-std=gnu++17 -D_LITTLE_ENDIAN" linkflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -lang-c++"  install -j16 --prefix=${release_path}/${repository} --without-log --without-container --without-python
 
elif [ ${repository} = "cereal" ]; then        
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DBUILD_TESTS=OFF -DSKIP_PERFORMANCE_COMPARISON=ON

elif [ ${repository} = "civetweb" ]; then
            qnx-8155_build_env_prepared civetweb
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_SYSTEM_PROCESSOR=aarch64le -DCIVETWEB_ENABLE_CXX=ON -DCIVETWEB_ENABLE_WEBSOCKETS=ON
    
elif [ ${repository} = "eigen" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DBUILD_TESTING=OFF -Wno-dev
       # -DEIGEN_DISABLE_UNSUPPORTED_TEST=ON  -DCOMPILER_SUPPORT_Wshorten64to32=OFF -DCOMPILER_SUPPORT_Wenumconversion=OFF -DCOMPILER_SUPPORT_Wcpp11extensions=OFF -DCOMPILER_SUPPORT_STRICTANSI=OFF
       #  -Wno-dev -DBoost_INCLUDE_DIR=${release_path}/boost/include -DADOLC_INCLUDES=${release_path}/adolc/include -DADOLC_LIBRARIES=${release_path}/adolc/lib64 

elif [ ${repository} = "gflags" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

elif [ ${repository} = "adolc" ]; then
            qnx-8155_build_env_prepared adolc
            cd ../ColPack
    	    autoreconf -vif
           ./configure --prefix=${release_path}/${repository} --enable-shared=yes --host=$TARGET
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --with-colpack=${release_path}/${repository} --enable-shared=yes --with-pic --host=$TARGET

elif [ ${repository} = "glog" ]; then
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           sed -i 's/using std::fdopen/using ::fdopen/g' ./src/logging.cc
           
           sed -i '/#include <elf\.h>/c\
#ifdef __QNX__\
#include <sys/elf.h>\
#else\
#include <elf.h>\
#endif
' ./src/symbolize.h


            sed -i '/#include <link\.h>/c\
#ifdef __QNX__\
#include <sys/link.h>\
#else\
#include <link.h>\
#endif
' ./src/symbolize.h

sed -i '/#include <elf\.h>/c\
#ifdef __QNX__\
#include <sys/elf.h>\
#else\
#include <elf.h>\
#endif
' ./src/symbolize.cc

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake


elif [ ${repository} = "ceres-solver" ]; then
           qnx-8155_build_env_prepared glog
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"

           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           sed -i 's/using std::fdopen/using ::fdopen/g' ./src/logging.cc
           
           sed -i '/#include <elf\.h>/c\
#ifdef __QNX__\
#include <sys/elf.h>\
#else\
#include <elf.h>\
#endif
' ./src/symbolize.h


            sed -i '/#include <link\.h>/c\
#ifdef __QNX__\
#include <sys/link.h>\
#else\
#include <link.h>\
#endif
' ./src/symbolize.h

sed -i '/#include <elf\.h>/c\
#ifdef __QNX__\
#include <sys/elf.h>\
#else\
#include <elf.h>\
#endif
' ./src/symbolize.cc

           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/glog -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           make -j4
           make install
           cd ../../eigen
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DBUILD_TESTING=OFF -Wno-dev
           make -j4
           make install

           cd ../../ceres-solver
           #sed -i '95itarget_compile_options(your_target PRIVATE "-Wa,-mbig-obj")' CMakeLists.txt
           # sed -i 's|/bigobj|-Wa,-mbig-obj|g' CMakeLists.txt
          # sed -i '96s/^/#/' CMakeLists.txt
          # sed -i '523s/^/#/' CMakeLists.txt
          # sed -i 's/std::common/std::__1::common/g' include/ceres/jet.h
           cd $(mkdir build && echo build)
           # export CMAKE_PREFIX_PATH=${release_path}/eigen/share/eigen3/cmake:$CMAKE_PREFIX_PATH
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DGFLAGS_INCLUDE_DIR=${release_path}/gflags/include -Dglog_DIR=${release_path}/glog/lib/cmake/glog -DGFLAGS_LIBRARY=${release_path}/gflags/lib -DGLOG_INCLUDE_DIR=${release_path}/glog/include  -DCMAKE_FIND_ROOT_PATH=${release_path} -DGLOG_LIBRARY=${release_path}/glog/lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake -DBUILD_EXAMPLES=OFF -DBUILD_TESTING=OFF

# not support     
elif [ ${repository} = "openssl" ]; then

           
           qnx-8155_build_env_prepared adolc
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
         
           ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/${repository} no-afalgeng
            sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
elif [ ${repository} = "curl" ]; then
           qnx-8155_build_env_prepared adolc
           cd ../openssl
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
           
          ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
           sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
           make -j16
           make install
           unset LDFLAGS
           unset LIBRARY_PATH
           qnx-8155_build_env_prepared curl
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/${repository} --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http
elif [ ${repository} = "FFmpeg" ]; then
           qnx-8155_build_env_prepared FFmpeg
           cd ../x264-snapshot-20180730-2245-stable
           # CFLAGS="-I${QNX_TARGET}/usr/include -O3 -fPIC" 
           #./configure  --host=aarch64-qnx 
           mv ./extras/inttypes.h ./extras/inttypes.h.bak
           mv ./extras/stdint.h ./extras/stdint.h.bak
           # sed -i '124i#include <stdint.h>' common/common.h
           sed -i 's/%.o: %.S/%.o: %.s/g' Makefile
           ## CFLAGS="-I${QNX_TARGET}/usr/include -D_GNU_SOURCE" ./configure --enable-shared --disable-static --prefix=${release_path}/x264 --host=$TARGET  --cross-prefix=aarch64-unknown-nto-qnx7.0.0- --disable-cli
           # sed -i '27i#include <stdint.h>' common/pixel.h
           # ./configure --prefix=../x264 --host=aarch64-qnx-qnx --sysroot=$QNX_TARGET --enable-shared
           ./configure --prefix=${release_path}/x264 --host=$TARGET --cross-prefix=aarch64-unknown-nto-qnx7.0.0- --sysroot=$QNX_TARGET --enable-shared
           qnx-8155_build_env_prepared adolc
           ./configure --prefix=${release_path}/x264 --host=$TARGET --cross-prefix=aarch64-unknown-nto-qnx7.0.0- --sysroot=$QNX_TARGET --enable-shared
           make -j4
           make install
           cd ../FFmpeg
           
           # ./configure --disable-static --enable-shared --prefix=${release_path}/${repository}  --enable-libx264 --enable-gpl --extra-cflags='-I${QNX_TARGET}/usr/include -I${QNX_TARGET}/aarch64le/usr/include' --sysroot=${QNX_TARGET}  --extra-ldflags='-lpthread -lm -Wl,-z,now' --enable-cross-compile --arch=aarch64 --target-os=qnx --cross-prefix=aarch64-unknown-nto-qnx7.0.0- --disable-programs 
           qnx-8155_build_env_prepared FFmpeg
           ./configure --disable-static --enable-shared --prefix=${release_path}/${repository}  --enable-libx264 --enable-gpl --extra-cflags="-I${release_path}/x264/include -I${QNX_TARGET}/usr/include -D_QNX_SOURCE" --sysroot=${QNX_TARGET}  --extra-ldflags="-L${release_path}/x264/lib -Wl,-rpath-link=${release_path}/x264/lib" --enable-cross-compile --arch=aarch64 --target-os=qnx  --disable-programs --cross-prefix=aarch64-unknown-nto-qnx7.0.0- 
           
elif [ ${repository} = "gtest" ]; then
            #link_added='set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -lc")'
            #sed -i "20i\\${link_added}" CMakeLists.txt
            sed -i '142s/^/#/' googletest/CMakeLists.txt 
            sed -i '143s/^/#/' googletest/CMakeLists.txt
            sed -i '144s/^/#/' googletest/CMakeLists.txt
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

elif [ ${repository} = "gtsam" ]; then
        cd ../boost
        sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
        ./bootstrap.sh --show-libraries
        ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
        sed -i 's/using gcc/using qcc : : qcc --sysroot=\/apollo\/src\/sdp\/target\/qnx7  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
        sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>qcc ; /g' project-config.jam    
        sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam
    
    qnx-8155_build_env_prepared boost
 ./b2 toolset=qcc target-os=qnxnto architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -Wc,-std=gnu++17 -D_LITTLE_ENDIAN" linkflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -lang-c++"  install -j16 --prefix=${release_path}/boost --without-log --without-container --without-python
            
            cd ../gtsam
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGTSAM_WITH_TBB=OFF -DBOOST_ROOT=${release_path}/boost -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_NO_SYSTEM_PATHS=ON -DBoost_NO_BOOST_CMAKE=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DBoost_NO_SYSTEM_PATHS=ON -DCMAKE_CXX_FLAGS="-march=armv8-a" -DGTSAM_BUILD_WITH_MARCH_NATIVE=OFF
           
elif [ ${repository} = "jsoncpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DJSONCPP_WITH_TESTS=OFF

 
elif [ ${repository} = "libyuv" ]; then
            sed -i '566s/aarch64/aarch64le/' ./include/libyuv/row.h
            sed -i '10i\add_compile_definitions(\n  LIBYUV_DISABLE_SVE2\n  LIBYUV_DISABLE_NEON\n  LIBYUV_DISABLE_DOTPROD\n)' CMakeLists.txt

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

elif [ ${repository} = "libzmq" ]; then
            qnx-8155_build_env_prepared libzmq
            sed -i '32i#include <sys/socket.h>' tests/testutil.hpp
            sed -i '40i#include <netinet/in.h>' tests/testutil.hpp
           ./autogen.sh -fi
           ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --disable-Werror --disable-curve --disable-perf
            # --without-docs --without-documentation
           
elif [ ${repository} = "log4cplus" ]; then
           
            mv ${rootPath}/src/catch/* ./catch
            mv ${rootPath}/src/threadpool/* ./threadpool
           
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
#error
elif [ ${repository} = "lz4" ]; then
            qnx-8155_build_env_prepared lz4
            ARGUMENTS_INSTALL="PREFIX=${release_path}/${repository}"
        
elif [ ${repository} = "zlib" ]; then
            qnx-8155_build_env_prepared zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

elif [ ${repository} = "fmt" ]; then
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
elif [ ${repository} = "mozjpeg" ]; then
            qnx-8155_build_env_prepared mozjpeg
            cd ../zlib
            cd $(mkdir build && echo build)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
            make -j4
            make install
            
            cd ../../libpng
            cd $(mkdir build && echo build)
            export CFLAGS="-I${release_path}/zlib/include"
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libpng -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DCMAKE_EXE_LINKER_FLAGS="-lm -lgcc" -DCMAKE_MAKE_PROGRAM=make -DPNG_STATIC=OFF
            make -j4
            make install
            
            cd ../../mozjpeg
            export AS=$CC
            export CFLAGS="-I${release_path}/zlib/include -I${release_path}/libpng/include"
            cd $(mkdir build && echo build)            
            #export CMAKE_LIBRARY_PATH=${release_path}/zlib/lib:${release_path}/libpng/lib:$CMAKE_LIBRARY_PATH
            # export CMAKE_INCLUDE_PATH=${release_path}/zlib/include:${release_path}/libpng/include:$CMAKE_INCLUDE_PATH
            export LDFLAGS="-L${release_path}/zlib/lib/ -L${release_path}/libpng/lib/"
            export LD_LIBRARY_PATH=/apollo/src/output/zlib/lib:/apollo/src/output/libpng/lib:$LD_LIBRARY_PATH
            export CMAKE_LIBRARY_PATH=$LD_LIBRARY_PATH
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/ligz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DPNG_LIBRARY=${release_path}/libpng/lib/libpng.so -DPNG_PNG_INCLUDE_DIR=${release_path}/libpng/include/libpng16 -DZLIB_ROOT=${release_path}/zlib -DPNG_ROOT=${release_path}/libpng -Wno-dev -DCMAKE_FIND_ROOT_PATH=${release_path} -DCMAKE_ASM_COMPILER=/apollo/src/sdp/host/linux/x86_64/usr/bin/qcc -DENABLE_STATIC=OFF
            
elif [ ${repository} = "nanopb" ]; then
            qnx-8155_build_env_prepared nanopb
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
         
elif [ ${repository} = "osqp" ]; then
            qnx-8155_build_env_prepared osqp
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake 
elif [ ${repository} = "protobuf" ]; then
            qnx-8155_build_env_prepared adolc
            ./autogen.sh
            export CXXFLAGS="-D_POSIX_C_SOURCE=200809L"
            sed -i '36i#include <unistd.h>' src/google/protobuf/io/zero_copy_stream_impl.cc
            sed -i '34i#include <fcntl.h>' src/google/protobuf/io/zero_copy_stream_impl.cc
            
            sed -i '36i#include <unistd.h>' src/google/protobuf/compiler/command_line_interface.cc
            sed -i '34i#include <fcntl.h>' src/google/protobuf/compiler/command_line_interface.cc
           # sed -i 's/char buffer$PATH_MAX$;/char\* buffer = new char[4096];/g' src/google/protobuf/compiler/command_line_interface.cc
            sed -i 's/char buffer\[PATH_MAX\];/char\* buffer = new char[4096];/g' src/google/protobuf/compiler/command_line_interface.cc


            sed -i 's/int len = readlink("\/proc\/self\/exe", buffer, PATH_MAX);/int len = readlink("\/proc\/self\/exe", buffer, 4096);/g' src/google/protobuf/compiler/command_line_interface.cc

            
            ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET 
            #LDFLAGS="-static-libgcc-Wl,--no-undefined" CPPFLAGS="-D_XOPEN_SOURCE=500" CXXFLAGS="-fPIC -fno-exceptions" 
#error
elif [ ${repository} = "vsomeip" ]; then
            cd ../boost
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using qcc : : qcc --sysroot=\/apollo\/src\/sdp\/target\/qnx7  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>qcc ; /g' project-config.jam    
            sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam
    
            qnx-8155_build_env_prepared boost
 ./b2 toolset=qcc target-os=qnxnto architecture=arm address-model=64 abi=aapcs binary-format=elf cxxflags="-D_LIBCPP_ENABLE_CXX17_REMOVED_AUTO_PTR" link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -Wc,-std=gnu++17 -D_LITTLE_ENDIAN" linkflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -lang-c++"  install -j16 --prefix=${release_path}/boost --without-log --without-container --without-python
            cd ../gtest
            sed -i '142s/^/#/' googletest/CMakeLists.txt 
            sed -i '143s/^/#/' googletest/CMakeLists.txt
            sed -i '144s/^/#/' googletest/CMakeLists.txt
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gtest -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DGTEST_HAS_POSIX_RE=0 
           
           make -j4
           make install
            
            cd ../../vsomeip
            
            sed -i '24i#define BOOST_ASIO_DISABLE_STD_ALLOCATOR 1' implementation/endpoints/src/client_endpoint_impl.cpp
            sed -i '16i#include <boost/asio/detail/recycling_allocator.hpp>' implementation/endpoints/src/client_endpoint_impl.cpp
            
            cd $(mkdir build && echo build)
            
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_CXX_FLAGS="-Wno-stringop-overflow" -DGTEST_ROOT=${rootPath}/src/gtest -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_SYSTEM_LIBRARY=${release_path}/boost/lib/libboost_system.so -DBoost_THREAD_LIBRARY=${release_path}/boost/lib/libboost_thread.so -DBoost_FILESYSTEM_LIBRARY=${release_path}/boost/lib/libboost_filesystem.so -DBoost_USE_STATIC_LIBS=ON -DBOOST_ASIO_DISABLE_STD_EXPERIMENTAL_STRING_VIEW=1 -DCMAKE_CXX_FLAGS="-stdlib=libc++ -D_LIBCPP_DISABLE_AVAILABILITY" -DCMAKE_CXX_EXTENSIONS=OFF -DCMAKE_CXX_STANDARD_REQUIRED=ON 
elif [ ${repository} = "x264" ]; then
             qnx-8155_build_env_prepared x264
             mv ./extras/inttypes.h ./extras/inttypes.h.bak
             mv ./extras/stdint.h ./extras/stdint.h.bak
             export AS=$CC
           # sed -i '124i#include <stdint.h>' common/common.h
           sed -i 's/%.o: %.S/%.o: %.s/g' Makefile
            ./configure --prefix=${release_path}/${repository} --enable-pic --enable-shared --host=$TARGET
            
elif [ ${repository} = "x265" ]; then
            
            cd source
            sed -i 's/pthread//g' CMakeLists.txt
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev -DENABLE_STATIC=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DENABLE_ASSEMBLY=OFF -DENABLE_PIC=ON -DHAVE_PTHREAD=OFF
            #-DCROSS_COMPILE_ARM=ON
 
 elif [ ${repository} = "yaml-cpp" ]; then
            # sa8620_build_env_prepared yaml-cpp
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake 

 #error     
elif [ ${repository} = "abseil-cpp" ]; then
             # qnx-8155_build_env_prepared abseil-cpp
            # export CXXFLAGS="-D_XOPEN_SOURCE=600"
            # sed -i '/^add_subdirectory(time)/s/^/#/' absl/CMakeLists.txt
            # export CXXFLAGS="-D_REENTRANT"
             cd $(mkdir build && echo build)
             # sed -i '43i#include <limits>' ../absl/synchronization/internal/graphcycles.cc 
            # sed -i '44i#include <cstdint>' ../absl/synchronization/internal/graphcycles.cc
            # sed -i 's/size_t stack_size = (std::max(SIGSTKSZ, 65536) + page_mask) & ~page_mask;/size_t stack_size = (std::max(static_cast<int>(SIGSTKSZ), 65536) + page_mask) \& ~page_mask;/g' ../absl/debugging/failure_signal_handler.cc
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=False -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DTHREADS_PREFER_PTHREAD_FLAG=OFF -DCMAKE_CXX_FLAGS="${CMAKE_CXX_FLAGS} -D_REENTRANT" -DABSL_RUN_TESTS=OFF -DBUILD_TESTING=OFF -DCMAKE_CXX_STANDARD=17
             #-DCMAKE_CXX_STANDARD=11 -DCMAKE_CXX_STANDARD_REQUIRED=ON 
             # -DCMAKE_CXX_FLAGS="-Vgcc_ntoaarch64le_cxx -D_XOPEN_SOURCE=600" -DCMAKE_C_FLAGS="-Vgcc_ntoaarch64le -D_XOPEN_SOURCE=600" -DABSL_RUN_TESTS=OFF -DBUILD_TESTING=OFF
elif [ ${repository} = "benchmark" ]; then
            #qnx-8155_build_env_prepared benchmark
            cd $(mkdir build && echo build)
            sed -i '5i#include <limits>' /apollo/src/benchmark/src/benchmark_register.h

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DBENCHMARK_ENABLE_TESTING=OFF

elif [ ${repository} = "CLI11" ]; then
            # sa8620_build_env_prepared CLI11
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
elif [ ${repository} = "fastcdr" ]; then
             # sa8620_build_env_prepared fastcdr
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
#error: code adjust
  elif [ ${repository} = "gperftools" ]; then
    	    
    	    ./autogen.sh
    	    # export CXXFLAGS="-Dcfree=tc_cfree -Dmallopt=tc_mallopt -D_REENTRANT"
    	    # export CXXFLAGS="-D_GLIBCXX_USE_CXX11_ABI=0 -D_QNX_SOURCE -DCFREE_RETURNS_INT"
    	    
    	    qnx-8155_build_env_prepared gperftools
    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --enable-libunwind=no CXXFLAGS="-std=gnu++11"

elif [ ${repository} = "libevent" ]; then
    	  qnx-8155_build_env_prepared adolc
           cd ../openssl
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
           
          ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
           sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
           make -j16
           make install
           unset LDFLAGS
           unset LIBRARY_PATH     
    	    
    	    cd ../libevent
    	    # ./autogen.sh -ivf
    	    qnx-8155_build_env_prepared libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib:$LD_LIBRARY_PATH
            sed -i '/#include <signal.h>/a #ifndef SA_RESTART\n#define SA_RESTART 0x10000000\n#endif' signal.c
            # sed -i '1i #include <netinet/in.h>\n#include <sys/socket.h>' util-internal.h
            # sed -i '/#define evutil_timerclear(tvp)/c #ifndef timerclear\n#define timerclear(tvp) ((tvp)->tv_sec = (tvp)->tv_usec = 0)\n#endif' include/event2/util.h
            #sed -i '/#include <signal.h>/a #ifndef NSIG\n#define NSIG _NSIG\n#endif' evmap.c
            #sed -i '/evutil_check_ifaddrs()/{n; s/^/return -1;\n/}' evutil.c 

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib -DCMAKE_EXE_LINKER_FLAGS="-lsocket"

    	   # ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --disable-getifaddrs --disable-clock-gettime --with-openssl CFLAGS="-D_POSIX_C_SOURCE=200809L -D_QNX_SOURCE" --disable-samples --disable-tests

elif [ ${repository} = "ncurses" ]; then
    	    # export CFLAGS="$CFLAGS -D_POSIX_C_SOURCE=200809L -D_XOPEN_SOURCE=600"
    	    qnx-8155_build_env_prepared ncurses
    	    # unset CFLAGS CPPFLAGS
            # export CFLAGS="-D__QNXNTO__ -D__aarch64__ -D_POSIX_C_SOURCE=200809L"
    	    #export CFLAGS="$CFLAGS -D_POSIX_C_SOURCE=200809L"
    	    sudo sed -i '/#error termio\/termios incompatibility/d' /apollo/src/sdp/target/qnx7/usr/include/sys/termio.h
            sudo sed -i 's/NCC/32/g' /apollo/src/sdp/target/qnx7/usr/include/sys/termio.h
    	    ./configure --prefix=${release_path}/${repository} --with-shared --with-pic --host=$TARGET --disable-termio --without-ada
 elif [ ${repository} = "thrift" ]; then
    	    
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using qcc : : qcc --sysroot=\/apollo\/src\/sdp\/target\/qnx7  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>qcc ; /g' project-config.jam    
            sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam
    
            qnx-8155_build_env_prepared boost
            ./b2 toolset=qcc target-os=qnxnto architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -Wc,-std=gnu++17 -D_LITTLE_ENDIAN" linkflags="-Vgcc/5.4.0,gcc_ntoaarch64le -Y_cxx -lang-c++"  install -j16 --prefix=${release_path}/boost --without-log --without-container --without-python
  
           qnx-8155_build_env_prepared adolc
           cd ../openssl
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
           
          ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
           sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
           make -j16
           make install
           unset LDFLAGS
           unset LIBRARY_PATH     
    	    
    	    cd ../libevent
    	    # ./autogen.sh -ivf
    	    qnx-8155_build_env_prepared libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib:$LD_LIBRARY_PATH
            sed -i '/#include <signal.h>/a #ifndef SA_RESTART\n#define SA_RESTART 0x10000000\n#endif' signal.c
            # sed -i '1i #include <netinet/in.h>\n#include <sys/socket.h>' util-internal.h
            # sed -i '/#define evutil_timerclear(tvp)/c #ifndef timerclear\n#define timerclear(tvp) ((tvp)->tv_sec = (tvp)->tv_usec = 0)\n#endif' include/event2/util.h
            #sed -i '/#include <signal.h>/a #ifndef NSIG\n#define NSIG _NSIG\n#endif' evmap.c
            #sed -i '/evutil_check_ifaddrs()/{n; s/^/return -1;\n/}' evutil.c 

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libevent -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib -DCMAKE_EXE_LINKER_FLAGS="-lsocket" 

            make -j16
            make install
           
            cd ../../thrift
            #sudo apt-get update
            #sudo apt-get install flex byacc build-essential -y
            #which bison
            #bison --version
            #./bootstrap.sh
    	    
            #./configure --prefix=${release_path}/${repository} --with-openssl=${release_path}/openssl --with-libevent=${release_path}/libevent --with-boost=${release_path}/boost --with-cpp=yes --with-nodejs=no --with-python=no --with-py3=no  --enable-tests=no --enable-shared --enable-static=no --with-pi --host=$TARGET -DBISON_EXECUTABLE=/usr/bin/bison
            sed -i '19i#ifndef AI_ADDRCONFIG\n#define AI_ADDRCONFIG 0\n#endif\n#ifndef AI_V4MAPPED\n#define AI_V4MAPPED 0\n#endif' lib/cpp/src/thrift/transport/TSocket.cpp
            sed -i '19i#ifndef AI_ADDRCONFIG\n#define AI_ADDRCONFIG 0\n#endif\n#ifndef AI_V4MAPPED\n#define AI_V4MAPPED 0\n#endif' lib/cpp/src/thrift/transport/TSocketUtils.h
            sed -i 's/pthread//g' lib/cpp/CMakeLists.txt
            cd $(mkdir BUILD && echo BUILD)
            # cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/ ${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib 
            
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -Wno-dev -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_ROOT=${release_path}/boost -DBUILD_TESTING=OFF -DBUILD_PYTHON=OFF -DBUILD_NODEJS=OFF -DBUILD_CPP=ON -DBUILD_JAVA=OFF -DBUILD_C_GLIB=ON -DBUILD_JAVASCRIPT=OFF -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so.3 -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so.3 -DBUILD_COMPILER=OFF


            
elif [ ${repository} = "uuid" ]; then
             
             sudo apt-get update
             sudo apt install autoconf automake libtool
             sudo ln -s /usr/bin/aclocal /usr/bin/aclocal-1.13
             sudo ln -s /usr/bin/automake /usr/bin/automake-1.13
             autoscan
             aclocal
             autoconf
             automake --add-missing
             sleep 2s
             qnx-8155_build_env_prepared uuid
             export CFLAGS='-Wno-implicit-function-declaration'
             sed -i '16d' randutils.c
            ./configure --prefix=${release_path}/${repository} --host=$TARGET --enable-shared=yes --build x86_64-linux-gnu --with-pic
            autoreconf -ivf
elif [ ${repository} = "json" ]; then
            cd $(mkdir build && echo build)
            qnx-8155_build_env_prepared json
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DJSON_BuildTests=OFF -DJSON_MultipleHeaders=ON

elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake 

elif [ ${repository} = "sqlite" ]; then
             qnx-8155_build_env_prepared sqlite
             cd ../tcl8.6.0/unix
             export tcl_cv_strtod_buggy=1
             export ac_cv_func_strtod=yes
             
             ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --disable-symbols CFLAGS="-fPIC" --host=$TARGET
             sed -i 's/-ldl//g' Makefile
             # 
            make -j4 
            make install
            
            cd ../../sqlite
            ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=$TARGET  --with-tcl=${release_path}/tcl/lib --enable-static=no --disable-editline   

elif [ ${repository} = "proj" ]; then
            # sqlite version need align with host (usually linux) 
            echo "dependence build openssl..."
    	    qnx-8155_build_env_prepared adolc
            cd ../openssl
            export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
            export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
           
            ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
            sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
            make -j16
            make install
            unset LDFLAGS
            unset LIBRARY_PATH
            qnx-8155_build_env_prepared curl
            cd ../curl
            ./buildconf -fi
            ./configure --prefix=${release_path}/curl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http LDFLAGS="-Wl,-rpath-link,${release_path}/openssl/lib" CPPFLAGS="-I$QNX_TARGET/usr/include"
            make -j16
            make install
          
            echo "dependence build sqlite..."
            qnx-8155_build_env_prepared adolc
            cd ../tcl8.6.0/unix
            export tcl_cv_strtod_buggy=1
            export ac_cv_func_strtod=yes
             
            ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --disable-symbols CFLAGS="-fPIC" --host=$TARGET
            sed -i 's/-ldl//g' Makefile
            make -j4 
            make install
            
            cd ../../sqlite
            ./configure --prefix=${release_path}/sqlite --enable-static --host=$TARGET  --with-tcl=${release_path}/tcl/lib --enable-static=no --disable-editline 
            make -j16
            make install
                  
            echo "dependence build libtiff..."
            export LDFLAGS="-lm"
            cd ../libtiff
            cd $(mkdir BUILD && echo BUILD)
            qnx-8155_build_env_prepared libtiff
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libtiff -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

            make -j4
            make install
            unset LDFLAGS

            echo "building PROJ...."
            qnx-8155_build_env_prepared proj
            # export LDFLAGS="-ldl"
            cd ../../proj
            # sed -i 's/-ldl//g' ./src/lib_proj.cmake
            sed -i '400s/.*/if(DL_LIB)/' ./src/lib_proj.cmake
            export CMAKE_PREFIX_PATH=${release_path}/sqlite/bin/sqlite3:$CMAKE_PREFIX_PATH
            cd $(mkdir build && echo build)
            ls  /usr/lib/ldqnx-64.so.2
            cmake .. -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DEXE_SQLITE3=${release_path}/sqlite/bin/sqlite3 -DSQLITE3_INCLUDE_DIR=${release_path}/sqlite/include -DSQLITE3_LIBRARY=${release_path}/sqlite/lib/libsqlite3.so -DCURL_INCLUDE_DIR=${release_path}/curl/include -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DTIFF_INCLUDE_DIR=${release_path}/libtiff/include -DTIFF_LIBRARY_RELEASE=${release_path}/libtiff/lib/libtiff.so -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DAPPLE=False
            #cmake .. -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DEXE_SQLITE3=${rootPath}/src/sdp/target/qnx7/aarch64le/usr/bin/sqlite3 -DSQLITE3_INCLUDE_DIR=${rootPath}/src/sdp/target/qnx7/usr/include -DSQLITE3_LIBRARY=${rootPath}/src/sdp/target/qnx7/aarch64le/usr/lib/libsqlite3.so -DCURL_INCLUDE_DIR=${release_path}/curl/include -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DTIFF_INCLUDE_DIR=${release_path}/libtiff/include -DTIFF_LIBRARY_RELEASE=${release_path}/libtiff/lib/libtiff.so -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DAPPLE=False

elif [[ ${repository} == "aws-sdk-cpp" ]]; then
            qnx-8155_build_env_prepared aws-sdk-cpp
            cd ../zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
            make -j4
            make install
             
            cd ../../openssl
            qnx-8155_build_env_prepared adolc
            export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
            export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
           
            ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
            sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
            make -j16
            make install
            unset LDFLAGS
            unset LIBRARY_PATH
            qnx-8155_build_env_prepared curl
            cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http
            make -j16
            make install
           
            cd ../aws-sdk-cpp
            cd $(mkdir build && echo build)
            cmake .. -DBUILD_ONLY="core;s3;kms;s3-encryption" -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_PREFIX_PATH=${release_path} -DENABLE_TESTING=OFF -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DCURL_INCLUDE_DIR=${release_path}/curl/include -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so  -Dcrypto_SHARED_LIBRARY=${release_path}/openssl/lib/libcrypto.so -Dcrypto_INCLUDE_DIR=${release_path}/openssl/include -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake

elif [ ${repository} = "jemalloc" ]; then
             # ./autogen.sh 
            export SYSROOT=$QNX_TARGET
            qnx-8155_build_env_prepared adolc
            ./configure --prefix=${release_path}/${repository} --host=aarch64-unknown-nto-qnx7.0.0 --disable-static --enable-shared --enable-cxx --enable-prof --disable-prof-libgcc --disable-prof-gcc CFLAGS="--sysroot=$SYSROOT -I$SYSROOT/usr/include  -D__QNX__ -D_QNX_SOURCE -D_POSIX_C_SOURCE=200112L" CXXFLAGS="--sysroot=$SYSROOT -I$SYSROOT/usr/include  -D__QNX__ -D_QNX_SOURCE -D_POSIX_C_SOURCE=200112L -std=c++11" LDFLAGS="--sysroot=$SYS_ROOT -L$SYS_ROOT/usr/lib -latomic -lc++ -lc"

elif [ ${repository} = "sophus" ]; then
           cd ../eigen
           cd $(mkdir build && echo build)
           echo "eigen build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DBUILD_TESTING=OFF -Wno-dev
           make -j4
           make install
           
           cd ../../fmt
           cd $(mkdir BUILD && echo BUILD)
           echo "fmt build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/fmt -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
           make -j4
           make install
           
           cd ../../sophus
           cd $(mkdir BUILD && echo BUILD)
           echo "sophus build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -Dfmt_DIR=${release_path}/fmt/lib/cmake/fmt
         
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



