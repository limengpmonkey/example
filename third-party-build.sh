#!/bin/bash

#set -x
set -o pipefail

thirdParty_intranet_URL="git@codehub.devcloud.cn-north-4.huaweicloud.com:2e2c25f56396439aa2cf8a8d7e68f2c7/ThirdParty/3rdSource/"
secondParty_intranet_URL="git@codehub.devcloud.cn-north-4.huaweicloud.com:2e2c25f56396439aa2cf8a8d7e68f2c7/ThirdParty/2rdSource/"
testURL="https://devcloud.cn-north-4.huaweicloud.com"

lib="N"
OS="N"
SOC="N"
VERSION="N"

yamlParser_script="../env_for_build/parser/yaml_parser.py"
# cd /apollo 
pwd

rootPath=$(pwd)

propertyOption="N"

function get_help() {
    echo "
BUILD Command:
    single lib build: bash third-party-build.sh --lib <repository name> --os <os option> --soc <soc option> --version < lib version>
              example: bash third-party-build.sh --lib gflags --version v2.2.0 --os android-r26 --soc 8255
              
    Batch lib build:  bash third-party-build.sh --lib all --os <os option> --soc <soc option>
              example: bash third-party-build.sh --lib all --os android-r26 --soc 8255
              
Please enter: 'third-party-build.sh [options] ...
Options:
    -h, --help           Display this help and exit
    --lib                library repository name,such as glog, gtest, gflag, default is N
    --version            repository build version number;
    --os                 build OS version, such as linux, android, android-r26, qnx ..., the default is N
    --soc                build soc version, such as horizon-j6e, horizon-j3,8155,8255...., the default is N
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
        #    echo "lib value must be: glog、gtest、gflags、ADOL-C、all"
        #    exit 1
        #}
        ;;
     --os)
        shift;
        OS=$1
        [[ ! $OS =~ linux|android|android-r26|qnx ]] && {
            echo "os value must be: linux, android, android-r26, qnx"
            exit 1
        }
        ;;
     --soc)
        shift;
        SOC=$1
        [[ ! $SOC =~ horizon-j3|horizon-j6e|horizon-j6b|8155|8255|x86_64|8620 ]] && {
            echo "soc value must be: horiizon-j3, horizon-j6e, horizon-j6b,x86_64"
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
# codeArts LC_ALL setting
if [ -z "$(locale -a | grep en_US.utf8)" ]; then
    export LC_ALL=C
else
    export LC_ALL=en_US.utf8
fi

#params checking
if [[ $OS == "N" || $lib == "N" || $SOC == "N" ]]; then
   echo "[info]:please input build params"
   exit 1
fi

if curl --output /dev/null --silent --head --fail "$testURL"; then
    echo "[info]:network: $testURL access is well"
else
    echo "[error]:network: $testURL access is bad!!"
    exit 1
fi

rm -rf src
mkdir -p src
cd src

function version_get(){
    local repository_name=$1
    local os_type=$2
    local reversion
    
    if [ "$os_type" = "android" ] || [ "$os_type" = "android-r26" ]; then
        os_type="android"
    fi

    reversion=$(python ${yamlParser_script} "../manifest/${os_type}_3rdparty.yaml" ${repository_name})
    echo $reversion
}

if [ "$VERSION" = "N" ]; then
    VERSION=$(version_get $lib $OS) 
    if [ "$VERSION" = "None" ]; then
        echo "-------------------version error:$lib version checking error!!!-----------------------" 
        exit 1
    fi
    
fi

echo "======================================="
echo "========= input build params =========="
echo "======================================="
echo "REPOSITOY_NAME:       " $lib
echo "REPOSITORY_VERSION:   " $VERSION
echo "BUILD_OS:             " $OS
echo "BUILD_SOC:            " $SOC
echo "======================================="

function lib_get(){
    local repository_name=$1
    local version_num=$2
    
    echo "-------------------codesync start:$repository_name $version_num --------------------"
    
    if [ -d "${repository_name}" ];then
        rm -rf ${repository_name}
    fi
  
    if [ "${repository_name}" = "fastrtps" ] || [ "${repository_name}" = "qpOASES_e" ]; then
        git clone ${secondParty_intranet_URL}${repository_name}.git -b $version_num
    else
        git clone ${thirdParty_intranet_URL}${repository_name}.git -b $version_num
    fi
    cd $repository_name
    if [[ $(git tag --contains HEAD) != *"$version_num"* ]] && [[ ${repository_name} != libyuv ]] && [[ ${repository_name} != x264 ]]; then
        cd ..
        rm -rf $repository_name
        echo "[error]: please check $repository_name version number, $version_num isn't exist"
        exit 1
    fi
    echo "-------------------codesync:$repository_name $version_num is OK-----------------------" 
    cd ..
    
    if [[ ${repository_name} == "osqp" ]]; then
    
            if [ -d "qdldl" ];then
                rm -rf qdldl
            fi
        git clone ${thirdParty_intranet_URL}qdldl.git -b v0.1.3
        cp -r qdldl/* ./osqp/lin_sys/direct/qdldl/qdldl_sources
    elif [[ ${repository_name} == "Fast-RTPS" ]]; then
    
            if [ -d "tinyxml2" ];then
                sudo rm -rf tinyxml2
            fi
        git clone ${thirdParty_intranet_URL}tinyxml2.git -b 6.0.0 
       # cp -r tinyxml2/* ./Fast-RTPS/thirdparty/tinyxml2
        if [ -d "asio" ];then
                sudo rm -rf asio
            fi
        git clone ${thirdParty_intranet_URL}asio.git -b asio-1-5-0
       # cp -r asio/* ./Fast-RTPS/thirdparty
        
        if [ -d "android-ifaddrs" ];then
                sudo rm -rf android-ifaddrs
            fi
        git clone ${thirdParty_intranet_URL}android-ifaddrs.git -b master
       # cp -r android-ifaddrs/* ./Fast-RTPS/thirdparty/android-ifaddrs
                  
         if [ -d "Fast-CDR" ];then
                sudo rm -rf Fast-CDR
            fi
            
         git clone ${thirdParty_intranet_URL}Fast-CDR.git -b v1.0.7
         mkdir -p ./Fast-RTPS/thirdparty/fastcdr
       # cp -r Fast-CDR/* ./Fast-RTPS/thirdparty/fastcdr
        
    elif [[ ${repository_name} == "opencv" ]]; then
    
        if [ -d "opencv_contrib" ];then
                rm -rf opencv_contrib
            fi
        git clone ${thirdParty_intranet_URL}opencv_contrib.git -b 4.1.1

    elif [[ ${repository_name} == "adolc" ]]; then
    
        if [ -d "ColPack" ];then
               rm -rf ColPack
            fi
        git clone ${thirdParty_intranet_URL}ColPack.git -b v1.0.10
    elif [[ ${repository_name} == "glog" ]]; then
    
        if [ -d "gflags" ];then
                rm -rf gflags
        fi
        git clone ${thirdParty_intranet_URL}gflags.git -b v2.2.2
     elif [[ ${repository_name} == "curl" ]]; then
    
        if [ -d "openssl" ];then
                rm -rf openssl
            fi
        git clone ${thirdParty_intranet_URL}openssl.git -b openssl-3.4.0
     
     elif [[ ${repository_name} == "libevent" ]]; then
    
        if [ -d "openssl" ];then
                rm -rf openssl
            fi
        git clone ${thirdParty_intranet_URL}openssl.git -b openssl-3.4.0
     
      elif [[ ${repository_name} == "benchmark" ]]; then
    
        if [ -d "gtest" ];then
                rm -rf gtest
            fi
        git clone ${thirdParty_intranet_URL}gtest.git -b release-1.12.1
     
     elif [[ ${repository_name} == "breakpad" ]]; then
        cd breakpad
        git checkout f7428bc397fd1e5bd6162a592ebc988d6d585eb3
        mkdir -p src/third_party/lss
        cp ../../dependence/breakpad/linux-syscall-support-master/linux_syscall_support.h  src/third_party/lss/
        cd ..
     elif [[ ${repository_name} == "ceres-solver" ]]; then
            if [ -d "eigen" ];then
                rm -rf eigen
            fi
            git clone ${thirdParty_intranet_URL}eigen.git -b 3.3.7
            
            if [ -d "glog" ];then
                rm -rf glog
            fi
            git clone ${thirdParty_intranet_URL}glog.git -b v0.5.0
            
            if [ -d "gflags" ];then
                rm -rf gflags
            fi
            git clone ${thirdParty_intranet_URL}gflags.git -b v2.2.2
    elif [[ ${repository_name} == "sophus" ]]; then
            if [ -d "eigen" ];then
                rm -rf eigen
            fi
            git clone ${thirdParty_intranet_URL}eigen.git -b 3.3.7
            
            if [ -d "fmt" ];then
                rm -rf fmt
            fi
            git clone ${thirdParty_intranet_URL}fmt.git -b 6.0.0
            
     elif [[ ${repository_name} == "FFmpeg" ]]; then
            #wget http://inspurobject.navinfo.com:8009/houyi-mirrors/deps_third_party/ffmpeg/x264-snapshot-20180730-2245-stable.tar.bz2
            #tar -xjvf x264-snapshot-20180730-2245-stable.tar.bz2 
            #rm -rf x264-snapshot-20180730-2245-stable.tar.bz2
            
            if [ -d "x264" ];then
                rm -rf x264 
            fi
            git clone ${thirdParty_intranet_URL}x264.git -b stable
      
      elif [[ ${repository_name} == "log4cplus" ]]; then

            rm -rf catch
            rm -rf threadpool
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/log4cplus/catch.zip
            unzip catch.zip
            mv Catch2-* ./catch
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/log4cplus/threadpool.zip
            unzip -j threadpool.zip -d threadpool
            
       elif [[ ${repository_name} == "ethzasl_apriltag2" ]]; then
            
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/ethzasl_apriltag2/catkin/0.8.9.zip
            unzip 0.8.9.zip
            rm -rf 0.8.9.zip
            
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/ethzasl_apriltag2/catkin_simple/0.1.1.zip
            unzip 0.1.1.zip
            rm -rf 0.1.1.zip
            
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/ethzasl_apriltag2/cmake_modules/0.5.0.zip
            unzip 0.5.0.zip
            rm -rf 0.5.0.zip
            
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/ethzasl_apriltag2/eigen_cakin/master.zip
            unzip master.zip
            rm -rf master.zip
            
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/ethzasl_apriltag2/opencv3_catkin/master.zip
            unzip master.zip
            rm -rf master.zip
      
      elif [[ ${repository_name} == "vsomeip" ]]; then

            if [ -d "boost" ];then
                rm -rf boost 
            fi
            git clone ${thirdParty_intranet_URL}boost.git -b boost-1.74.0
            
            if [ -d "gtest" ];then
                rm -rf gtest 
            fi
            git clone ${thirdParty_intranet_URL}gtest.git -b release-1.12.1
       
       elif [[ ${repository_name} == "cereal" ]]; then

            if [ -d "boost" ];then
                rm -rf boost 
            fi
          git clone ${thirdParty_intranet_URL}boost.git -b boost-1.74.0
          
       elif [[ ${repository_name} == "thrift" ]]; then

            if [ -d "boost" ];then
                rm -rf boost 
            fi
          git clone ${thirdParty_intranet_URL}boost.git -b boost-1.74.0
          
           if [ -d "openssl" ];then
                rm -rf openssl
            fi
        git clone ${thirdParty_intranet_URL}openssl.git -b openssl-3.4.0
        
        if [ -d "libevent" ];then
                rm -rf libevent
            fi
        git clone ${thirdParty_intranet_URL}libevent.git -b release-2.1.12-stable
       
       elif [[ ${repository_name} == "mozjpeg" ]]; then

            if [ -d "zlib" ];then
                rm -rf zlib 
            fi
            git clone ${thirdParty_intranet_URL}zlib.git -b v1.2.12
            
            if [ -d "libpng" ];then
                rm -rf libpng 
            fi
            git clone ${thirdParty_intranet_URL}libpng.git -b v1.6.46
        
        elif [[ ${repository_name} == "libcgroup" ]]; then
            git clone ${thirdParty_intranet_URL}gtest.git -b release-1.12.1
        
        elif [[ ${repository_name} == "metis" ]]; then
            git clone ${thirdParty_intranet_URL}GKlib.git -b METIS-v5.1.1-DistDGL-0.5
        
        elif [[ ${repository_name} == "sqlite" ]]; then

            if [ -d "tcl8.6.0" ];then
                rm -rf tcl8.6.0 
            fi
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/sqlite/tcl8.6.0-src.tar.gz
            tar -xvf tcl8.6.0-src.tar.gz
            rm -rf tcl8.6.0-src.tar.gz
       
      
      elif [[ ${repository_name} == "ipopt" ]]; then

            if [ -d "ThirdParty" ];then
                rm -rf ThirdParty 
            fi
            
            git clone ${thirdParty_intranet_URL}coin-or-tools/HSL.git -b releases/1.5.0 ThirdParty
            git clone ${thirdParty_intranet_URL}coin-or-tools/ASL.git -b releases/1.3.0 ThirdParty
            git clone ${thirdParty_intranet_URL}coin-or-tools/Blas.git -b releases/1.4.0 ThirdParty
            git clone ${thirdParty_intranet_URL}coin-or-tools/Lapack.git -b releases/1.5.0 ThirdParty
            git clone ${thirdParty_intranet_URL}coin-or-tools/Metis.git -b releases/1.3.0 ThirdParty
            git clone ${thirdParty_intranet_URL}coin-or-tools/Mumps.git -b releases/1.6.0 ThirdParty
                 
      elif [[ ${repository_name} == "proj" ]]; then
            if [ -d "sqlite" ];then
                rm -rf sqlite
            fi
            git clone ${thirdParty_intranet_URL}sqlite.git -b version-3.39.2
            
            if [ -d "tcl8.6.0" ];then
                rm -rf tcl8.6.0 
            fi
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/sqlite/tcl8.6.0-src.tar.gz
            tar -xvf tcl8.6.0-src.tar.gz
            rm -rf tcl8.6.0-src.tar.gz
            
            if [ -d "curl" ];then
                rm -rf curl
            fi
            git clone ${thirdParty_intranet_URL}curl.git -b curl-7_84_0
            
            if [ -d "libtiff" ];then
                rm -rf libtiff
            fi
            git clone ${thirdParty_intranet_URL}libtiff.git -b v4.0.9
            
            if [ -d "openssl" ];then
                rm -rf openssl
            fi
            git clone ${thirdParty_intranet_URL}openssl.git -b openssl-3.4.0
            
            #if [ -d "zlib" ];then
            #    sudo rm -rf zlib
            #fi
            #git clone ${thirdParty_intranet_URL}zlib.git -b v1.3.1
      elif [[ ${repository_name} == "gtsam" ]]; then

            if [ -d "boost" ];then
                rm -rf boost 
            fi
           git clone ${thirdParty_intranet_URL}boost.git -b boost-1.74.0
           
           if [ -d "eigen" ];then
                rm -rf eigen
            fi
            git clone ${thirdParty_intranet_URL}eigen.git -b 3.3.7
      
      #elif [[ ${repository_name} == "eigen" ]]; then

       #     if [ -d "boost" ];then
        #        rm -rf boost 
         #   fi
          # git clone ${thirdParty_intranet_URL}boost.git -b boost-1.74.0
           
         #  if [ -d "ColPack" ];then
          #     rm -rf ColPack
          # fi
          # git clone ${thirdParty_intranet_URL}ColPack.git -b v1.0.10
           
          # if [ -d "adolc" ];then
           #    rm -rf adolc
           #fi
           #git clone ${thirdParty_intranet_URL}adolc.git -b releases/2.6.3
        
        elif [[ ${repository_name} == "aws-sdk-cpp" ]]; then
            if [ -d "zlib" ];then
                rm -rf zlib 
            fi
            git clone ${thirdParty_intranet_URL}zlib.git -b v1.2.12 
            
            if [ -d "openssl" ];then
                rm -rf openssl
            fi
            git clone ${thirdParty_intranet_URL}openssl.git -b openssl-3.4.0
            
            if [ -d "curl" ];then
                rm -rf curl
            fi
            git clone ${thirdParty_intranet_URL}curl.git -b curl-7_84_0
      
            if [ -d "aws-sdk-cpp" ];then
                rm -rf aws-sdk-cpp
            fi
            wget https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/thirdparty_components_dependence/aws/aws-sdk-cpp.zip
            unzip aws-sdk-cpp.zip
         elif [[ ${repository_name} == "python" ]]; then
            if [ -d "openssl" ];then
                rm -rf openssl 
            fi
            git clone ${thirdParty_intranet_URL}openssl.git -b openssl-3.4.0
    fi
    cd ..
}

function docker_environment_prepared(){

    local lib_name=$1
    local os=$2
    local soc=$3
    local version=$4

    Ares_DOCKER_IMAGE="registry.navinfo.com/houyi-dev/auto:v5.8"
    # Ares_DOCKER_IMAGE="apolloauto/apollo:dev-x86_64-18.04-20210517_1712" ethzasl_apriltag2 depend
    BUILD_CMD="cd /apollo && ls && bash ./third-party-compile.sh --lib $lib_name --os $os --soc $soc --version $version"

    docker run --rm \
        --name apollo_dev_3rdparty \
        -v /etc/localtime:/etc/localtime \
        -v /etc/timezone:/etc/timezone  \
        -v ~/.ssh/:"/.ssh/" \
        -v "$(pwd)":/apollo  \
        $Ares_DOCKER_IMAGE \
        /bin/bash -c "${BUILD_CMD}"
}

if [[ $lib == "all" && $OS != "N" && $SOC != "N" && $VERSION == "N" ]]; then

    if [[ $SOC =~ horizon-j3|horizon-j6e ]]; then
        propertyOption=$SOC
    else 
        propertyOption=$OS
    fi
    release_binary_file=${rootPath}/binary_list/third_party_repository_${propertyOption}.properties
    
    echo $release_binary_file
    
    while IFS= read -r line
    do
        if [[ $line == *"#"* ]]; then 
            continue
        fi
        
        lib=${line%%.*}
        VERSION=${line#*=}
        
        echo "$lib----$VERSION"
        lib_get $lib $VERSION
        # docker_environment_prepared $lib $OS $SOC $VERSION
        cd ..
        bash ./third-party-compile.sh --lib $lib --os $OS --soc $SOC --version $VERSION
        
    done < $release_binary_file
else 

    lib_get $lib $VERSION
    # docker_environment_prepared $lib $OS $SOC $VERSION    
    bash ./third-party-compile.sh --lib $lib --os $OS --soc $SOC --version $VERSION
fi
pwd
