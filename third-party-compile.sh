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
        [[ ! $SOC =~ horizon-j3|horizon-j6|8155|8255|x86_64 ]] && {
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
        ${rootPath}/env_for_build/download_android_sdk.sh r19c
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
            
        # gflags    
        elif [ ${repository} = "gflags" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -DBUILD_gflags_nothreads_LIB=OFF
            
        # gtest
        elif [ ${repository} = "gtest" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -Dgmock_build_tests=OFF
            
        #yaml-cpp
        elif [ ${repository} = "yaml-cpp" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28  -DYAML_CPP_BUILD_TESTS=OFF -DYAML_BUILD_SHARED_LIBS=ON
            
        #gperftools
        elif [ ${repository} = "gperftools" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_TESTING=OFF -Dgperftools_build_benchmark=OFF
            
        #libuuid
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
            
         #tinyxml2
        elif [ ${repository} = "tinyxml2" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DYAML_BUILD_SHARED_LIBS=ON
            
        #Fast-CDR
        elif [ ${repository} = "Fast-CDR" ]; then
             cd $(mkdir BUILD && echo BUILD)
             ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
            
        #Fast-RTPS
        elif [ ${repository} = "Fast-RTPS" ]; then
	     cd ../Fast-CDR
             cd $(mkdir BUILD && echo BUILD)
             ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
             cmake .. -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
              make
             sudo make install

	     cd ../../Fast-RTPS
            cd $(mkdir build_source111 && echo build_source111)
	    lib_build_env_prepared $NDK_Path
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_C_COMPILER=$TOOLCHAIN/bin/$TARGET$API-clang -DCMAKE_CXX_COMPILER=$TOOLCHAIN/bin/$TARGET$API-clang++  -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DTHIRDPARTY=ON 

        #osqp
        elif [ ${repository} = "osqp" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28
        
        #fmt
        elif [ ${repository} = "fmt" ]; then
            cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
	    cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=TRUE -DFMT_TEST=OFF
	
	#civetweb    
	elif [ ${repository} = "civetweb" ]; then
            cd $(mkdir BUILD && echo BUILD)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
	    cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=TRUE -DCIVETWEB_BUILD_TESTING=OFF
        elif [ ${repository} = "sqlite" ]; then
           lib_build_env_prepared $NDK_Path
           mkdir -p build
           sudo apt-get update
           sudo apt-get install -y tcl
           ./configure --host $TARGET --prefix=${release_path}/${repository}
        
        #openssl   
        elif [ ${repository} = "openssl" ]; then
           lib_build_env_prepared $NDK_Path
            export ANDROID_NDK_HOME=$NDK_Path
            PATH=$NDK_Path/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/${repository}
           
        #ncurses
        elif [ ${repository} = "ncurses" ]; then
            lib_build_env_prepared $NDK_Path
    	   ./configure --prefix=${release_path}/${repository} --host=${TARGET} --enable-shared=yes --with-shared=yes --with-termlib=yes --with-ticlib=yes
    	
    	#opencv
    	elif [ ${repository} = "opencv" ]; then
    	    cd $(mkdir build && echo build)
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
    	    cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DOPENCV_EXTRA_MODULES_PATH=../../opencv_contrib/modules -DBUILD_SHARED_LIBS=ON -DBUILD_ANDROID_PROJECTS=OFF -DENABLE_CXX11=ON -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DOPENCV_GENERATE_PKGCONFIG=ON -DBUILD_opencv_python3=OFF
    	    
    	#ADOL-C
    	elif [ ${repository} = "ADOL-C" ]; then
    	    lib_build_env_prepared $NDK_Path
    	    cd ../ColPack
    	    autoreconf -vif
           ./configure --prefix=${release_path}/ColPack --host=${TARGET} --enable-shared=yes
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --host $TARGET --build x86_64-linux-gnu --with-colpack=${release_path}/ColPack --enable-shared=yes --with-pic
      elif [ ${repository} = "curl" ]; then
            cd ../openssl
            lib_build_env_prepared $NDK_Path
            export ANDROID_NDK_HOME=$NDK_Path
            PATH=$NDK_Path/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/openssl
           make -j4
           make install
           
           cd ../${repository}
           cd $(mkdir build && echo build)
           ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
           cmake .. -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DOPENSSL_ROOT_DIR=${release_path}/openssl
           
        #breakpad   
        elif [ ${repository} = "breakpad" ]; then
            lib_build_env_prepared $NDK_Path
            ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
            sudo apt-get update
            sudo apt-get install libc6-dev-i386 binutils-dev -y
            
           ./configure --host $TARGET --build x86_64-linux-gnu --prefix=${release_path}/${repository} --disable-tools
           # --disable-largefile  

       #ceres-solver
       elif [ ${repository} = "ceres-solver" ]; then
          echo "dependence build glog ...."
          cd ../glog
          cd $(mkdir build && echo build)
          pwd
          ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
          cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/glog -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -DHAVE_EXECINFO_H=False -DBUILD_TESTING=False
          make -j4
          make install
          
          echo "dependence build eigen ...."
          cd ../../eigen
          cd $(mkdir build && echo build)
          pwd
          cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/eigen -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF
          make -j4
          make install
          
          echo " building ceres-solver..."
          cd ../../ceres-solver
          cd $(mkdir build && echo build)
          pwd
          echo ${release_path}/glog/lib/cmake/glog
          cmake .. -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DEXPORT_BUILD_DIR=ON -DBUILD_SHARED_LIBS=ON -DGFLAGS=OFF -DBUILD_EXAMPLES=OFF -DEigen3_DIR=${release_path}/eigen/share/eigen3/cmake -DBUILD_TESTING=OFF -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCUSTOM_BLAS=OFF -DGLOG_INCLUDE_DIR=/apollo/src/output/glog/include -DGLOG_LIBRARY=/apollo/src/output/glog/lib -DMINIGLOG=ON
              
        #PROJ
        elif [ ${repository} = "PROJ" ]; then
      
           lib_build_env_prepared $NDK_Path
           echo "dependence build openssl..."
           cd ../openssl
            export ANDROID_NDK_HOME=$NDK_Path
            PATH=$NDK_Path/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
            export CFLAGS='-Wno-implicit-function-declaration'
           ./config
           ./Configure android-arm64 no-asm shared --prefix=${release_path}/openssl no-async
           make -j4
           make install
           lib_build_env_free ${repository}
           
           lib_build_env_prepared $NDK_Path
           echo "dependence build curl..."
           cd ../curl
           lib_build_env_prepared $NDK_Path
          ./buildconf
          ./configure --host $TARGET --build x86_64-linux-gnu --prefix=${release_path}/curl --with-ssl=${release_path}/openssl --with-zlib=${release_path}/zlib
           make -j4
           make install
            lib_build_env_free ${repository}
          
           echo "dependence build sqlite..."
           lib_build_env_prepared $NDK_Path
           cd ../sqlite
           sudo apt-get update
           sudo apt-get install -y tcl
           ./configure --host $TARGET --prefix=${release_path}/sqlite --with-pic --with-gnu-ld --build x86_64-linux-gnu
           make -j4
           make install
           lib_build_env_free ${repository}
                  
           echo "dependence build libtiff..."
           lib_build_env_prepared $NDK_Path
           cd ../libtiff
         #  lib_build_env_prepared $NDK_Path
           #cd $(mkdir BUILD && echo BUILD)
           #cmake .. -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DBUILD_SHARED_LIBS=ON -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/libtiff
           #export LIBS=-lm
           ./configure --host x86_64-unknown-linux-gnu --prefix=${release_path}/libtiff --enable-shared --disable-static
           make -j4
           make install
           lib_build_env_free ${repository}
           
           echo "building PROJ...."
           #lib_build_env_prepared $NDK_Path
           ANDROID_TOOL_CHAIN_PATH=${NDK_Path}/build/cmake/android.toolchain.cmake
           cd ../PROJ
           cd $(mkdir build && echo build)
          #sudo apt install sqlite3
          cmake .. -DCMAKE_TOOLCHAIN_FILE=${ANDROID_TOOL_CHAIN_PATH} -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-28 -DEXE_SQLITE3=/usr/bin/sqlite3 -DSQLITE3_INCLUDE_DIR=../../output/sqlite/include -DSQLITE3_LIBRARY=../../output/sqlite/lib/libsqlite3.so -DCURL_INCLUDE_DIR=${release_path}/curl/include -DCURL_LIBRARY=${release_path}/curl/lib/libcurl.so  -DTIFF_INCLUDE_DIR=../../output/libtiff/include -DTIFF_LIBRARY_RELEASE=../../output/libtiff/lib/libtiff.so -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DAPPLE=False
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
            ./bootstrap.sh --prefix=${release_path}/${repository} --with-libraries=all
            ./b2 link=shared threading=multi variant=release install -j16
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
            ./bootstrap.sh --prefix=${release_path}/boost --with-libraries=all
            ./b2 link=shared threading=multi variant=release install -j16
            
            cd ../vsomeip
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBOOST_ROOT=${release_path}/boost
            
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
             cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=False
             
          elif [ ${repository} = "ADOL-C" ]; then
    	    cd ../ColPack
    	    autoreconf -vif
           ./configure --prefix=${release_path}/ColPack --enable-shared=yes
            make -j4
            make install
            
            cd ../${repository}
            ./configure ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes --prefix=${release_path}/${repository} --with-colpack=${release_path}/ColPack --enable-shared=yes --with-pic
          
          elif [ ${repository} = "benchmark" ]; then
            cd $(mkdir build && echo build)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DGOOGLETEST_PATH=${rootPath}/src/gtest
          
          elif [ ${repository} = "civetweb" ]; then
            cd $(mkdir BUILD && echo BUILD)
            cmake .. -DCMAKE_INSTALL_PREFIX=${release_path}/${repository} -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DCIVETWEB_BUILD_TESTING=OFF
            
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
       else
          echo "test"
       
       fi
      
      make -j4
      make install ${ARGUMENTS_INSTALL}

     echo "----------------build: $repository finished -----------------"
}

function upload_cloud(){
    local repo_name=$1
    local package_name=$2
    python3 ../../env_for_build/upload/upload_to_ni_volcano_cloud.py ./${package_name} "thirdparty_components/${repo_name}/${package_name}"
    
}

function platform_package(){
    # new_str=$(echo $str | tr '/' '-')
    if [[ $VERSION == *\/* ]]; then
        new_str=$(echo $VERSION | tr '/' '-')
        VERSION=$new_str
    fi    
     
     time=$(date "+%Y.%m%d.%H%M%S")
     tar_name=$1_${OS}_${VERSION}_${time}.tar.gz
     cd ${rootPath}/src/output
     rm -rf $tar_name
     cd $1
     
     echo "----------------package name:$tar_name-----------------------"
     tar -cvzf ${rootPath}/src/output/$tar_name *
     cd ..
     # upload_cloud $1 ${tar_name}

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
       mkdir -p output
       linux_platform_build $repository_name
       platform_package $repository_name
    fi
    
}

lib_build $lib



