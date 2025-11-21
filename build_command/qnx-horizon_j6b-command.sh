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
export STRIP=/apollo/src/sdp/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx8.0.0-strip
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

qnx-horizon_j6b_build_env_prepared()
{

   export qnx_ROOT=/apollo/src/sdp
   export qnx_COMPILE_TOOLCHAIN=${qnx_ROOT}/host/linux/x86_64/usr/bin

   # if [ $1 = "adolc" ]; then
        export CC=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-gcc
        export CXX=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-g++
   # else
    #    export CC="${qnx_COMPILE_TOOLCHAIN}/qcc -Vgcc_ntoaarch64le"
    #    export CXX="${qnx_COMPILE_TOOLCHAIN}/q++ -Vgcc_ntoaarch64le_cxx"
    #fi
    export CPP=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-cpp
    export AS=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-as
    export LD=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-ld
    export STRIP=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-strip
    export RANLIB=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-ranlib
    export OBJCOPY=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-objcopy
    export OBJDUMP=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-objump
    export READELF=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-readelf
    export AR=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-ar
    export NM=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx8.0.0-nm

    export LD_LIBRARY_PATH=${qnx_ROOT}/target/qnx/aarch64le/lib:${qnx_ROOT}/target/qnx/aarch64le/usr/lib:$LD_LIBRARY_PATH
       mkdir -p /usr/lib
       sudo cp /apollo/src/sdp/target/qnx/aarch64le/usr/lib/ldqnx-64.so.2 /usr/lib/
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
export TARGET=aarch64-unknown-nto-qnx8.0.0


echo "----------------begin to build: $repository -------- --------"

if [ ${repository} = "apriltag" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DPYTHON_INCLUDE_DIR=$QNX_TARGET/aarch64le/usr/include/aarch64le/ -DPYTHON_LIBRARY=$QNX_TARGET/aarch64le/usr/lib/libpython3.so

elif [ ${repository} = "boost" ]; then
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            sed -i 's/using gcc/using gcc : : \/apollo\/src\/sdp\/host\/linux\/x86_64\/usr\/bin\/aarch64-unknown-nto-qnx8.0.0-g++ : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            # sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>gcc ; /g' project-config.jam
            # sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam

            qnx-horizon_j6b_build_env_prepared adolc
 ./b2 toolset=gcc target-os=qnx architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-D_QNX_SOURCE -D_LITTLE_ENDIAN -fPIC -std=c++11 -Wno-deprecated-declarations" --prefix=${release_path}/${repository}  --without-python --without-coroutine --without-fiber --without-context install -j16 # --without-container  -Wc,-std=gnu++17  install -j16  linkflags="-lang-c++ -lc++" --without-container --without-log

elif [ ${repository} = "cereal" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_TESTS=OFF -DSKIP_PERFORMANCE_COMPARISON=ON -DBUILD_DOC=OFF -DBUILD_SANDBOX=OFF

elif [ ${repository} = "civetweb" ]; then
            sed -i 's|target_link_libraries(civetweb-c-library ${CMAKE_THREAD_LIBS_INIT})|target_link_libraries(civetweb-c-library ${CMAKE_THREAD_LIBS_INIT} -lsocket)|' ./src/CMakeLists.txt

            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DCMAKE_SYSTEM_PROCESSOR=ARM -DCIVETWEB_ENABLE_CXX=ON -DCIVETWEB_ENABLE_WEBSOCKETS=ON

elif [ ${repository} = "eigen" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_TESTING=OFF -Wno-dev -DCMAKE_CXX_FLAGS="-stdlib=libstdc++"
       # -DEIGEN_DISABLE_UNSUPPORTED_TEST=ON  -DCOMPILER_SUPPORT_Wshorten64to32=OFF -DCOMPILER_SUPPORT_Wenumconversion=OFF -DCOMPILER_SUPPORT_Wcpp11extensions=OFF -DCOMPILER_SUPPORT_STRICTANSI=OFF
       #  -Wno-dev -DBoost_INCLUDE_DIR=${release_path}/boost/include -DADOLC_INCLUDES=${release_path}/adolc/include -DADOLC_LIBRARIES=${release_path}/adolc/lib64

elif [ ${repository} = "gflags" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "adolc" ]; then
            qnx-horizon_j6b_build_env_prepared adolc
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
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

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
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake


elif [ ${repository} = "ceres-solver" ]; then
           qnx-horizon_j6b_build_env_prepared glog
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"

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
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/glog -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
           make -j4
           make install
           cd ../../eigen
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_TESTING=OFF -Wno-dev -DCMAKE_CXX_FLAGS="-stdlib=libstdc++"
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
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DGFLAGS_INCLUDE_DIR=${release_path}/gflags/include -Dglog_DIR=${release_path}/glog/lib/cmake/glog -DGFLAGS_LIBRARY=${release_path}/gflags/lib -DGLOG_INCLUDE_DIR=${release_path}/glog/include  -DCMAKE_FIND_ROOT_PATH=${release_path} -DGLOG_LIBRARY=${release_path}/glog/lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake -DBUILD_EXAMPLES=OFF -DBUILD_TESTING=OFF

elif [ ${repository} = "openssl" ]; then
           qnx-horizon_j6b_build_env_prepared adolc
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH

           ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/${repository} no-afalgeng no-docs
            sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
elif [ ${repository} = "curl" ]; then
           qnx-horizon_j6b_build_env_prepared adolc
           cd ../openssl
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH

          ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
           sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
           make -j16
           make install
           unset LDFLAGS
           unset LIBRARY_PATH
           qnx-horizon_j6b_build_env_prepared adolc
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/${repository} --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http

elif [ ${repository} = "FFmpeg" ]; then
             cd ../x264
             qnx-horizon_j6b_build_env_prepared adolc
             mv ./extras/inttypes.h ./extras/inttypes.h.bak
             mv ./extras/stdint.h ./extras/stdint.h.bak
             export AS=$CC
             sed -i 's/%.o: %.S/%.o: %.s/g' Makefile
            ./configure --prefix=${release_path}/x264 --enable-pic --enable-shared --host=$TARGET --disable-static

            make -j4
            make install

           cd ../FFmpeg

           # ./configure --disable-static --enable-shared --prefix=${release_path}/${repository}  --enable-libx264 --enable-gpl --extra-cflags='-I${QNX_TARGET}/usr/include -I${QNX_TARGET}/aarch64le/usr/include' --sysroot=${QNX_TARGET}  --extra-ldflags='-lpthread -lm -Wl,-z,now' --enable-cross-compile --arch=aarch64 --target-os=qnx --cross-prefix=aarch64-unknown-nto-qnx7.0.0- --disable-programs

           qnx-horizon_j6b_build_env_prepared adolc
           sed -i 's/x264_bit_depth/X264_BIT_DEPTH/g' ./libavcodec/libx264.c
           ./configure --disable-static --enable-shared --prefix=${release_path}/${repository}  --enable-libx264 --enable-gpl --extra-cflags="-I${release_path}/x264/include -I${QNX_TARGET}/usr/include -D_QNX_SOURCE" --sysroot=${QNX_TARGET}  --extra-ldflags="-L${release_path}/x264/lib -Wl,-rpath-link=${release_path}/x264/lib" --enable-cross-compile --arch=aarch64 --target-os=qnx  --disable-programs --cross-prefix=aarch64-unknown-nto-qnx8.0.0- # --disable-avcodec

elif [ ${repository} = "gtest" ]; then
            #link_added='set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -lc")'
            #sed -i "20i\\${link_added}" CMakeLists.txt
           ## sed -i '142s/^/#/' googletest/CMakeLists.txt
           ## sed -i '143s/^/#/' googletest/CMakeLists.txt
           ## sed -i '144s/^/#/' googletest/CMakeLists.txt
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "gtsam" ]; then
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : : \/apollo\/src\/sdp\/host\/linux\/x86_64\/usr\/bin\/aarch64-unknown-nto-qnx8.0.0-g++ : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            # sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>gcc ; /g' project-config.jam
            # sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam

            qnx-horizon_j6b_build_env_prepared adolc
 ./b2 toolset=gcc target-os=qnx architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-D_QNX_SOURCE -D_LITTLE_ENDIAN -fPIC -std=c++11 -Wno-deprecated-declarations" --prefix=${release_path}/boost  --without-python --without-coroutine --without-fiber --without-context install -j16 
 
            cd ../eigen
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_TESTING=OFF -Wno-dev -DCMAKE_CXX_FLAGS="-stdlib=libstdc++"
           make -j4
           make install


            cd ../../gtsam
            cd $(mkdir build && echo build)
            export LD_LIBRARY_PATH=/apollo/src/output/boost/lib:$LD_LIBRARY_PATH
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGTSAM_WITH_TBB=OFF -DBOOST_ROOT=${release_path}/boost -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_NO_SYSTEM_PATHS=ON -DBoost_NO_BOOST_CMAKE=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBoost_NO_SYSTEM_PATHS=ON -DCMAKE_CXX_FLAGS="-march=armv8-a" -DGTSAM_BUILD_WITH_MARCH_NATIVE=OFF -DGTSAM_BUILD_EXAMPLES_ALWAYS=OFF -DGTSAM_BUILD_TESTS=OFF -DGTSAM_USE_SYSTEM_EIGEN=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -DCMAKE_CXX_STANDARD=11
          
elif [ ${repository} = "jsoncpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DJSONCPP_WITH_TESTS=OFF


elif [ ${repository} = "libyuv" ]; then
            sed -i '566s/aarch64/aarch64le/' ./include/libyuv/row.h
            sed -i '10i\add_compile_definitions(\n  LIBYUV_DISABLE_SVE2\n  LIBYUV_DISABLE_NEON\n  LIBYUV_DISABLE_DOTPROD\n)' CMakeLists.txt

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "libzmq" ]; then
            qnx-horizon_j6b_build_env_prepared libzmq
            sed -i '32i#include <sys/socket.h>' tests/testutil.hpp
            sed -i '40i#include <netinet/in.h>' tests/testutil.hpp
           ./autogen.sh -fi
           ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --disable-Werror --disable-curve --disable-perf
            # --without-docs --without-documentation

elif [ ${repository} = "log4cplus" ]; then
            qnx-horizon_j6b_build_env_prepared
            mv ${rootPath}/src/catch/* ./catch
            mv ${rootPath}/src/threadpool/* ./threadpool

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DCMAKE_EXE_LINKER_FLAGS="-lsocket"
#error
elif [ ${repository} = "lz4" ]; then
            qnx-horizon_j6b_build_env_prepared lz4
            ARGUMENTS_INSTALL="PREFIX=${release_path}/${repository}"

elif [ ${repository} = "unzip" ]; then
            qnx-horizon_j6b_build_env_prepared unzip
            cp unix/Makefile .
            make -f Makefile generic
            ARGUMENTS_INSTALL="PREFIX=${release_path}/${repository}"
            make install ${ARGUMENTS_INSTALL}

elif [ ${repository} = "zlib" ]; then
            qnx-horizon_j6b_build_env_prepared zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "fmt" ]; then
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DFMT_TEST=OFF
#manual
elif [ ${repository} = "mozjpeg" ]; then
            # qnx-horizon_j6b_build_env_prepared mozjpeg
            cd ../zlib
            cd $(mkdir build && echo build)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
            make -j4
            make install

            cd ../../libpng
            cd $(mkdir build && echo build)
            export CFLAGS="-I${release_path}/zlib/include"
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libpng -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DCMAKE_EXE_LINKER_FLAGS="-lm -lgcc" -DCMAKE_MAKE_PROGRAM=make -DPNG_STATIC=OFF -DCMAKE_C_COMPILER=/apollo/src/sdp/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx8.0.0-gcc 
            #-DCMAKE_SYSROOT=""

            make -j4
            make install

            cd ../../mozjpeg
            export AS=$CC
            
            cd $(mkdir build && echo build)
            export CFLAGS="-I${release_path}/zlib/include -I${release_path}/libpng/include"
            export CMAKE_LIBRARY_PATH="${release_path}/zlib/lib:${release_path}/libpng/lib:$CMAKE_LIBRARY_PATH"
            export CMAKE_INCLUDE_PATH="${release_path}/zlib/include:${release_path}/libpng/include:$CMAKE_INCLUDE_PATH"
            # export LDFLAGS="-L${release_path}/zlib/lib -L${release_path}/libpng/lib"
            #export LD_LIBRARY_PATH="/apollo/src/output/zlib/lib:/apollo/src/output/libpng/lib:$LD_LIBRARY_PATH"
            # export CMAKE_LIBRARY_PATH=$LD_LIBRARY_PATH
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DPNG_LIBRARY=${release_path}/libpng/lib/libpng.so -DPNG_PNG_INCLUDE_DIR=${release_path}/libpng/include -DZLIB_ROOT=${release_path}/zlib -DPNG_ROOT=${release_path}/libpng -Wno-dev -DCMAKE_FIND_ROOT_PATH=${release_path} -Wno-dev -DZLIB_USE_STATIC_LIBS=OFF -DPNG_STATIC=OFF -DENABLE_STATIC=OFF
            # -DCMAKE_FIND_ROOT_PATH=${release_path} # -DCMAKE_ASM_COMPILER=/apollo/src/sdp/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx8.0.0-gcc -DENABLE_STATIC=OFF -DCMAKE_PREFIX_PATH="${release_path}/zlib;${release_path}/libpng"

elif [ ${repository} = "nanopb" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "osqp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
elif [ ${repository} = "protobuf" ]; then
            qnx-horizon_j6b_build_env_prepared adolc
            ./autogen.sh
            ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET
#error
elif [ ${repository} = "vsomeip" ]; then
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : : \/apollo\/src\/sdp\/host\/linux\/x86_64\/usr\/bin\/aarch64-unknown-nto-qnx8.0.0-g++ : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            # sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>gcc ; /g' project-config.jam
            # sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam

            qnx-horizon_j6b_build_env_prepared adolc
 ./b2 toolset=gcc target-os=qnx architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-D_QNX_SOURCE -D_LITTLE_ENDIAN -fPIC -std=c++11 -Wno-deprecated-declarations" --prefix=${release_path}/boost  --without-python --without-coroutine --without-fiber --without-context install -j16 # --without-container  -Wc,-std=gnu++17  install -j16  linkflags="-lang-c++ -lc++" --without-container --without-log
            cd ../gtest
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gtest -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

           make -j4
           make install

            cd ../../vsomeip

            # sed -i '24i#define BOOST_ASIO_DISABLE_STD_ALLOCATOR 1' implementation/endpoints/src/client_endpoint_impl.cpp
            # sed -i '16i#include <boost/asio/detail/recycling_allocator.hpp>' implementation/endpoints/src/client_endpoint_impl.cpp

            cd $(mkdir build && echo build)

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DCMAKE_CXX_FLAGS="-Wno-stringop-overflow" -DGTEST_ROOT=${rootPath}/src/gtest -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_SYSTEM_LIBRARY=${release_path}/boost/lib/libboost_system.so -DBoost_THREAD_LIBRARY=${release_path}/boost/lib/libboost_thread.so -DBoost_FILESYSTEM_LIBRARY=${release_path}/boost/lib/libboost_filesystem.so -DCMAKE_CXX_STANDARD=14 -DCMAKE_CXX_STANDARD_REQUIRED=ON
            #-DBoost_USE_STATIC_LIBS=ON -DBOOST_ASIO_DISABLE_STD_EXPERIMENTAL_STRING_VIEW=1 -DCMAKE_CXX_FLAGS="-stdlib=libc++ -D_LIBCPP_DISABLE_AVAILABILITY" -DCMAKE_CXX_EXTENSIONS=OFF -DCMAKE_CXX_STANDARD_REQUIRED=ON
            
            # cmake .. -DCMAKE_INSTALL_PREFIX=/apollo/3rdparty/source/vsomeip/8255_llvm/out -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=/apollo/3rdparty/source/vsomeip/8255_llvm/output/boost -DCMAKE_TOOLCHAIN_FILE=/apollo/3rdparty/source/8255/toolchain-qnx-8255.cmake  -DGTEST_ROOT=/apollo/3rdparty/source/vsomeip/8255_llvm/gtest -DBoost_INCLUDE_DIR=/apollo/3rdparty/source/vsomeip/8255_llvm/output/boost/include -DBoost_LIBRARY_DIR=/apollo/3rdparty/source/vsomeip/8255_llvm/output/boost/lib -DBoost_SYSTEM_LIBRARY=/apollo/3rdparty/source/vsomeip/8255_llvm/output/boost/lib/libboost_system.so -DBoost_THREAD_LIBRARY=/apollo/3rdparty/source/vsomeip/8255_llvm/output/boost/lib/libboost_thread.so -DBoost_FILESYSTEM_LIBRARY=/apollo/3rdparty/source/vsomeip/8255_llvm/output/boost/lib/libboost_filesystem.so -DCMAKE_CXX_STANDARD=17 -DCMAKE_CXX_STANDARD_REQUIRED=ON

elif [ ${repository} = "x264" ]; then
             qnx-horizon_j6b_build_env_prepared x264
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
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev -DENABLE_STATIC=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DENABLE_ASSEMBLY=OFF -DENABLE_PIC=ON -DHAVE_PTHREAD=OFF -DCMAKE_CXX_STANDARD=11


 elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

 #error
elif [ ${repository} = "abseil-cpp" ]; then
             # qnx-horizon_j6b_build_env_prepared abseil-cpp
            # export CXXFLAGS="-D_XOPEN_SOURCE=600"
            # sed -i '/^add_subdirectory(time)/s/^/#/' absl/CMakeLists.txt
            # export CXXFLAGS="-D_REENTRANT"
            ## sed -i 's/#define ABSL_OPTION_USE_STD_STRING_VIEW 2/#define ABSL_OPTION_USE_STD_STRING_VIEW 0/g' ./absl/base/options.h
             cd $(mkdir build && echo build)
             # sed -i '43i#include <limits>' ../absl/synchronization/internal/graphcycles.cc
            # sed -i '44i#include <cstdint>' ../absl/synchronization/internal/graphcycles.cc
            # sed -i 's/size_t stack_size = (std::max(SIGSTKSZ, 65536) + page_mask) & ~page_mask;/size_t stack_size = (std::max(static_cast<int>(SIGSTKSZ), 65536) + page_mask) \& ~page_mask;/g' ../absl/debugging/failure_signal_handler.cc
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=False -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DTHREADS_PREFER_PTHREAD_FLAG=OFF -DCMAKE_CXX_FLAGS="${CMAKE_CXX_FLAGS} -D_REENTRANT -D_XOPEN_SOURCE=600" -DABSL_RUN_TESTS=OFF -DBUILD_TESTING=OFF -DCMAKE_CXX_STANDARD=17
             #-DCMAKE_CXX_STANDARD=11 -DCMAKE_CXX_STANDARD_REQUIRED=ON
             # -DCMAKE_CXX_FLAGS="-Vgcc_ntoaarch64le_cxx -D_XOPEN_SOURCE=600" -DCMAKE_C_FLAGS="-Vgcc_ntoaarch64le -D_XOPEN_SOURCE=600" -DABSL_RUN_TESTS=OFF -DBUILD_TESTING=OFF
elif [ ${repository} = "benchmark" ]; then
            #qnx-8155_build_env_prepared benchmark
            cd $(mkdir build && echo build)
            # sed -i '5i#include <limits>' /apollo/src/benchmark/src/benchmark_register.h

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBENCHMARK_ENABLE_TESTING=OFF -DCMAKE_CXX_FLAGS="-Wno-implicit-fallthrough"

elif [ ${repository} = "CLI11" ]; then
            # sa8620_build_env_prepared CLI11
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
elif [ ${repository} = "fastcdr" ]; then
             # sa8620_build_env_prepared fastcdr
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "fastrtps" ]; then
             cd Fast-DDS
             sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/include/fastrtps/rtps/exceptions/Exception.h
             sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/src/cpp/rtps/exceptions/Exception.cpp
             pwd
             cd $(mkdir build && echo build)
             cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -Wno-dev -DTHIRDPARTY=ON -DCMAKE_CXX_STANDARD=11
             make -j4
             make install
             cd ../thirdparty/fastcdr
             cd $(mkdir build && echo build)
             cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/fastcdr -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
             
             
#error: code adjust
  elif [ ${repository} = "gperftools" ]; then

    	    ./autogen.sh
    	    export CXXFLAGS="-Dcfree=tc_cfree -Dmallopt=tc_mallopt -D_REENTRANT"
    	    # export CXXFLAGS="-D_GLIBCXX_USE_CXX11_ABI=0 -D_QNX_SOURCE -DCFREE_RETURNS_INT"

    	    qnx-horizon_j6b_build_env_prepared gperftools
    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --enable-libunwind=no # CXXFLAGS="CXXFLAGS -D_QNX_SOURCE"

elif [ ${repository} = "libevent" ]; then
    	  qnx-horizon_j6b_build_env_prepared adolc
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
    	    qnx-horizon_j6b_build_env_prepared libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib:$LD_LIBRARY_PATH
            sed -i '/#include <signal.h>/a #ifndef SA_RESTART\n#define SA_RESTART 0x10000000\n#endif' signal.c
            # sed -i '1i #include <netinet/in.h>\n#include <sys/socket.h>' util-internal.h
            # sed -i '/#define evutil_timerclear(tvp)/c #ifndef timerclear\n#define timerclear(tvp) ((tvp)->tv_sec = (tvp)->tv_usec = 0)\n#endif' include/event2/util.h
            #sed -i '/#include <signal.h>/a #ifndef NSIG\n#define NSIG _NSIG\n#endif' evmap.c
            #sed -i '/evutil_check_ifaddrs()/{n; s/^/return -1;\n/}' evutil.c

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib -DCMAKE_EXE_LINKER_FLAGS="-lsocket"

elif [ ${repository} = "ncurses" ]; then

    	    qnx-horizon_j6b_build_env_prepared ncurses
            export LD_LIBRARY_PATH="/apollo/src/sdp/target/qnx/aarch64le/lib/libregex.so":$LD_LIBRARY_PATH
            export LDFLAGS="-L/apollo/src/sdp/target/qnx/aarch64le/lib"


    	    ./configure --prefix=${release_path}/${repository} --with-shared --with-pic --host=$TARGET --disable-termio --without-ada

 elif [ ${repository} = "thrift" ]; then

            cd ../boost
sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : : \/apollo\/src\/sdp\/host\/linux\/x86_64\/usr\/bin\/aarch64-unknown-nto-qnx8.0.0-g++ : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi <architecture>arm  <target-os>qnxnto /g' project-config.jam
            # sed -i 's/project : default-build <toolset>gcc ;/project : default-build <toolset>gcc ; /g' project-config.jam
            # sed -i '41s/QCC/qcc/' tools/build/src/tools/qcc.jam

            qnx-horizon_j6b_build_env_prepared adolc
 ./b2 toolset=gcc target-os=qnx architecture=arm address-model=64 abi=aapcs binary-format=elf link=shared variant=release threading=multi --sysroot=$QNX_TARGET --without-graph_parallel --without-mpi  cxxflags="-D_QNX_SOURCE -D_LITTLE_ENDIAN -fPIC -std=c++11 -Wno-deprecated-declarations" --prefix=${release_path}/boost  --without-python --without-coroutine --without-fiber --without-context install -j16 # --without-container  -Wc,-std=gnu++17  install -j16  linkflags="-lang-c++ -lc++" --without-container --without-log

           qnx-horizon_j6b_build_env_prepared adolc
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
    	    qnx-horizon_j6b_build_env_prepared libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib:$LD_LIBRARY_PATH
            sed -i '/#include <signal.h>/a #ifndef SA_RESTART\n#define SA_RESTART 0x10000000\n#endif' signal.c
            # sed -i '1i #include <netinet/in.h>\n#include <sys/socket.h>' util-internal.h
            # sed -i '/#define evutil_timerclear(tvp)/c #ifndef timerclear\n#define timerclear(tvp) ((tvp)->tv_sec = (tvp)->tv_usec = 0)\n#endif' include/event2/util.h
            #sed -i '/#include <signal.h>/a #ifndef NSIG\n#define NSIG _NSIG\n#endif' evmap.c
            #sed -i '/evutil_check_ifaddrs()/{n; s/^/return -1;\n/}' evutil.c

            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libevent -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib -DCMAKE_EXE_LINKER_FLAGS="-lsocket"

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


            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -Wno-dev -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_ROOT=${release_path}/boost -DBUILD_TESTING=ON -DBUILD_PYTHON=OFF -DBUILD_NODEJS=OFF -DBUILD_CPP=ON -DBUILD_JAVA=OFF -DBUILD_C_GLIB=ON -DBUILD_JAVASCRIPT=OFF -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so -DBUILD_COMPILER=OFF -DWITH_OPENSSL=ON -DWITH_LIBEVENT=ON -DWITH_ZLIB=ON -DLIBEVENT_INCLUDE_DIRS=${release_path}/libevent/include -DLIBEVENT_LIBRARIES=${release_path}/libevent/lib/libevent-2.1.so -DCMAKE_CXX_STANDARD=11 -DCMAKE_CXX_STANDARD_REQUIRED=ON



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
             qnx-horizon_j6b_build_env_prepared uuid
             export CFLAGS='-Wno-implicit-function-declaration'
             sed -i '16d' randutils.c
            ./configure --prefix=${release_path}/${repository} --host=$TARGET --enable-shared=yes --build x86_64-linux-gnu --with-pic
            autoreconf -ivf
elif [ ${repository} = "json" ]; then
            cd $(mkdir build && echo build)
            qnx-horizon_j6b_build_env_prepared json
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DJSON_BuildTests=OFF -DJSON_MultipleHeaders=ON

elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "sqlite" ]; then
             qnx-horizon_j6b_build_env_prepared sqlite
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
           qnx-horizon_j6b_build_env_prepared adolc
           cd ../openssl
           export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
           export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH
          ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
           sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
           make -j16
           make install
           unset LDFLAGS
           unset LIBRARY_PATH
           qnx-horizon_j6b_build_env_prepared adolc
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http LDFLAGS="-L${release_path}/openssl/lib" CPPFLAGS="-I${release_path}/openssl/include"
            make -j16
            make install
            echo "dependence build sqlite..."
            qnx-horizon_j6b_build_env_prepared adolc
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
            qnx-horizon_j6b_build_env_prepared libtiff
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libtiff -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

            make -j4
            make install
            unset LDFLAGS

            echo "building PROJ...."
            qnx-horizon_j6b_build_env_prepared proj
            # export LDFLAGS="-ldl"
            cd ../../proj
            # sed -i 's/-ldl//g' ./src/lib_proj.cmake
            sed -i '400s/.*/if(DL_LIB)/' ./src/lib_proj.cmake
            # export CMAKE_PREFIX_PATH=${release_path}/sqlite/bin/sqlite3:$CMAKE_PREFIX_PATH
            export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"
            export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib::$LD_LIBRARY_PATH
            cd $(mkdir build && echo build)
            ls  /usr/lib/ldqnx-64.so.2
            cmake .. -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DEXE_SQLITE3=/usr/bin/sqlite3 -DSQLITE3_INCLUDE_DIR=${release_path}/sqlite/include -DSQLITE3_LIBRARY=${release_path}/sqlite/lib/libsqlite3.so -DCURL_INCLUDE_DIR=${release_path}/curl/include -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DTIFF_INCLUDE_DIR=${release_path}/libtiff/include -DTIFF_LIBRARY_RELEASE=${release_path}/libtiff/lib/libtiff.so -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DAPPLE=False -DOPENSSL_ROOT_DIR=/apollo/src/output/openssl -DOPENSSL_INCLUDE_DIR=/apollo/src/output/openssl/include -DOPENSSL_CRYPTO_LIBRARY=/apollo/src/output/openssl/lib/libcrypto.so -DOPENSSL_SSL_LIBRARY=/apollo/src/output/openssl/lib/libssl.so 

elif [[ ${repository} == "aws-sdk-cpp" ]]; then
            qnx-horizon_j6b_build_env_prepared aws-sdk-cpp
            cd ../zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
            make -j4
            make install

            cd ../../openssl
            qnx-horizon_j6b_build_env_prepared adolc
            export LDFLAGS="-L${QNX_TARGET}/aarch64le/lib -lsocket -lm"
            export LIBRARY_PATH=${QNX_TARGET}/aarch64le/lib:$LIBRARY_PATH

            ./Configure linux-aarch64 no-asm no-async shared --prefix=${release_path}/openssl no-afalgeng no-docs
            sed -i '/^CNF_EX_LIBS=/s/-ldl//g' Makefile
            make -j16
            make install
            unset LDFLAGS
            unset LIBRARY_PATH
            qnx-horizon_j6b_build_env_prepared curl
            cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl --with-ssl=${release_path}/openssl  --enable-shared --enable-static=no --host=$TARGET --enable-http
            make -j16
            make install

            cd ../aws-sdk-cpp
            cd $(mkdir build && echo build)
            cmake .. -DBUILD_ONLY="core;s3;kms;s3-encryption" -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_PREFIX_PATH=${release_path} -DENABLE_TESTING=OFF -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DCURL_INCLUDE_DIR=${release_path}/curl/include -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so  -Dcrypto_SHARED_LIBRARY=${release_path}/openssl/lib/libcrypto.so -Dcrypto_INCLUDE_DIR=${release_path}/openssl/include -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake
            
elif [ ${repository} = "jemalloc" ]; then
             # ./autogen.sh 
            export SYSROOT=$QNX_TARGET
             qnx-horizon_j6b_build_env_prepared adolc
            ./configure --prefix=${release_path}/${repository} --host=$TARGET --disable-static --enable-shared --enable-cxx --enable-prof --disable-prof-libgcc --disable-prof-gcc CFLAGS="--sysroot=$SYSROOT -I$SYSROOT/usr/include  -D__QNX__ -D_QNX_SOURCE -D_POSIX_C_SOURCE=200112L" CXXFLAGS="--sysroot=$SYSROOT -I$SYSROOT/usr/include  -D__QNX__ -D_QNX_SOURCE -D_POSIX_C_SOURCE=200112L -std=c++11" LDFLAGS="--sysroot=$SYS_ROOT -L$SYS_ROOT/usr/lib -latomic -lc++ -lc"

 elif [ ${repository} = "libuv" ]; then
             #sed -i 's/qtime->nsec/qtime->sec/g' ./src/unix/qnx.c
             sed -i 's/new_cpuinfo/cpuinfo/g' ./src/unix/qnx.c

             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake

elif [ ${repository} = "sophus" ]; then
           cd ../eigen
           cd $(mkdir build && echo build)
           echo "eigen build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_TESTING=OFF -Wno-dev -DCMAKE_CXX_FLAGS="-stdlib=libstdc++"
           make -j4
           make install
           
           cd ../../fmt
           cd $(mkdir BUILD && echo BUILD)
           echo "fmt build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/fmt -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DFMT_TEST=OFF
           make -j4
           make install
           
           cd ../../sophus
           cd $(mkdir BUILD && echo BUILD)
           echo "sophus build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -Dfmt_DIR=${release_path}/fmt/lib/cmake/fmt -DBUILD_SOPHUS_TESTS=OFF

elif [ ${repository} = "libcgroup" ]; then
        qnx-horizon_j6b_build_env_prepared libcgroup
        cp -r ../gtest/* ./googletest
        cd googletest
        cmake -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_SHARED_LIBS=ON .
        make 
        cd ..
        
        sudo apt update
        sudo apt install -y bison flex m4 autoconf automake
        
        sed -i '13,20 s/^/#/' bootstrap.sh
        sed -i '27s/$/ --host=$TARGET/' bootstrap.sh
        # sed -i 's/\bparse\.c\b/parse.tab.c/g' ./src/Makefile.am
        # sed -i 's/\bparse\.h\b/parse.tab.h/g' ./src/Makefile.am

        
       # sed -i 's/git checkout release-1\.8\.0/git checkout release-1.12.1/g' bootstrap.sh
        # sed -i 's/cmake -DBUILD_SHARED_LIBS=ON/cmake -DCMAKE_TOOLCHAIN_FILE=${rootPath}\/env_for_build\/build_config\/toolchain-qnx-horizon_j6b.cmake -DBUILD_SHARED_LIBS=ON/g' bootstrap.sh
       # sed -i 's#https://github.com/google/googletest.git#https://codehub.devcloud.cn-north-4.huaweicloud.com/2e2c25f56396439aa2cf8a8d7e68f2c7/ThirdParty/3rdSource/gtest.git#g' .gitmodules
        ./bootstrap.sh
        echo "wwwwwwwwwwwwwwwwwwwwwwww"
        sed -i '18857,18862 s/^/#/' configure
        export PATH=/usr/bin:$PATH
        ./configure --prefix=${release_path}/${repository} --enable-shared=yes --host=$TARGET --disable-pam M4=/usr/bin/m4 YACC=/usr/bin/bison
        make 
        cd src
        ln -sf parse.tab.c parse.c
        ln -sf parse.tab.h parse.h
        cd ..
        sed -i '/#include <features.h>/d' ./include/libcgroup/error.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/init.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/iterators.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/groups.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/log.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/tasks.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/tools.h
        sed -i '/#include <features.h>/d' ./include/libcgroup/config.h
        sed -i '/#include <stdbool.h>/a #include <stdint.h>\n#ifndef u_int64_t\ntypedef uint64_t u_int64_t;\n#endif' /apollo/src/libcgroup/include/libcgroup/groups.h
        sed -i '/#include <mntent.h>/d' ./src/libcgroup-internal.h
        sed -i '/#include <fts.h>/d' ./src/libcgroup-internal.h


        echo "wwwwwwwwwwwwwwwwww2"


elif [ ${repository} = "ad-rss-lib" ]; then
        cd $(mkdir BUILD && echo BUILD)
        cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DBUILD_TESTING=OFF


elif [ ${repository} = "metis" ]; then
     cd ../GKlib
     sed -i '32c\set(GKlib_COPTIONS "${GKlib_COPTIONS} -march=armv8-a -mtune=generic")' GKlibSystem.cmake
     sed -i '16c\target_link_libraries(${prog} GKlib regex m)' ./test/CMakeLists.txt

     cd $(mkdir BUILD && echo BUILD)
        cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/GKlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DGKREGEX=OFF -DPCRE=OFF
     make -j4
     make install
     
     cd ../../metis
     qnx-horizon_j6b_build_env_prepared metis
     
     sed -i '52c\add_subdirectory("build/xinclude")' CMakeLists.txt
 #sed -i '37a\
#elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|aarch64le")\
 # set(GK_COPTIONS "${GK_COPTIONS} -march=armv8-a -mtune=generic")' ./conf/gkbuild.cmake
  
  sed -i '39c\set(GK_COPTIONS "${GK_COPTIONS} -march=armv8-a -mtune=generic")' ./conf/gkbuild.cmake
  sed -i 's/target_link_libraries(${prog} metis GKlib m)/target_link_libraries(${prog} metis GKlib m regex)/g' ./programs/CMakeLists.txt  
  sed -i '242c\#if !defined(MACOS) && !defined(_QNX_SOURCE)' ./programs/gpmetis.c
  sed -i '175c\#if !defined(MACOS) && !defined(_QNX_SOURCE)' ./programs/ndmetis.c
  sed -i '191c\#if !defined(MACOS) && !defined(_QNX_SOURCE)' ./programs/mpmetis.c
  export CFLAGS="-D_QNX_SOURCE"
  make config shared=1 cc=$CC prefix=${release_path}/${repository} gklib_path=${release_path}/GKlib i64=1 r64=1 

      # cd $(mkdir BUILD && echo BUILD)
      # cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-horizon_j6b.cmake -DGKLIB_PATH:PATH=${release_path}/GKlib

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
