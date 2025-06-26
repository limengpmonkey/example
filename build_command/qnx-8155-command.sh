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
    export READELF=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-ar
    export AR=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-ar
    export NM=${qnx_COMPILE_TOOLCHAIN}/aarch64-unknown-nto-qnx7.0.0-nm
    
    export LD_LIBRARY_PATH=${qnx_ROOT}/target/qnx7/aarch64le/lib:${qnx_ROOT}/target/qnx7/aarch64le/usr/lib:$LD_LIBRARY_PATH
       #cp ${sa8620_ROOT}/sysroots/aarch64-oe-linux/lib/ld-linux-aarch64.so.1 /lib/ld-linux-aarch64.so.1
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
           ./configure --prefix=${release_path}/ColPack --enable-shared=yes --host=$TARGET
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --with-colpack=${release_path}/ColPack --enable-shared=yes --with-pic --host=$TARGET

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
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DGTEST_HAS_POSIX_RE=0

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
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGTSAM_WITH_TBB=OFF -DBOOST_ROOT=${release_path}/boost -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_NO_SYSTEM_PATHS=ON -DBoost_NO_BOOST_CMAKE=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DBoost_NO_SYSTEM_PATHS=ON -DCMAKE_CXX_FLAGS="-march=armv8-a" -DGTSAM_BUILD_WITH_MARCH_NATIVE=OFF
           
elif [ ${repository} = "jsoncpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DJSONCPP_WITH_TESTS=OFF

#error  
elif [ ${repository} = "libyuv" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DENABLE_NEON=ON -DENABLE_SVE2=OFF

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
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libpng -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DCMAKE_EXE_LINKER_FLAGS="-lm -lgcc" -DCMAKE_MAKE_PROGRAM=make
            make -j4
            make install
            
            cd ../../mozjpeg
            cd $(mkdir build && echo build)            
            export CMAKE_LIBRARY_PATH=${release_path}/libpng/lib:$CMAKE_LIBRARY_PATH
            export CMAKE_INCLUDE_PATH=${release_path}/libpng/include:$CMAKE_INCLUDE_PATH

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DPNG_LIBRARY=${release_path}/libpng/lib/libpng.so -DPNG_PNG_INCLUDE_DIR=${release_path}/libpng/include/libpng16 -DZLIB_ROOT=${release_path}/zlib -DPNG_ROOT=${release_path}/libpng -Wno-dev -DCMAKE_FIND_ROOT_PATH=/apollo/src
            
elif [ ${repository} = "nanopb" ]; then
            qnx-8155_build_env_prepared nanopb
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake
         
elif [ ${repository} = "osqp" ]; then
            qnx-8155_build_env_prepared osqp
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-qnx-8155.cmake 
else
    echo "test"
fi
        
make -j4
make install $ARGUMENTS_INSTALL

if [ ${repository} != "nanopb" ] && [ ${repository} != "qpOASES" ]; then
    echo "Remove all symbols not needed by relocations..." 
    $STRIP --strip-unneeded ${release_path}/${repository}/lib/*.so*
    $STRIP --strip-unneeded ${release_path}/${repository}/lib64/*.so*
fi



