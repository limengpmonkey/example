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
    --os                 build OS version, such as linux, android, android-r26, qnx ..., the default is linux
    --soc                build soc version, such as horizon-j6, horizon-j3,...., the default is horizon-j6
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
        [[ ! $OS =~ linux|android|android-r26|qnx ]] && {
            echo "os value must be: linux、android、android-r26、qnx"
            exit 1
        }
        ;;
     --soc)
        shift;
        SOC=$1
        [[ ! $SOC =~ horizon-j3|horizon-j6|8155|8255 ]] && {
            echo "soc value must be: horiizon-j3, horizon-j6"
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
        echo "android"
    elif [ ${os} = "android-r26" ]; then
        ${rootPath}/env_for_build/download_android_sdk.sh r26d
        
    elif [ ${os} = "qnx" ]; then
        ${rootPath}/env_for_build/download_qnx_sdp.sh
        source ./prebuilt_QHS220/qnxsdp-env.sh
        #source ./qnx710/qnxsdp-env.sh
    
    elif [ ${soc} = "horizon-j6" ]; then
    
         echo "horizon-j6"
    
    elif [ ${soc} = "horizon-j3" ]; then
         echo "horizon-j3"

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
        
        echo "----------------begin to build: $repository -------- --------"

        if [ ${OS} = "android-r26" ]; then
            NDK_Path=${rootPath}/src/android-ndk-r26d
        else
            NDK_Path=${rootPath}/src/android-ndk-r19c
        fi
        
        release_path=${rootPath}/src/output
        rm -rf ${release_path}/${repository}
        
        cd ${rootPath}/src/${repository}
        
        
        #echo "current path"
        #pwd
        
        # android build command
        if [ ${repository} = "glog" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -DHAVE_EXECINFO_H=False -DBUILD_TESTING=False
        elif [ ${repository} = "gflags" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -DBUILD_gflags_nothreads_LIB=OFF
        elif [ ${repository} = "gtest" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -Dgmock_build_tests=OFF
        elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28  -DYAML_CPP_BUILD_TESTS=OFF -DYAML_BUILD_SHARED_LIBS=ON
        elif [ ${repository} = "gperftools" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_TESTING=OFF -Dgperftools_build_benchmark=OFF
        elif [ ${repository} = "libuuid" ]; then
            lib_build_env_prepared $NDK_Path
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
            ./configure --prefix=${release_path}/${repository} --host=${TARGET} --enable-shared=yes --build x86_64-linux-gnu
        elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DYAML_BUILD_SHARED_LIBS=ON
        # elif [ ${repository} = "Fast-RTPS" ]; then
         #   cd $(mkdir build && echo build)
         #   ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
         #   cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DTINYXML2_SOURCE_DIR=../../tinyxml2

         elif [ ${repository} = "osqp" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
         elif [ ${repository} = "fmt" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
	    cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=TRUE -DFMT_TEST=OFF
        elif [ ${repository} = "sqlite" ]; then
           lib_build_env_prepared $NDK_Path
           mkdir -p build
           sudo apt-get update
           sudo apt-get install -y tcl
           ./configure --host $TARGET --prefix=${release_path}/${repository}
        elif [ ${repository} = "openssl" ]; then
           lib_build_env_prepared $NDK_Path
            export ANDROID_NDK_HOME=$NDK_Path
            PATH=$NDK_Path/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/${repository}
        elif [ ${repository} = "ncurses" ]; then
            lib_build_env_prepared $NDK_Path
    	   ./configure --prefix=${release_path}/${repository} --host=${TARGET} --enable-shared=yes --with-shared=yes --with-termlib=yes --with-ticlib=yes
    	elif [ ${repository} = "opencv" ]; then
    	    cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
    	    cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DOPENCV_EXTRA_MODULES_PATH=../../opencv_contrib/modules -DBUILD_SHARED_LIBS=ON -DBUILD_ANDROID_PROJECTS=OFF -DENABLE_CXX11=ON -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DOPENCV_GENERATE_PKGCONFIG=ON -DBUILD_opencv_python3=OFF
      else
          echo "test"
      fi
      
      make -j4
      make install
      lib_build_env_free ${repository}

     echo "----------------build: $repository finished -----------------"
}

function qnx_platform_build(){
        local repository=$1
        download_tools_chain $OS $SOC
        
        echo "----------------begin to build: $repository -------- --------"

        #if [ ${OS} = "android-r26" ]; then
        #    NDK_Path=${rootPath}/src/android-ndk-r26d
       # else
       #     NDK_Path=${rootPath}/src/android-ndk-r19c
       # fi
        
       release_path=${rootPath}/src/output
       rm -rf ${release_path}/${repository}
        
       cd ${rootPath}/src/${repository}
        
        
        # qnx build command
       if [ ${repository} = "gtest" ]; then
            cd $(mkdir build && echo build)
            CMAKE_TOOLCHAIN_FILE=${rootPath}/env_for_build/build_config/${repository}/qnx/toolchain-qnx.cmake
            cmake .. -DCMAKE_TOOLCHAIN_FILE=$CMAKE_TOOLCHAIN_FILE -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DBUILD_SHARED_LIBS=ON -Dgmock_build_tests=OFF
      else
          echo "test"
      fi
      
      make -j4
      make install
      #lib_build_env_free ${repository}

     echo "----------------build: $repository finished -----------------"
}

function platform_package(){

     tar_name=release_$1_${OS}_${VERSION}.tar.gz
     cd ${rootPath}/src/output
     rm -rf $tar_name
     cd $1
     
     echo "----------------package name:$tar_name-----------------------"
     tar -cvzf ${rootPath}/src/output/$tar_name *
     cd ${rootPath}
     
     echo "----------------package name:$tar_name is OK-----------------"
}

function lib_build(){
    local repository_name=$1
    
    cd src
    if [[ $OS =~ android|android-r26 ]]; then
        mkdir -p output
        android_platform_build $repository_name
        platform_package $repository_name
      
    elif [[ $OS =~ qnx ]]; then
        mkdir -p output
        qnx_platform_build $repository_name
        platform_package $repository_name
    
    elif [[ $SOC =~ horizon-j3|horizon-j6 ]]; then
    
         echo "horizon_platform build"
    
    else
    
        echo "liunx os build"
    
    fi
    
}

lib_build $lib



