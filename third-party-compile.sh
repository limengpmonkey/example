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

function get_help() {
    echo "
Please enter: 'third-party-codeSync.sh [options] ...

Options:
    -h, --help           Display this help and exit
    --lib                library repository name,such as glog, gtest, gflag, the default is all
    --version            repository build version number;
    --os                 build OS version, such as linux, android, android-r26b, qnx ..., the default is linux
    --soc                build soc version, such as horizon-j6e, horizon-j6b, horizon-j3,...., the default is horizon-j6e
    "
}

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
        lib=$1
        #[[ ! $lib =~ glog|gtest|gflags|ADOL-C|all ]] && {
        #    echo "lib value must be: glog、gtest、all"
        #    exit 1
       # }
        ;;
     --os)
        shift;
        OS=$1
        [[ ! $OS =~ linux|android|android-r26b|qnx ]] && {
            echo "os value must be: linux、android、android-r26b、qnx"
            exit 1
        }
        ;;
     --soc)
        shift;
        SOC=$1
        [[ ! $SOC =~ horizon-j3|horizon-j6|horizon-j6b|8155|8255|x86_64|8620 ]] && {
            echo "soc value must be: horizon-j3, horizon-j6,x86_64"
            exit 1
        }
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

echo "======================================="
echo "============ build params ============="
echo "======================================="
echo "REPOSITOY_NAME:       " $lib
echo "REPOSITORY_VERSION:   " $VERSION
echo "BUILD_OS:             " $OS
echo "BUILD_SOC:            " $SOC
echo "======================================="

function download_tools_chain(){
    local os=$1
    local soc=$2
    if [ ${os} = "android" ]; then
        if [ ! -f "android-ndk-r19c/source.properties" ]; then
            ${rootPath}/env_for_build/download_android_sdk.sh r19c
            rm -rf android-ndk-r19c-linux-x86_64.zip
        fi
    elif [ ${os} = "android-r26b" ]; then
        if [ ! -f "android-ndk-r26b/source.properties" ]; then
            ${rootPath}/env_for_build/download_android_sdk.sh r26b
           # rm -rf android-ndk-r26b-linux.zip
        fi
       
    elif [[ ${os} == "qnx" ]] && [[ ${soc} == "8155" ]]; then
        if [ ! -f "sdp/qnxsdp-env.sh" ]; then
            ${rootPath}/env_for_build/download_qnx-8155_sdp.sh
            current_path=$(pwd)
            sed -i "s|\$HOME|$current_path|g" ./sdp/qnxsdp-env.sh 
        fi
        pwd  
        source sdp/qnxsdp-env.sh
        qcc -V
        
    elif [[ ${os} == "qnx" ]] && [[ ${soc} == "8255" ]]; then
        if [ ! -f "sdp/qnxsdp-env.sh" ]; then
            ${rootPath}/env_for_build/download_qnx-8255_sdp.sh
            current_path=$(pwd)
            sed -i "s|\$HOME|$current_path|g" ./sdp/qnxsdp-env.sh 
        fi
        pwd  
        source sdp/qnxsdp-env.sh
        qcc -V
        q++ -V
    
    elif [[ ${os} == "qnx" ]] && [[ ${soc} == "horizon-j6b" ]]; then
        if [ ! -f "sdp/qnxsdp-env.sh" ]; then
           ${rootPath}/env_for_build/download_qnx_sdp.sh "qnx800.tar.gz"
           # current_path=$(pwd)
           # sed -i "s|\$HOME|$current_path|g" ./sdp/qnxsdp-env.sh 
        fi
        pwd  
        source sdp/qnxsdp-env.sh
        #qcc -V
        #q++ -V
    elif [ ${soc} = "horizon-j6e" ]; then
    
        chmod a+x ${rootPath}/env_for_build/download_horizon-j6_sdk.sh
        ${rootPath}/env_for_build/download_horizon-j6_sdk.sh
        
    elif [ ${soc} = "horizon-j3" ]; then
         echo "horizon-j3"
         
    elif [[ ${os} = "linux" ]] && [[ ${soc} == "8620" ]]; then
         chmod a+x ${rootPath}/env_for_build/download_linux_8620_sdk.sh
         ${rootPath}/env_for_build/download_linux_8620_sdk.sh

    else
       echo "[error]: please check build --os or --soc option, current option is --os $os --soc $soc"
       exit 1
    fi
}

lib_build_env_prepared()
{
    local NDK=$1 

    if [ -z ${NDK} ]; then
        echo "please set env NDK before"
    fi

    export TOOLCHAIN=$NDK/toolchains/llvm/prebuilt/linux-x86_64
    export TARGET=aarch64-linux-android
    export API=28
    export AR=$TOOLCHAIN/bin/llvm-ar
    export CC=$TOOLCHAIN/bin/$TARGET$API-clang
    export AS=$CC
    export CXX=$TOOLCHAIN/bin/$TARGET$API-clang++
    export LD=$TOOLCHAIN/bin/ld
    export STRIP=$TOOLCHAIN/bin/llvm-strip

}


j6e_build_env_prepared()
{
    export J6E_TOOLCHAIN=/apollo/src/appsdk/toolchain/arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu
    export CC=${J6E_TOOLCHAIN}/bin/aarch64-none-linux-gnu-gcc
    export CXX=${J6E_TOOLCHAIN}/bin/aarch64-none-linux-gnu-g++
    export AR=${J6E_TOOLCHAIN}/bin/aarch64-none-linux-gnu-ar
    export RANLIB=${J6E_TOOLCHAIN}/bin/aarch64-none-linux-gnu-ranlib
    export LD=${J6E_TOOLCHAIN}/bin/aarch64-none-linux-gnu-ld
    export STRIP=${J6E_TOOLCHAIN}/bin/aarch64-none-linux-gnu-strip
    
    export OS=linux
    export TARGET=aarch64-linux-linux
    export LDFLAGS="-ldl"
    # export HOST=x86_64-linux-linux
    export PATH=$PATH:${J6E_TOOLCHAIN}/bin
    # export SYSROOT=${J6E_TOOLCHAIN}
    # export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:${J6E_TOOLCHAIN}/aarch64-none-linux-gnu/libc:${J6E_TOOLCHAIN}/aarch64-none-linux-gnu:$LD_LIBRARY_PATH/aarch64-none-linux-gnu/lib
    # CPPFLAGS="-I${J6E_TOOLCHAIN}/aarch64-none/-linux-gun/include/"
    # LDFLAGS=$LDFLAGS:"-L${J6E_TOOLCHAIN}/lib/ -L${J6E_TOOLCHAIN}/lib64/"
    export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:${J6E_TOOLCHAIN}/aarch64-none-linux-gnu/lib64:${J6E_TOOLCHAIN}/aarch64-none-linux-gnu/libc/lib:${J6E_TOOLCHAIN}/aarch64-none-linux-gnu/libc/lib64
    cp ${J6E_TOOLCHAIN}/aarch64-none-linux-gnu/libc/lib/ld-linux-aarch64.so.1 /lib/ld-linux-aarch64.so.1
}

sa8620_build_env_prepared()
{
 
   export sa8620_ROOT=/apollo/src/sdk
   export sa8620_COMPILE_TOOLCHAIN=${sa8620_ROOT}/sysroots/x86_64-oesdk-linux/usr/bin/aarch64-oe-linux
   unset LD_LIBRARY_PATH
   source /apollo/src/sdk/environment-setup-aarch64-oe-linux
   
   export TARGET=aarch64-oe-linux
    
    if [ $1 = "openssl" ]; then
    
        cd $(mkdir PERL && echo PERL)
        wget https://www.cpan.org/src/5.0/perl-5.34.1.tar.gz
        tar -xzf perl-5.34.1.tar.gz
        cd perl-5.34.1
        ./Configure -des -Dprefix=/usr/local/perl-5.34.1
        make -j$(nproc)
        sudo make install
        sudo ln -sf /usr/local/perl-5.34.1/bin/perl /usr/bin/perl
        cd ../..
        rm -rf PERL
     else
       export CC=${sa8620_COMPILE_TOOLCHAIN}/$CC
       export CXX=${sa8620_COMPILE_TOOLCHAIN}/$CXX
       export CPP=${sa8620_COMPILE_TOOLCHAIN}/$CPP
       export AS=${sa8620_COMPILE_TOOLCHAIN}/$AS
       export LD=${sa8620_COMPILE_TOOLCHAIN}/$LD
       export GDB=${sa8620_COMPILE_TOOLCHAIN}/$GDB
       export STRIP=${sa8620_COMPILE_TOOLCHAIN}/$STRIP
       export RANLIB=${sa8620_COMPILE_TOOLCHAIN}/$RANLIB
       export OBJCOPY=${sa8620_COMPILE_TOOLCHAIN}/$OBJCOPY
       export OBJDUMP=${sa8620_COMPILE_TOOLCHAIN}/$OBJDUMP
       export READELF=${sa8620_COMPILE_TOOLCHAIN}/$READELF
       export AR=${sa8620_COMPILE_TOOLCHAIN}/$AR
       export NM=${sa8620_COMPILE_TOOLCHAIN}/$NM
       export LD_LIBRARY_PATH=${sa8620_ROOT}/sysroots/aarch64-oe-linux/lib:${sa8620_ROOT}/sysroots/aarch64-oe-linux/usr/lib:$LD_LIBRARY_PATH
       cp ${sa8620_ROOT}/sysroots/aarch64-oe-linux/lib/ld-linux-aarch64.so.1 /lib/ld-linux-aarch64.so.1
       export PATH=$PATH:${sa8620_COMPILE_TOOLCHAIN}
    fi
    echo "CC:$CC"
    echo "CXX:$CXX"
}

lib_build_env_free()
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

function android_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
       
        cd ..
        ls
        if [ $OS = "android-r26b" ]; then
            build_command/android-ndk26b-command.sh --lib $repository
        
        else
            build_command/android-ndk19c-command.sh --lib $repository
        fi        
        echo "----------------build: $repository finished -----------------"
 }


function j6e_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
        ARGUMENTS_INSTALL=""
        echo "----------------begin to build: $repository -------- --------"

        release_path=${rootPath}/src/output
        rm -rf ${release_path}/${repository}
        
        cd ${rootPath}/src/${repository}
        
        # j6e build command
        if [ ${repository} = "apriltag" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
        elif [ ${repository} = "boost" ]; then
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/appsdk\/toolchain\/arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu\/bin\/aarch64-none-linux-gnu-gcc : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            j6e_build_env_prepared
            ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context install -j16
        elif [ ${repository} = "cereal" ]; then
            cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DBUILD_TESTS=OFF -DSKIP_PERFORMANCE_COMPARISON=ON   
         elif [ ${repository} = "eigen" ]; then
           cd $(mkdir build && echo build)
           # sudo apt-get update
           # sudo apt-get install libsuitesparse-dev libsuperlu-dev -y
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
         elif [ ${repository} = "gflags" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
         elif [ ${repository} = "gtsam" ]; then
             cd ../boost
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/appsdk\/toolchain\/arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu\/bin\/aarch64-none-linux-gnu-gcc : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            j6e_build_env_prepared
            ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi install -j16
            
            cd ../gtsam
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGTSAM_WITH_TBB=OFF -DBOOST_ROOT=${release_path}/boost -DBOOST_INCLUDEDIR=${release_path}/boost/include -DBOOST_LIBRARYDIR=${release_path}/boost/lib -DBoost_NO_SYSTEM_PATHS=ON -DBoost_NO_BOOST_CMAKE=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DCMAKE_CXX_FLAGS="-march=armv8-a" -DGTSAM_BUILD_WITH_MARCH_NATIVE=OFF
            
        elif [ ${repository} = "glog" ]; then
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           
        elif [ ${repository} = "ceres-solver" ]; then
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/glog -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           make -j4
           make install
           cd ../../eigen
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           make -j4
           make install
           
           cd ../../ceres-solver
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Dglog_DIR=${release_path}/glog/lib/cmake/glog -DGLOG_INCLUDE_DIR=${release_path}/glog/include -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake/Eigen3Config.cmake -DGLOG_LIBRARY=${release_path}/glog/lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
         
        elif [ ${repository} = "openssl" ]; then
           j6e_build_env_prepared
           ./config 
           ./Configure linux-aarch64 shared --prefix=${release_path}/${repository}
           # remove -m64 dependence
           sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
           sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
        
        elif [ ${repository} = "curl" ]; then
           j6e_build_env_prepared
           cd ../openssl
           ./config 
           ./Configure linux-aarch64 shared --prefix=${release_path}/openssl
           make -j8
           make install
           
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/${repository} --with-ssl=${release_path}/openssl --with-pic --enable-shared --enable-static=no --host=$TARGET --with-https
           # not stable with download github 
        elif [ ${repository} = "ethzasl_apriltag2" ]; then
            sudo apt-get update
            
            sudo apt-get install ros-noetic-catkin-simple python3-empy python3-nose ros-noetic-cmake-modules -y
            pip install empy
            # pip3.10 install --upgrade pip
            pip install catkin-pkg
            #sudo apt-get lsb-release python3-lsb-y
            #sudo ln -s /usr/bin/python3 /usr/bin/python
            # dpkg -L python3-empty
            cd ../catkin-0.8.9
            cd $(mkdir BUILD && echo BUILD)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/catkin -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCATKIN_ENABLE_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
            make -j4
            make install
            cd ../../output/catkin
            source setup.bash
               
            cd ../../catkin_simple-0.1.1
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/catkin_simple -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -Dcatkin_DIR=${release_path}/catkin/share/catkin/cmake/catkinConfig.cmake -DCATKIN_ENABLE_TESTING=OFF
            make -j4
            make install
            cd ../../output/catkin_simple
            env.sh
            
            cd ../../cmake_modules-0.5.0
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/cmake_modules -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DCATKIN_ENABLE_TESTING=OFF
            make -j4
            make install
            cd ../../output/cmake_modules
            env.sh
            
            cd ../../eigen_catkin-master
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen_catkin -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DCATKIN_ENABLE_TESTING=OFF -Dcatkin_simple_DIR=${release_path}/catkin_simple/share/catkin_simple/cmake -Wno-dev
            make -j4
            make install
            # cd ../../output/cmake_modules
            # env.sh
            
            cd ../../opencv3_catkin-master
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/opencv3_catkin -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DCATKIN_ENABLE_TESTING=OFF -Dcatkin_simple_DIR=${release_path}/catkin_simple/share/catkin_simple/cmake
            make -j4
            make install
            
            cd ../../ethzasl_apriltag2
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCATKIN_ENABLE_TESTING=OFF -Dcatkin_simple_DIR=${release_path}/catkin_simple/share/catkin_simple/cmake -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -Dcmake_modules_DIR=${release_path}/cmake_modules/share/cmake_modules/cmake -Deigen_catkin_DIR=${release_path}/eigen_catkin/share/eigen_catkin/cmake -Dopencv3_catkin_DIR=${release_path}/opencv3_catkin/share/opencv3_catkin/cmake
            
       elif [ ${repository} = "FFmpeg" ]; then
           j6e_build_env_prepared
           cd ../x264-snapshot-20180730-2245-stable
           ./configure --enable-shared --disable-static --prefix=${release_path}/x264 --host=$TARGET 
           make -j4
           make install
           cd ../FFmpeg
           ./configure --disable-static --enable-shared --prefix=${release_path}/${repository} --enable-libx264 --enable-gpl --extra-cflags="-I${rootPath}/src/x264-snapshot-20180730-2245-stable" --extra-ldflags="-L${rootPath}/src/x264-snapshot-20180730-2245-stable" --enable-small --extra-libs="-lpthread -lm" --enable-cross-compile --arch=arm64 --target-os=linux --cross-prefix=aarch64-none-linux-gnu-
       elif [ ${repository} = "gtest" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           
       elif [ ${repository} = "jsoncpp" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DJSONCPP_WITH_TESTS=OFF
       
       elif [ ${repository} = "libyuv" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
       
       elif [ ${repository} = "libzmq" ]; then
           j6e_build_env_prepared
           ./autogen.sh -fi
           ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --disable-Werror
       
       elif [ ${repository} = "log4cplus" ]; then
           
           mv ${rootPath}/src/catch/* ./catch
           mv ${rootPath}/src/threadpool/* ./threadpool
           
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
        #error
        elif [ ${repository} = "lz4" ]; then
            
            ARGUMENTS_INSTALL="PREFIX=${release_path}/${repository}"
        
        elif [ ${repository} = "zlib" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
             
         elif [ ${repository} = "mozjpeg" ]; then
            cd ../zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
            make -j4
            make install
            
            cd ../../libpng
            cd $(mkdir build && echo build)
            export CFLAGS="-I${release_path}/zlib/include"
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libpng -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so
            make -j4
            make install
            
            cd ../../mozjpeg
            cd $(mkdir build && echo build)            
            export CMAKE_LIBRARY_PATH=${release_path}/libpng/lib:$CMAKE_LIBRARY_PATH
            export CMAKE_INCLUDE_PATH=${release_path}/libpng/include:$CMAKE_INCLUDE_PATH

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DPNG_LIBRARY=${release_path}/libpng/lib/libpng.so -DPNG_PNG_INCLUDE_DIR=${release_path}/libpng/include -DZLIB_ROOT=${release_path}/zlib -DPNG_ROOT=${release_path}/libpng -Wno-dev -DCMAKE_FIND_ROOT_PATH=${release_path}
         elif [ ${repository} = "nanopb" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
         
         elif [ ${repository} = "osqp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
          
         elif [ ${repository} = "protobuf" ]; then
             j6e_build_env_prepared
             ./autogen.sh
             ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET 
         elif [ ${repository} = "qpOASES" ]; then
             cd $(mkdir build && echo build)
             export CFLAGS="-fPIC"
             export CXXFLAGS="-fPIC"
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
         elif [ ${repository} = "sqlite" ]; then
             j6e_build_env_prepared
             cd ../tcl8.6.0/unix
             export tcl_cv_strtod_buggy=1
             export ac_cv_func_strtod=yes

             ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --host=aarch64-none-linux-gnu --disable-symbols CFLAGS="-fPIC" 
             make -j4 
             make install
             cd ../../sqlite
            ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=aarch64-none-linux-gnu --with-tcl=${release_path}/tcl/lib
            
          elif [ ${repository} = "vsomeip" ]; then
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/appsdk\/toolchain\/arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu\/bin\/aarch64-none-linux-gnu-gcc : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            j6e_build_env_prepared
            ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi install -j16
            
            cd ../vsomeip
            cd $(mkdir build && echo build)
            
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake  -DCMAKE_CXX_FLAGS="-Wno-stringop-overflow" -DGTEST_ROOT=${rootPath}/src/gtest
            #-DCMAKE_CXX_FLAGS="-Wno-error=stringop-overflow"
            
         elif [ ${repository} = "x264" ]; then
             j6e_build_env_prepared
            ./configure --prefix=${release_path}/${repository} --enable-pic --enable-shared --host=aarch64-none-linux-gnu 
            
            
         elif [ ${repository} = "x265" ]; then
            cd source
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev -DENABLE_STATIC=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
            
                        
          elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
          
          elif [ ${repository} = "zlib" ]; then
             j6e_build_env_prepared
             ./configure --prefix=${release_path}/${repository} --host=aarch64-none-linux-gnu
         
         elif [ ${repository} = "abseil-cpp" ]; then
             cd $(mkdir build && echo build)
             sed -i '43i#include <limits>' ../absl/synchronization/internal/graphcycles.cc 
             sed -i '44i#include <cstdint>' ../absl/synchronization/internal/graphcycles.cc
             sed -i 's/size_t stack_size = (std::max(SIGSTKSZ, 65536) + page_mask) & ~page_mask;/size_t stack_size = (std::max(static_cast<int>(SIGSTKSZ), 65536) + page_mask) \& ~page_mask;/g' ../absl/debugging/failure_signal_handler.cc
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=False -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DCMAKE_CXX_STANDARD=11 -DCMAKE_CXX_STANDARD_REQUIRED=ON
             
          elif [ ${repository} = "adolc" ]; then
    	    cd ../ColPack
    	    j6e_build_env_prepared
    	    autoreconf -vif
           ./configure --prefix=${release_path}/${repository} --enable-shared=yes --host=aarch64-none-linux-gnu 
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --with-colpack=${release_path}/ColPack --enable-shared=yes --with-pic --host=aarch64-none-linux-gnu --enable-sparse
          
          elif [ ${repository} = "benchmark" ]; then
            cd $(mkdir build && echo build)
            sed -i '5i#include <limits>' /apollo/src/benchmark/src/benchmark_register.h

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
          
          elif [ ${repository} = "civetweb" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DCIVETWEB_ENABLE_CXX=ON -DCIVETWEB_ENABLE_WEBSOCKETS=ON
            
          elif [ ${repository} = "CLI11" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
            
          elif [ ${repository} = "fastcdr" ]; then
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
         
         elif [ ${repository} = "fastrtps" ]; then
             cd Fast-DDS
             #sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/include/fastrtps/rtps/exceptions/Exception.h
             # sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/src/cpp/rtps/exceptions/Exception.cpp
             pwd
             cd $(mkdir build && echo build)
             cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -Wno-dev -DTHIRDPARTY=ON -DCMAKE_CXX_STANDARD=11
             make -j4
             make install
             cd ../thirdparty/fastcdr
             cd $(mkdir build && echo build)
             cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/fastcdr -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
             
         elif [ ${repository} = "fmt" ]; then
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
         elif [ ${repository} = "gperftools" ]; then
    	    
    	    j6e_build_env_prepared
    	    ./autogen.sh
    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=aarch64-none-linux-gnu
    	  
    	  elif [ ${repository} = "libevent" ]; then
    	  
    	    cd ../openssl
    	    j6e_build_env_prepared
           ./config 
           ./Configure linux-aarch64 shared --prefix=${release_path}/openssl
           # remove -m64 dependence
           sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
           sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
           make -j4
           make install       
    	    
    	    cd ../libevent
    	    ./autogen.sh -ivf
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"

    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=aarch64-none-linux-gnu --with-openssl
    	    
         elif [ ${repository} = "ncurses" ]; then
    	    
    	    j6e_build_env_prepared
    	    ./configure --prefix=${release_path}/${repository} --with-shared --with-pic --host=aarch64-none-linux-gnu --disable-stripping
    	    
    	
    	 elif [ ${repository} = "thrift" ]; then
    	    
    	    cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/appsdk\/toolchain\/arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu\/bin\/aarch64-none-linux-gnu-gcc : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            j6e_build_env_prepared
          ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared threading=multi variant=release --without-graph_parallel --without-mpi install -j16
    	    
    	    cd ../openssl
    	    j6e_build_env_prepared
           ./config 
           ./Configure linux-aarch64 shared --prefix=${release_path}/openssl
           # remove -m64 dependence
           sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
           sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
           make -j4
           make install
           
           
           cd ../libevent
    	    ./autogen.sh -ivf
    	   export CFLAGS="-I/apollo/src/output/openssl/include"
           export LDFLAGS="-L/apollo/src/output/openssl/lib"

    	  ./configure --prefix=${release_path}/libevent --enable-shared --enable-static=no --with-pic --host=aarch64-none-linux-gnu --with-openssl
    	   make -j4
    	   make install 

           cd ../thrift
           sudo apt-get update
           sudo apt-get install -y bison flex byacc build-essential
            export LD_LIBRARY_PATH=${release_path}/openssl/lib64:$LD_LIBRARY_PATH
    	    ./bootstrap.sh
    	    # ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=aarch64-none-linux-gnu
    	    ./configure --prefix=${release_path}/${repository} --with-openssl=${release_path}/openssl --with-libevent=${release_path}/libevent --with-boost=${release_path}/boost --with-cpp=yes --with-nodejs=no --with-python=no --with-py3=no  --enable-tests=no --enable-shared --enable-static=no --with-pi --host=aarch64-none-linux-gnu
    	  
    	 elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake 
          
         elif [ ${repository} = "uuid" ]; then
             j6e_build_env_prepared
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
            ./configure --prefix=${release_path}/${repository} --host=aarch64-none-linux-gnu --enable-shared=yes --build x86_64-linux-gnu
            
         elif [ ${repository} = "json" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DJSON_BuildTests=OFF -DJSON_MultipleHeaders=ON
            
        elif [[ ${repository_name} == "aws-sdk-cpp" ]]; then
             j6e_build_env_prepared
             cd ../zlib
             cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/zlib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
             make -j8
             make install
             
            cd ../../openssl
             ./config 
             ./Configure linux-aarch64 shared --prefix=${release_path}/openssl
           # remove -m64 dependence
            sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
            sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
            make -j16
            make install
           
            cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl=${release_path}/openssl --with-pic --enable-shared --host=aarch64-none-linux-gnu --with-http
            make -j8
            make install
           
            cd ../aws-sdk-cpp
            cd $(mkdir build && echo build)
            cmake .. -DBUILD_ONLY="core;s3;kms;s3-encryption" -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_PREFIX_PATH=${release_path} -DENABLE_TESTING=OFF -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DCURL_INCLUDE_DIR=${release_path}/curl/include -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib/libcrypto.so -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib/libssl.so  -Dcrypto_SHARED_LIBRARY=${release_path}/openssl/lib/libcrypto.so -Dcrypto_INCLUDE_DIR=${release_path}/openssl/include -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           #-DCMAKE_IGNORE_PATH=/apollo/3rdparty/source/8620/sdk/sysroots/aarch64-oe-linux/usr/lib
       
       elif [ ${repository} = "jemalloc" ]; then
              ./autogen.sh 
               j6e_build_env_prepared
              #./configure --prefix=${release_path}/${repository} --with-pic --host=aarch64-none-linux-gnu --disable-static --enable-shared --enable-cxx --enable-prof --disable-prof-libgcc --disable-prof-gcc
              ./configure --prefix=${release_path}/${repository} --with-pic --host=aarch64-none-linux-gnu --disable-static --enable-shared --enable-cxx --enable-prof --enable-stats --with-lg-page=16
       
       elif [ ${repository} = "sophus" ]; then
           cd ../eigen
           cd $(mkdir build && echo build)
           echo "eigen build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           make -j4
           make install
           
           cd ../../fmt
           cd $(mkdir BUILD && echo BUILD)
           echo "fmt build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/fmt -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake
           make -j4
           make install
           
           cd ../../sophus
           cd $(mkdir BUILD && echo BUILD)
           echo "sophus build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-horizon.cmake -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -Dfmt_DIR=${release_path}/fmt/lib/cmake/fmt -DBUILD_SOPHUS_TESTS=OFF
          
        else
           echo "test"
      fi
      
      make -j4
      make install $ARGUMENTS_INSTALL
      # lib_build_env_free ${repository}

     echo "----------------build: $repository finished -----------------"
}

function sa8620_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
        ARGUMENTS_INSTALL=""
        echo "----------------begin to build: $repository -------- --------"

        release_path=${rootPath}/src/output
        rm -rf ${release_path}/${repository}
        
        cd ${rootPath}/src/${repository}
        
        
        if [ ${repository} = "apriltag" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
            
        elif [ ${repository} = "boost" ]; then
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/sdk\/sysroots\/x86_64-oesdk-linux\/usr\/bin\/aarch64-oe-linux\/aarch64-oe-linux-gcc -fstack-protector-strong -pie -fPIE -D_FORTIFY_SOURCE=2 -Wa,--noexecstack -Wformat -Wformat-security -Werror=format-security --sysroot=\/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            sed -i 's/using python : 3.10 : "\/usr"/using python  : 3.10 : \/apollo\/src\/sdk\/sysroot\/aarch64-oe-linu\/usr\/bin\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/include\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/lib\/python3.10 /g' project-config.jam
            
           echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            
            sa8620_build_env_prepared boost
           ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared variant=release threading=multi --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context install -j16
        elif [ ${repository} = "cereal" ]; then
            sa8620_build_env_prepared cereal         
            cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"  -DBUILD_TESTS=OFF -DSKIP_PERFORMANCE_COMPARISON=ON
         elif [ ${repository} = "eigen" ]; then
           cd $(mkdir build && echo build)
           # sudo apt-get update
           # sudo apt-get install libsuitesparse-dev libsuperlu-dev -y
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"

         elif [ ${repository} = "gflags" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
       
        elif [ ${repository} = "gtsam" ]; then
             cd ../boost
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/sdk\/sysroots\/x86_64-oesdk-linux\/usr\/bin\/aarch64-oe-linux\/aarch64-oe-linux-gcc -fstack-protector-strong -pie -fPIE -D_FORTIFY_SOURCE=2 -Wa,--noexecstack -Wformat -Wformat-security -Werror=format-security --sysroot=\/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            sed -i 's/using python : 3.10 : "\/usr"/using python  : 3.10 : \/apollo\/src\/sdk\/sysroot\/aarch64-oe-linu\/usr\/bin\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/include\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/lib\/python3.10 /g' project-config.jam
            
           echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            
            sa8620_build_env_prepared boost
           ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared variant=release threading=multi --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context install -j16
            
            cd ../gtsam
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGTSAM_WITH_TBB=OFF -DBOOST_ROOT=${release_path}/boost -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_NO_SYSTEM_PATHS=ON -DBoost_NO_BOOST_CMAKE=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DBoost_NO_SYSTEM_PATHS=ON -DCMAKE_CXX_FLAGS="-march=armv8-a" -DGTSAM_BUILD_WITH_MARCH_NATIVE=OFF

        elif [ ${repository} = "glog" ]; then
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"

           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"

	 elif [ ${repository} = "ceres-solver" ]; then
	   sa8620_build_env_prepared ceres-solver
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/glog -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           make -j4
           make install
           cd ../../eigen
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           make -j4
           make install

           cd ../../ceres-solver
           cd $(mkdir build && echo build)
           # export CMAKE_PREFIX_PATH=${release_path}/eigen/share/eigen3/cmake:$CMAKE_PREFIX_PATH
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags -DGFLAGS_INCLUDE_DIR=${release_path}/gflags/include -Dglog_DIR=${release_path}/glog/lib/cmake/glog -DGFLAGS_LIBRARY=${release_path}/gflags/lib -DGLOG_INCLUDE_DIR=${release_path}/glog/include -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake -DCMAKE_FIND_ROOT_PATH=/apollo/src -DGLOG_LIBRARY=${release_path}/glog/lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
         elif [ ${repository} = "openssl" ]; then
           sa8620_build_env_prepared openssl
           
           /usr/bin/perl ./Configure linux-aarch64 shared --prefix=${release_path}/${repository} -s --cross-compile-prefix=${rootPath}/src/sdk/sysroots/x86_64-oesdk-linux/usr/bin/aarch64-oe-linux/ 
           # remove -m64 dependence
           # sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
           # sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
        
        elif [ ${repository} = "curl" ]; then
           sa8620_build_env_prepared openssl
           pwd
           cd ../openssl
           /usr/bin/perl ./Configure linux-aarch64 shared --prefix=${release_path}/openssl -s --cross-compile-prefix=${rootPath}/src/sdk/sysroots/x86_64-oesdk-linux/usr/bin/aarch64-oe-linux/
           make -j8
           make install
           
           sa8620_build_env_prepared curl
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/${repository} --with-ssl=${release_path}/openssl --with-pic --enable-shared --enable-static=no --host=$TARGET --enable-http --with-https LDFLAGS="-Wl,--strip-all"
           # not stable with download github 
           #error
       elif [ ${repository} = "ethzasl_apriltag2" ]; then
            sudo apt-get update
            
            sudo apt-get install ros-noetic-catkin-simple python3-empy python3-nose ros-noetic-cmake-modules -y
            pip install empy
            # pip3.10 install --upgrade pip
            pip install catkin-pkg
            sudo apt-get install lsb-release python3-lsb -y
            sudo ln -s /usr/bin/python3 /usr/bin/python
            # dpkg -L python3-empty
            cd ../catkin-0.8.9
            cd $(mkdir BUILD && echo BUILD)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/catkin -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCATKIN_ENABLE_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
            make -j4
            make install
            cd ../../output/catkin
            source setup.bash
               
            cd ../../catkin_simple-0.1.1
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/catkin_simple -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -Dcatkin_DIR=${release_path}/catkin/share/catkin/cmake/catkinConfig.cmake -DCATKIN_ENABLE_TESTING=OFF
            make -j4
            make install
            cd ../../output/catkin_simple
            env.sh
            
            cd ../../cmake_modules-0.5.0
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/cmake_modules -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DCATKIN_ENABLE_TESTING=OFF
            make -j4
            make install
            cd ../../output/cmake_modules
            env.sh
            
            cd ../../eigen_catkin-master
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen_catkin -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DCATKIN_ENABLE_TESTING=OFF -Dcatkin_simple_DIR=${release_path}/catkin_simple/share/catkin_simple/cmake -Wno-dev
            make -j4
            make install
            # cd ../../output/cmake_modules
            # env.sh
            
            cd ../../opencv3_catkin-master
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/opencv3_catkin -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DCATKIN_ENABLE_TESTING=OFF -Dcatkin_simple_DIR=${release_path}/catkin_simple/share/catkin_simple/cmake
            make -j4
            make install
            
            cd ../../ethzasl_apriltag2
            cd $(mkdir build && echo build)
            pwd
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCATKIN_ENABLE_TESTING=OFF -Dcatkin_simple_DIR=${release_path}/catkin_simple/share/catkin_simple/cmake -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -Dcmake_modules_DIR=${release_path}/cmake_modules/share/cmake_modules/cmake -Deigen_catkin_DIR=${release_path}/eigen_catkin/share/eigen_catkin/cmake -Dopencv3_catkin_DIR=${release_path}/opencv3_catkin/share/opencv3_catkin/cmake
            #error
       elif [ ${repository} = "FFmpeg" ]; then
           #sa8620_build_env_prepared FFmpeg
           #cd ../x264-snapshot-20180730-2245-stable
           #sed -i 's/%.o: %.S/%.o: %.s/g' Makefile
           #./configure --enable-shared --disable-static --prefix=${release_path}/x264 --host=$TARGET  --enable-strip
           #make -j4
           #make install
           sa8620_build_env_prepared x264
             cd ../x264
             export AS=$CC
            ./configure --prefix=${release_path}/x264 --enable-pic --enable-shared --host=$TARGET           
             make -j4
             make install
           cd ../FFmpeg
           sed -i 's/x264_bit_depth/X264_BIT_DEPTH/g' ./libavcodec/libx264.c
           ./configure --disable-static --enable-shared --prefix=${release_path}/${repository}  --enable-libx264 --enable-gpl --extra-cflags='-I/apollo/src/output/x264/include -I/apollo/src/sdk/sysroots/aarch64-oe-linux/usr/include -march=armv8-a ' --sysroot=/apollo/src/sdk/sysroots/aarch64-oe-linux  --extra-ldflags='-L/apollo/src/output/x264/lib -lpthread -lm -Wl,-z,now' --enable-cross-compile --arch=aarch64 --target-os=linux --cross-prefix=aarch64-oe-linux- --disable-programs --enable-pic
           
       elif [ ${repository} = "gtest" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           
       elif [ ${repository} = "jsoncpp" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DJSONCPP_WITH_TESTS=OFF
       
       elif [ ${repository} = "libyuv" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           
        elif [ ${repository} = "libzmq" ]; then
            sa8620_build_env_prepared libzmq
           ./autogen.sh -fi
           ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --disable-Werror
           
       elif [ ${repository} = "log4cplus" ]; then
           
           mv ${rootPath}/src/catch/* ./catch
           mv ${rootPath}/src/threadpool/* ./threadpool
           
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake
        elif [ ${repository} = "lz4" ]; then
            sa8620_build_env_prepared lz4
            ARGUMENTS_INSTALL="PREFIX=${release_path}/${repository}"
        
        elif [ ${repository} = "zlib" ]; then
            sa8620_build_env_prepared zlib
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
             
         elif [ ${repository} = "mozjpeg" ]; then
            sa8620_build_env_prepared mozjpeg
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DENABLE_STATIC=False
         
          elif [ ${repository} = "fastrtps" ]; then
             sa8620_build_env_prepared fastrtps
             cd Fast-DDS
             #sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/include/fastrtps/rtps/exceptions/Exception.h
             # sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/src/cpp/rtps/exceptions/Exception.cpp
             pwd
             cd $(mkdir build && echo build)
             cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -Wno-dev -DTHIRDPARTY=ON -DCMAKE_CXX_STANDARD=11 -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
             make -j4
             make install
             cd ../thirdparty/fastcdr
             cd $(mkdir build && echo build)
             cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/fastcdr -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
             
            
         elif [ ${repository} = "nanopb" ]; then
            sa8620_build_env_prepared nanopb
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
         
         elif [ ${repository} = "osqp" ]; then
            sa8620_build_env_prepared osqp
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
          
         elif [ ${repository} = "protobuf" ]; then
             sa8620_build_env_prepared protobuf
             ./autogen.sh
             ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET 
         elif [ ${repository} = "qpOASES" ]; then
             sa8620_build_env_prepared qpOASES
             cd $(mkdir build && echo build)
             export CFLAGS="-fPIC"
             export CXXFLAGS="-fPIC"
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
         elif [ ${repository} = "sqlite" ]; then
             sa8620_build_env_prepared sqlite
             cd ../tcl8.6.0/unix
             export tcl_cv_strtod_buggy=1
             export ac_cv_func_strtod=yes

             ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --host=$TARGET --disable-symbols CFLAGS="-fPIC" 
             make -j4 
             make install
             cd ../../sqlite
            ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=$TARGET  --with-tcl=${release_path}/tcl/lib
            
          elif [ ${repository} = "vsomeip" ]; then
            cd ../boost
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/sdk\/sysroots\/x86_64-oesdk-linux\/usr\/bin\/aarch64-oe-linux\/aarch64-oe-linux-gcc -fstack-protector-strong -pie -fPIE -D_FORTIFY_SOURCE=2 -Wa,--noexecstack -Wformat -Wformat-security -Werror=format-security --sysroot=\/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            sed -i 's/using python : 3.10 : "\/usr"/using python  : 3.10 : \/apollo\/src\/sdk\/sysroot\/aarch64-oe-linu\/usr\/bin\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/include\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/lib\/python3.10 /g' project-config.jam
            
           echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            
            sa8620_build_env_prepared boost
           ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared variant=release threading=multi --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context install -j16
            
            cd ../gtest
            cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gtest -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           
           make -j4
           make install
            
            cd ../../vsomeip
            cd $(mkdir build && echo build)
            
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"  -DCMAKE_CXX_FLAGS="-Wno-stringop-overflow" -DGTEST_ROOT=${rootPath}/src/gtest -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DBoost_SYSTEM_LIBRARY=${release_path}/boost/lib/libboost_system.so -DBoost_THREAD_LIBRARY=${release_path}/boost/lib/libboost_thread.so -DBoost_FILESYSTEM_LIBRARY=${release_path}/boost/lib/libboost_filesystem.so
            
            #-DCMAKE_CXX_FLAGS="-Wno-error=stringop-overflow"
            
         elif [ ${repository} = "x264" ]; then
             sa8620_build_env_prepared x264
             export AS=$CC
            ./configure --prefix=${release_path}/${repository} --enable-pic --enable-shared --host=$TARGET 
            
            
         elif [ ${repository} = "x265" ]; then
            sa8620_build_env_prepared x265
            cd source
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev -DENABLE_STATIC=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DENABLE_ASSEMBLY=ON -DENABLE_PIC=ON -DCROSS_COMPILE_ARM=ON
            
                        
          elif [ ${repository} = "yaml-cpp" ]; then
            sa8620_build_env_prepared yaml-cpp
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
               
         elif [ ${repository} = "abseil-cpp" ]; then
             sa8620_build_env_prepared abseil-cpp
             cd $(mkdir build && echo build)
             sed -i '43i#include <limits>' ../absl/synchronization/internal/graphcycles.cc 
             sed -i '44i#include <cstdint>' ../absl/synchronization/internal/graphcycles.cc
             sed -i 's/size_t stack_size = (std::max(SIGSTKSZ, 65536) + page_mask) & ~page_mask;/size_t stack_size = (std::max(static_cast<int>(SIGSTKSZ), 65536) + page_mask) \& ~page_mask;/g' ../absl/debugging/failure_signal_handler.cc
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=False -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DCMAKE_CXX_STANDARD=11 -DCMAKE_CXX_STANDARD_REQUIRED=ON
             
          elif [ ${repository} = "adolc" ]; then
    	    cd ../ColPack
    	    sa8620_build_env_prepared adolc
    	    autoreconf -vif
           ./configure --prefix=${release_path}/${repository} --enable-shared=yes --host=$TARGET
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --with-colpack=${release_path}/ColPack --enable-shared=yes --with-pic --host=$TARGET --enable-sparse
          
          elif [ ${repository} = "benchmark" ]; then
            sa8620_build_env_prepared benchmark
            cd $(mkdir build && echo build)
            sed -i '5i#include <limits>' /apollo/src/benchmark/src/benchmark_register.h

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
          
          elif [ ${repository} = "civetweb" ]; then
            sa8620_build_env_prepared civetweb
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DCIVETWEB_ENABLE_CXX=ON -DCIVETWEB_ENABLE_WEBSOCKETS=ON
            
          elif [ ${repository} = "CLI11" ]; then
            sa8620_build_env_prepared CLI11
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
            
          elif [ ${repository} = "fastcdr" ]; then
             sa8620_build_env_prepared fastcdr
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
         elif [ ${repository} = "fmt" ]; then
             sa8620_build_env_prepared fmt
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
         elif [ ${repository} = "gperftools" ]; then
    	    
    	    ./autogen.sh
    	    sa8620_build_env_prepared gperftools
    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET
    	  
    	  elif [ ${repository} = "libevent" ]; then
    	  
    	    cd ../openssl
    	    sa8620_build_env_prepared openssl
           /usr/bin/perl ./Configure linux-aarch64 shared --prefix=${release_path}/openssl -s --cross-compile-prefix=${rootPath}/src/sdk/sysroots/x86_64-oesdk-linux/usr/bin/aarch64-oe-linux/ 
           # remove -m64 dependence
           #sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
           #sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
           make -j4
           make install       
    	    
    	    cd ../libevent
    	    ./autogen.sh -ivf
    	    sa8620_build_env_prepared libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"

    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic --host=$TARGET --with-openssl
    	    
         elif [ ${repository} = "ncurses" ]; then
    	    
    	    sa8620_build_env_prepared ncurses
    	    ./configure --prefix=${release_path}/${repository} --with-shared --with-pic --host=$TARGET --disable-stripping
    	    
    	
    	 elif [ ${repository} = "thrift" ]; then
    	    
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --show-libraries
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            sed -i 's/using gcc/using gcc : aarch64 : \/apollo\/src\/sdk\/sysroots\/x86_64-oesdk-linux\/usr\/bin\/aarch64-oe-linux\/aarch64-oe-linux-gcc -fstack-protector-strong -pie -fPIE -D_FORTIFY_SOURCE=2 -Wa,--noexecstack -Wformat -Wformat-security -Werror=format-security --sysroot=\/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux  : <abi>aapcs <address-model>64 <binary-format>elf <threading>multi /g' project-config.jam
            
            sed -i 's/using python : 3.10 : "\/usr"/using python  : 3.10 : \/apollo\/src\/sdk\/sysroot\/aarch64-oe-linu\/usr\/bin\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/include\/python3.10 : \/apollo\/src\/sdk\/sysroots\/aarch64-oe-linux\/usr\/lib\/python3.10 /g' project-config.jam
            
           echo "alias asm_sources : "asm/make_arm64_aapcs_elf_gas.S" ;" >> ./libs/context/build/Jamfile.v2
            
            sa8620_build_env_prepared boost
           ./b2 toolset=gcc-aarch64 target-os=linux architecture=arm address-model=64 link=shared variant=release threading=multi --without-graph_parallel --without-mpi --without-coroutine --without-fiber --without-context install -j16
    	    
    	    cd ../openssl
    	   sa8620_build_env_prepared openssl
           /usr/bin/perl ./Configure linux-aarch64 shared --prefix=${release_path}/openssl -s --cross-compile-prefix=${rootPath}/src/sdk/sysroots/x86_64-oesdk-linux/usr/bin/aarch64-oe-linux/ 
           make -j4
           make install
           
            cd ../libevent
    	    ./autogen.sh -ivf
    	    sa8620_build_env_prepared libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
            export LDFLAGS="-L/apollo/src/output/openssl/lib"

    	    ./configure --prefix=${release_path}/libevent --enable-shared --enable-static=no --with-pic --host=$TARGET --with-openssl
    	     make -j4
    	     make install 

           cd ../thrift
           sudo apt-get update
           sudo apt-get install -y bison flex byacc build-essential
    	    ./bootstrap.sh
    	    # ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=aarch64-none-linux-gnu
    	    ./configure --prefix=${release_path}/${repository} --with-openssl=${release_path}/openssl --with-libevent=${release_path}/libevent --with-boost=${release_path}/boost --with-cpp=yes --with-nodejs=no --with-python=no --with-py3=no  --enable-tests=no --enable-shared --enable-static=no --with-pi --host=$TARGET
    	  
    	 elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)
            sa8620_build_env_prepared tinyxml2
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
          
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
             sa8620_build_env_prepared uuid
             export CFLAGS='-Wno-implicit-function-declaration'
            ./configure --prefix=${release_path}/${repository} --host=$TARGET --enable-shared=yes --build x86_64-linux-gnu --with-pic
            autoreconf -ivf
         elif [ ${repository} = "json" ]; then
            cd $(mkdir build && echo build)
            sa8620_build_env_prepared json
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DJSON_BuildTests=OFF -DJSON_MultipleHeaders=ON
          
        elif [ ${repository} = "proj" ]; then
      
           echo "dependence build openssl..."
    	    cd ../openssl
    	   sa8620_build_env_prepared openssl
           /usr/bin/perl ./Configure linux-aarch64 shared --prefix=${release_path}/openssl -s --cross-compile-prefix=${rootPath}/src/sdk/sysroots/x86_64-oesdk-linux/usr/bin/aarch64-oe-linux/ 
           make -j4
           make install
           
           cd ../curl
           sa8620_build_env_prepared curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl=${release_path}/openssl --with-pic --enable-shared --enable-static=no --host=$TARGET --enable-http --with-https LDFLAGS="-Wl,--strip-all"
           make -j16
           make install
          
           echo "dependence build sqlite..."
             sa8620_build_env_prepared sqlite
             cd ../tcl8.6.0/unix
             export tcl_cv_strtod_buggy=1
             export ac_cv_func_strtod=yes

             ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --host=$TARGET --disable-symbols CFLAGS="-fPIC" 
             make -j16
             make install
             cd ../../sqlite
            ./configure --prefix=${release_path}/sqlite --enable-shared --with-pic --host=$TARGET  --with-tcl=${release_path}/tcl/lib
            make -j16
            make install
                  
           echo "dependence build libtiff..."
            cd ../libtiff
            cd $(mkdir BUILD && echo BUILD)
            sa8620_build_env_prepared libtiff
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libtiff -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"

           make -j4
           make install

           echo "building PROJ...."
           sa8620_build_env_prepared proj
           cd ../../proj
           cd $(mkdir build && echo build)
          cmake .. -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DEXE_SQLITE3=${release_path}/sqlite/bin/sqlite3 -DSQLITE3_INCLUDE_DIR=${release_path}/sqlite/include -DSQLITE3_LIBRARY=${release_path}/sqlite/lib/libsqlite3.so -DCURL_INCLUDE_DIR=${release_path}/curl/include -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DTIFF_INCLUDE_DIR=${release_path}/libtiff/include -DTIFF_LIBRARY_RELEASE=${release_path}/libtiff/lib/libtiff.so -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DAPPLE=False -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
          
          elif [ ${repository} = "jemalloc" ]; then
              ./autogen.sh 
               sa8620_build_env_prepared jemalloc
             # ./configure --prefix=${release_path}/${repository} --with-pic --host=$TARGET --disable-static --enable-shared --enable-cxx --enable-prof --disable-prof-libgcc --disable-prof-gcc
             ./configure --prefix=${release_path}/${repository} --with-pic --host=$TARGET --disable-static --enable-shared --enable-cxx --enable-prof --enable-stats
         
         elif [ ${repository} = "sophus" ]; then
           cd ../eigen
           cd $(mkdir build && echo build)
           echo "eigen build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           make -j4
           make install
           
           cd ../../fmt
           cd $(mkdir BUILD && echo BUILD)
           echo "fmt build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/fmt -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s"
           make -j4
           make install
           
           cd ../../sophus
           cd $(mkdir BUILD && echo BUILD)
           echo "sophus build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/toolchain-sa8620.cmake -DCMAKE_C_FLAGS_RELEASE="-s" -DCMAKE_CXX_FLAGS_RELEASE="-s" -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -Dfmt_DIR=${release_path}/fmt/lib/cmake/fmt
          
        else
           echo "test"
        fi
        
        make -j4
        make install $ARGUMENTS_INSTALL
        
        echo "----------------build: $repository finished -----------------"
 }

function linux_platform_build(){
        local repository=$1
        echo "----------------begin to build: $repository -------- --------"
        
        ARGUMENTS_INSTALL=""

       release_path=${rootPath}/src/output
       rm -rf ${release_path}/${repository}
        
       cd ${rootPath}/src/${repository}
        
        
        # linux build command
       if [ ${repository} = "apriltag" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON 
       elif [ ${repository} = "boost" ]; then
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            ./b2 link=shared threading=multi variant=release --without-coroutine --without-fiber --without-context install -j16
       elif [ ${repository} = "cereal" ]; then
           cd $(mkdir build && echo build)
           sudo apt-get update
           sudo apt-get install gcc-multilib g++-multilib doxygen -y
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository}
       elif [ ${repository} = "eigen" ]; then
           cd $(mkdir build && echo build)
           sudo apt-get update
           sudo apt-get install libsuitesparse-dev libsuperlu-dev -y
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev
       elif [ ${repository} = "glog" ]; then
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags
       elif [ ${repository} = "gflags" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
       elif [ ${repository} = "ceres-solver" ]; then
           cd ../gflags
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/gflags -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
           make -j4
           make install
           echo "building glog...."
           cd ../../glog
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/glog -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dgflags_DIR=${release_path}/gflags/lib/cmake/gflags
           make -j4
           make install
           cd ../../eigen
           cd $(mkdir build && echo build)
           # sudo apt-get update
           # sudo apt-get install libsuitesparse-dev libsuperlu-dev -y
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev
           make -j4
           make install
           
           cd ../../ceres-solver
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Dglog_DIR=${release_path}/glog/lib/cmake/glog -DGLOG_INCLUDE_DIR=${release_path}/glog/include -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake/Eigen3Config.cmake -DGLOG_LIBRARY=${release_path}/glog/lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
           
       elif [ ${repository} = "openssl" ]; then
           ./config 
           ./Configure shared --prefix=${release_path}/${repository}
          
       elif [ ${repository} = "curl" ]; then
       
           cd ../openssl
           ./config 
           ./Configure shared --prefix=${release_path}/openssl
           make -j8
           make install
           
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/${repository} --with-ssl=${release_path}/openssl --with-pic --enable-shared --enable-static=no
       elif [ ${repository} = "FFmpeg" ]; then
       
           cd ../x264-snapshot-20180730-2245-stable
           ./configure --enable-shared --disable-static --prefix=${release_path}/${repository}
           make -j4
           make install
           
           cd ../FFmpeg
           ./configure --disable-static --enable-shared --prefix=${release_path}/${repository} --enable-libx264 --enable-gpl --extra-cflags="-I${rootPath}/src/x264-snapshot-20180730-2245-stable" --extra-ldflags="-L${rootPath}/src/x264-snapshot-20180730-2245-stable" --enable-small --extra-libs="-lpthread -lm"
           
        elif [ ${repository} = "gtest" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
        
        elif [ ${repository} = "jsoncpp" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON 
        
        elif [ ${repository} = "libyuv" ]; then
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
           
        elif [ ${repository} = "qpOASES" ]; then
           cd $(mkdir build && echo build)
           export CFLAGS="-fPIC"
           export CXXFLAGS="-fPIC"
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
        elif [ ${repository} = "libzmq" ]; then
           ./autogen.sh -fi
           ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic
        
        elif [ ${repository} = "log4cplus" ]; then
           
           mv ${rootPath}/src/catch/* ./catch
           mv ${rootPath}/src/threadpool/* ./threadpool
           
           cd $(mkdir build && echo build)
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
        
        elif [ ${repository} = "lz4" ]; then
            
            ARGUMENTS_INSTALL="PREFIX=${release_path}/${repository}"
           
        elif [ ${repository} = "mozjpeg" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
         elif [ ${repository} = "nanopb" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
        elif [ ${repository} = "opencv" ]; then
    	    cd $(mkdir build && echo build)
    	    cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DOPENCV_EXTRA_MODULES_PATH=${release_path}/src/opencv_contrib/opencv_contrib/modules -DBUILD_SHARED_LIBS=ON -DBUILD_ANDROID_PROJECTS=OFF -DENABLE_CXX11=ON -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DOPENCV_GENERATE_PKGCONFIG=ON -DBUILD_opencv_python3=OFF
    	    
    	    # need copy ippicv_2019_lnx_intel64_general_20180723.tgz & v0.1.1d.zip to build/3rdparty directory or change to local 
    	 elif [ ${repository} = "osqp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
         elif [ ${repository} = "sqlite" ]; then
            ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic
         elif [ ${repository} = "vsomeip" ]; then
            cd ../boost
            sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            ./b2 link=shared threading=multi variant=release install -j16
            
            cd ../vsomeip
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost -DGTEST_ROOT=${rootPath}/src/gtest
            
         elif [ ${repository} = "x264" ]; then
            ./configure --prefix=${release_path}/${repository} --enable-pic --enable-shared
            
         elif [ ${repository} = "x265" ]; then
            cd source
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev -DENABLE_STATIC=OFF
            
          elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON  -DBUILD_SHARED_LIBS=ON -DYAML_CPP_BUILD_TESTS=OFF
          
          elif [ ${repository} = "zlib" ]; then
             ./configure --prefix=${release_path}/${repository}
          
          elif [ ${repository} = "protobuf" ]; then
             ./autogen.sh
             ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic
          
          elif [ ${repository} = "abseil-cpp" ]; then
             cd $(mkdir build && echo build)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=False -DCMAKE_CXX_STANDARD=17 -DCMAKE_CXX_STANDARD_REQUIRED=ON
             
          elif [ ${repository} = "adolc" ]; then
    	    cd ../ColPack
    	    autoreconf -vif
           ./configure --prefix=${release_path}/${repository} --enable-shared=yes
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --with-colpack=${release_path}/ColPack --enable-shared=yes --with-pic
          
          elif [ ${repository} = "benchmark" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest
          
          elif [ ${repository} = "civetweb" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF -DCIVETWEB_ENABLE_CXX=ON -DCIVETWEB_ENABLE_WEBSOCKETS=ON
            
          elif [ ${repository} = "CLI11" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
            
          elif [ ${repository} = "Fast-CDR" ]; then
             cd $(mkdir BUILD && echo BUILD)
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
             
          elif [ ${repository} = "Fast-RTPS" ]; then
	     #cd ../Fast-CDR
             # cd $(mkdir BUILD && echo BUILD)
             # cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/Fast-CDR -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
             # make -j4
             # make install

	     # cd ../../Fast-RTPS
            cd $(mkdir build_source111 && echo build_source111)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DTHIRDPARTY=ON -DCMAKE_CXX_STANDARD=11
          
          elif [ ${repository} = "thrift" ]; then
             cd ../boost
             sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            ./b2 link=shared threading=multi variant=release install -j16
    	    
    	    cd ../openssl
            ./config 
            ./Configure shared --prefix=${release_path}/openssl
            make -j4
            make install
           
           
           cd ../libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
          export LDFLAGS="-L/apollo/src/output/openssl/lib64"
          export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib64:$LD_LIBRARY_PATH
            ## sed -i '/#include <signal.h>/a #ifndef SA_RESTART\n#define SA_RESTART 0x10000000\n#endif' signal.c
            
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libevent -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib64 -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib64
    	   make -j4
    	   make install 

           cd ../../thrift
           sudo apt-get update
           sudo apt-get install -y bison flex byacc build-essential
           
           export LD_LIBRARY_PATH=${release_path}/openssl/lib64:$LD_LIBRARY_PATH

    	    ./bootstrap.sh
    	    # ./configure --prefix=${release_path}/${repository} --enable-shared --with-pic --host=aarch64-none-linux-gnu
    	    ./configure --prefix=${release_path}/${repository} --with-openssl=${release_path}/openssl --with-libevent=${release_path}/libevent --with-boost=${release_path}/boost --with-cpp=yes --with-nodejs=no --with-python=no --with-py3=no  --enable-tests=no --enable-shared --enable-static=no --with-pi
         elif [ ${repository} = "json" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DJSON_BuildTests=OFF -DJSON_MultipleHeaders=ON
            
         elif [[ ${repository_name} == "aws-sdk-cpp" ]]; then
             cd ../zlib
             ./configure --prefix=${release_path}/zlib
             make -j8
             make install
             
             cd ../openssl
            ./config 
            ./Configure shared --prefix=${release_path}/openssl
            make -j16
            make install
           
            cd ../curl
            ./buildconf -fi 
            ./configure --prefix=${release_path}/curl --with-openssl=${release_path}/openssl --with-pic --enable-shared --enable-static=no --enable-http
            make -j8
            make install
           
            cd ../aws-sdk-cpp
            cd $(mkdir build && echo build)
            cmake .. -DBUILD_ONLY="core;s3;kms;s3-encryption" -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_PREFIX_PATH=${release_path} -DENABLE_TESTING=OFF -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DCURL_INCLUDE_DIR=${release_path}/curl/include -DZLIB_LIBRARY=${release_path}/zlib/lib/libz.so -DZLIB_INCLUDE_DIR=${release_path}/zlib/include -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib64/libcrypto.so -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib64/libssl.so  -Dcrypto_SHARED_LIBRARY=${release_path}/openssl/lib64/libcrypto.so -Dcrypto_INCLUDE_DIR=${release_path}/openssl/include
           #-DCMAKE_IGNORE_PATH=/apollo/3rdparty/source/8620/sdk/sysroots/aarch64-oe-linux/usr/lib
         #manual
    	elif [ ${repository} = "gtsam" ]; then
    	     cd ../boost
              sed -i '31s/.*/#include <boost\/serialization\/library_version_type.hpp>/' ./boost/serialization/list.hpp
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            ./b2 link=shared threading=multi variant=release --without-coroutine --without-fiber --without-context install -j16
            
            cd ../eigen
            cd $(mkdir build && echo build)
           # sudo apt-get update
           # sudo apt-get install libsuitesparse-dev libsuperlu-dev -y
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Wno-dev
           make -j4
           make install
            
            
            cd ../../gtsam
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGTSAM_WITH_TBB=OFF -DBOOST_ROOT=${release_path}/boost -DBoost_INCLUDE_DIR=${release_path}/boost/include -DBoost_LIBRARY_DIR=${release_path}/boost/lib -DGTSAM_BUILD_EXAMPLES_ALWAYS=OFF -DGTSAM_BUILD_TESTS=OFF -DGTSAM_USE_SYSTEM_EIGEN=ON -DGTSAM_BUILD_WITH_MARCH_NATIVE=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -DBoost_NO_SYSTEM_PATHS=ON -DBoost_NO_BOOST_CMAKE=ON 
           
          elif [ ${repository} = "jemalloc" ]; then
              ./autogen.sh 
              ./configure --prefix=${release_path}/${repository} --disable-static --enable-shared --enable-cxx --enable-prof --disable-prof-libgcc --disable-prof-gcc --enable-log
              
         elif [ ${repository} = "libuv" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON
        
         elif [ ${repository} = "sophus" ]; then
           cd ../eigen
           cd $(mkdir build && echo build)
           echo "eigen build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON 
           make -j4
           make install
           
           cd ../../fmt
           cd $(mkdir BUILD && echo BUILD)
           echo "fmt build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/fmt -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON 
           make -j4
           make install
           
           cd ../../sophus
           cd $(mkdir BUILD && echo BUILD)
           echo "sophus build...."
           pwd
           cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DEIGEN3_INCLUDE_DIR=${release_path}/eigen/include/eigen3 -Dfmt_DIR=${release_path}/fmt/lib/cmake/fmt
           
           elif [ ${repository} = "fmt" ]; then
               cd $(mkdir BUILD && echo BUILD)
               echo "fmt build...."
               pwd
               cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON 
          
        elif [ ${repository} = "fastrtps" ]; then
            cd Fast-DDS
             #sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/include/fastrtps/rtps/exceptions/Exception.h
             # sed -i 's/minor(/minor_code(/g' /apollo/src/fastrtps/Fast-DDS/src/cpp/rtps/exceptions/Exception.cpp
            
            cd $(mkdir build && echo build)
            cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -Wno-dev -DTHIRDPARTY=ON -DCMAKE_CXX_STANDARD=11
            make -j4
            make install
            cd ../thirdparty/fastcdr
            cd $(mkdir build && echo build)
            cmake ..  -DCMAKE_INSTALL_PREFIX=${release_path}/fastcdr
        
        elif [ ${repository} = "qpOASES_e" ]; then
            cd releases/3.1.2
            rm -rf bin
            mkdir -p bin
            make  MAKE_STATIC_LIB=1 
           #note: .a file in releases/3.1.2/bin/libqpOASES_e.a
        
        elif [ ${repository} = "flann" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository}  -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -Wno-dev -DCMAKE_CXX_STANDARD=11 -DBUILD_C_BINDINGS=OFF
         
        elif [ ${repository} = "unzip" ]; then
            cp unix/Makefile ./
            make generic
        
         elif [ ${repository} = "libevent" ]; then
    	  
    	    cd ../openssl
           ./config 
           ./Configure shared --prefix=${release_path}/openssl
           # remove -m64 dependence
           sed -i 's/CNF_CFLAGS=-pthread -m64 -Wa,--noexecstack/CNF_CFLAGS=-pthread -Wa,--noexecstack/g' Makefile
           sed -i 's/CNF_CXXFLAGS=-std=c++11 -pthread -m64/CNF_CXXFLAGS=-std=c++11 -pthread/g' Makefile
           make -j4
           make install       
    	    
    	    cd ../libevent
    	    export CFLAGS="-I/apollo/src/output/openssl/include"
          export LDFLAGS="-L/apollo/src/output/openssl/lib64"
          export LD_LIBRARY_PATH=/apollo/src/output/openssl/lib64:$LD_LIBRARY_PATH
            ## sed -i '/#include <signal.h>/a #ifndef SA_RESTART\n#define SA_RESTART 0x10000000\n#endif' signal.c
            
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DEVENT__DISABLE_TESTS=ON -DEVENT__DISABLE_SAMPLES=ON -DOPENSSL_ROOT_DIR=${release_path}/openssl -DOPENSSL_CRYPTO_LIBRARY=${release_path}/openssl/lib64 -DOPENSSL_INCLUDE_DIR=${release_path}/openssl/include -DOPENSSL_SSL_LIBRARY=${release_path}/openssl/lib64
    	  
    	  elif [ ${repository} = "proj" ]; then
           echo "dependence build openssl..."
    	    cd ../openssl
    	    ./config 
          ./Configure shared --prefix=${release_path}/openssl
           make -j4
           make install
           
           cd ../curl
           ./buildconf -fi
           ./configure --prefix=${release_path}/curl --with-ssl=${release_path}/openssl --with-pic --enable-shared --enable-static=no --enable-http --with-https
           make -j16
           make install
          
           echo "dependence build sqlite..."
             cd ../tcl8.6.0/unix
             export tcl_cv_strtod_buggy=1
             export ac_cv_func_strtod=yes

             ./configure --prefix=${release_path}/tcl --enable-shared --with-pic --disable-symbols CFLAGS="-fPIC" 
             make -j16
             make install
             cd ../../sqlite
            ./configure --prefix=${release_path}/sqlite --enable-shared --with-pic --with-tcl=${release_path}/tcl/lib
            make -j16
            make install
                  
           echo "dependence build libtiff..."
            cd ../libtiff
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/libtiff -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON

           make -j4
           make install

           echo "building PROJ...."
           cd ../../proj
           cd $(mkdir build && echo build)
           export LD_LIBRARY_PATH=${release_path}/openssl/lib64:$LD_LIBRARY_PATH

          cmake .. -DEXE_SQLITE3=${release_path}/sqlite/bin/sqlite3 -DSQLITE3_INCLUDE_DIR=${release_path}/sqlite/include -DSQLITE3_LIBRARY=${release_path}/sqlite/lib/libsqlite3.so -DCURL_INCLUDE_DIR=${release_path}/curl/include -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DTIFF_INCLUDE_DIR=${release_path}/libtiff/include -DTIFF_LIBRARY_RELEASE=${release_path}/libtiff/lib/libtiff.so -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DAPPLE=False
          
        elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)

            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DYAML_BUILD_SHARED_LIBS=ON
         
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
            
             export CFLAGS='-Wno-implicit-function-declaration'
            ./configure --prefix=${release_path}/${repository} --enable-shared=yes --with-pic
            autoreconf -ivf
          
          elif [ ${repository} = "gperftools" ]; then
    	    ./autogen.sh
    	    ./configure --prefix=${release_path}/${repository} --enable-shared --enable-static=no --with-pic
    	    
    	    elif [ ${repository} = "ncurses" ]; then
    	    ./configure --prefix=${release_path}/${repository} --with-shared --with-pic --disable-stripping
      else
          echo "build command don't support, please build its locally."
       
       fi
      
      make -j4
      make install ${ARGUMENTS_INSTALL}

     echo "----------------build: $repository finished -----------------"
}

function qnx-8155_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
       
        cd ..
        ls
        
       build_command/qnx-8155-command.sh --lib $repository
       # release_path=${rootPath}/src/output
       # rm -rf ${release_path}/${repository}
        
       # cd ${rootPath}/src/${repository}
        
      
        
        echo "----------------build: $repository finished -----------------"
 }

function qnx-8255_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
       
        cd ..
        ls
        
        build_command/qnx-8255-command.sh --lib $repository        
        echo "----------------build: $repository finished -----------------"
 }

function qnx-horizon-j6b_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
       
        cd ..
        ls
        
        build_command/qnx-horizon_j6b-command.sh --lib $repository        
        echo "----------------build: $repository finished -----------------"
 }

function upload_cloud(){
    local repo_name=$1
    local package_name=$2
    /usr/bin/python3 ../../env_for_build/upload/upload_to_ni_volcano_cloud.py ./${package_name} "thirdparty_components/${repo_name}/${package_name}"
    
}

function package_rule()
{
    echo "----------------package checking...-----------------------" 
    
    local repo_name=$1
    
    rm -rf ./lib/cmake
    rm -rf ./lib64/cmake
    rm -rf ./lib/pkgconfig
    rm -rf ./lib64/pkgconfig
    
    if [ ${repo_name} == "FFmpeg" ]; then
        repo_name="ffmpeg"
    fi
    
    if [ ${repo_name} != "nanopb" ] && [ ${repo_name} != "qpOASES" ]; then
        rm -rf ./lib/*.a
        rm -rf ./lib64/*.a
    fi
    
    if [ ${repo_name} == "adolc" ]; then
        
        mv lib64/* ./lib/ && rmdir lib64
        rm -rf examples
    fi
    
    if [ ${repo_name} == "openssl" ]; then
        
        mv lib64 lib
        rm -rf examples
    fi
    
    rm -rf share
    
     if [ ${repo_name} == "json" ] \
         || [ ${repo_name} == "eigen" ] \
         || [ ${repo_name} == "gtsam" ] \
         || [ ${repo_name} == "abseil-cpp" ] \
         || [ ${repo_name} == "libuv" ] \
         || [ ${repo_name} == "ceres-solver" ] \
         || [ ${repo_name} == "aws-sdk-cpp" ] \
         || [ ${repo_name} == "gtest" ]; then
        return
    fi 
    
    #include handle
    target_dir="include"

    shopt -s dotglob
    items=("$target_dir"/*)
    shopt -u dotglob

    folders=()
    files=()
    for item in "${items[@]}"; do
        [ "$item" == "$target_dir/*" ] && continue  # empety
        [ -d "$item" ] && folders+=("$item") || files+=("$item")
    done

    # only one folder
    if [ ${#folders[@]} -eq 1 ] && [ ${#files[@]} -eq 0 ]; then
        folder_name=$(basename "${folders[0]}")
        if [ "$folder_name" != "${repo_name}" ] && [ "${repo_name}" != "protobuf" ]; then
            mkdir -p "$target_dir/${repo_name}"
            mv "${folders[0]}" "$target_dir/${repo_name}/"
        fi
     # multi files and directory
    elif [ ${#folders[@]} -gt 1 ] || [ ${#files[@]} -gt 0 ]; then
        mkdir -p "$target_dir/${repo_name}"
        [ ${#folders[@]} -gt 0 ] && mv "${folders[@]}" "$target_dir/${repo_name}/" 2>/dev/null
        [ ${#files[@]} -gt 0 ] && mv "${files[@]}" "$target_dir/${repo_name}/" 2>/dev/null
    else
       echo ""
    fi
}

function platform_package(){
    # new_str=$(echo $str | tr '/' '-')
    if [[ $VERSION == *\/* ]]; then
        new_str=$(echo $VERSION | tr '/' '-')
        VERSION=$new_str
    fi    
     
     time=$(date "+%Y.%m%d.%H%M%S")
     if [[ $SOC != "linux" ]]; then
         if [[ $OS == "android" ]]; then
             SOC=ndk19c
         fi
         tar_name=$1_${OS}-${SOC}_${VERSION}_${time}.tar.gz
     else
         tar_name=$1_${OS}_${VERSION}_${time}.tar.gz
     fi
     cd ${rootPath}/src/output
     rm -rf $tar_name
     cd $1
     package_rule $1
     
     echo "----------------package name:$tar_name-----------------------"
     tar -cvzf ${rootPath}/src/output/$tar_name *
     sha256value=$(sha256sum ${rootPath}/src/output/$tar_name | awk '{print $1}')
     cd ..
     upload_cloud $1 ${tar_name}
     echo "shar256sum value: $sha256value"

     cd ${rootPath}
     
     echo "----------------package name:$tar_name is OK-----------------"
}

function lib_build(){
    local repository_name=$1
    
    cd src
    mkdir -p output
    if [[ $OS =~ android|android-r26b ]]; then
        android_platform_build $repository_name
        platform_package $repository_name
    
    elif [[ $OS == qnx ]] && [[ $SOC == 8155 ]]; then
        qnx-8155_platform_build $repository_name
        platform_package $repository_name
        
    elif [[ $OS == qnx ]] && [[ $SOC == 8255 ]]; then
        qnx-8255_platform_build $repository_name
        platform_package $repository_name

    elif [[ $OS == qnx ]] && [[ $SOC == horizon-j6b ]]; then
        qnx-horizon-j6b_platform_build $repository_name
        platform_package $repository_name
    
    elif [[ $SOC =~ horizon-j3|horizon-j6e ]]; then
       j6e_platform_build $repository_name
       platform_package $repository_name
       
    elif [[ $SOC = "8620" ]]; then
       sa8620_platform_build $repository_name
       platform_package $repository_name
    
    else
       linux_platform_build $repository_name
       # platform_package $repository_name
    fi
    
}

lib_build $lib



