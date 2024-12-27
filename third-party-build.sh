#!/bin/bash

#set -x
set -o pipefail

thirdParty_intranet_URL="git@codehub.devcloud.cn-north-4.huaweicloud.com:2e2c25f56396439aa2cf8a8d7e68f2c7/ThirdParty/"
testURL="https://devcloud.cn-north-4.huaweicloud.com"

lib="N"
OS="N"
SOC="N"
VERSION="N"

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
    --soc                build soc version, such as horizon-j6, horizon-j3,8155,8255...., the default is N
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

mkdir -p src
cd src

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
        sudo rm -rf ${repository_name}
    fi
    
    git clone ${thirdParty_intranet_URL}${repository_name}.git -b $version_num
    cd $repository_name
    if [[ $(git describe --tags) != $version_num ]]; then
        cd ..
        rm -rf $repository_name
        echo "[error]: please check $repository_name version number, $version_num isn't exist"
        exit 1
    fi
    echo "-------------------codesync:$repository_name $version_num is OK-----------------------" 
    cd ..
    
    if [[ ${repository_name} == "osqp" ]]; then
    
            if [ -d "qdldl" ];then
                sudo rm -rf qdldl
            fi
        git clone ${thirdParty_intranet_URL}qdldl.git -b v0.1.3
        cp -r qdldl/* ./osqp/lin_sys/direct/qdldl/qdldl_sources
    elif [[ ${repository_name} == "Fast-RTPS" ]]; then
    
            if [ -d "tinyxml2" ];then
                sudo rm -rf tinyxml2
            fi
        git clone ${thirdParty_intranet_URL}tinyxml2.git -b 6.0.0
        
    elif [[ ${repository_name} == "opencv" ]]; then
    
        if [ -d "opencv_contrib" ];then
                sudo rm -rf opencv_contrib
            fi
        git clone ${thirdParty_intranet_URL}opencv_contrib.git -b 4.1.1
    
    fi
}

function docker_environment_prepared(){

    local lib_name=$1
    local os=$2
    local soc=$3
    local version=$4
    container_name="apollo_thirdparty_${USER}"
    BUILD_CMD="bash ./third-party-compile.sh --lib $lib_name --os $os --soc $soc --version $version"
    echo $BUILD_CMD
    
    echo "-----------------------------docker checked-------------------------------------"
    
    if ! docker ps -a --format '{{.Names}}' | grep "^${container_name}$" > /dev/null; then
        docker run -itd \
            --privileged \
            --name ${container_name} \
            -e DISPLAY="${DISPLAY:-:0}" \
            -e DOCKER_USER="${USER}" \
            -e USER="${USER}" \
            -e DOCKER_USER_ID="$(id -u)" \
            -e DOCKER_GRP="$(id -g -n)" \
            -e DOCKER_GRP_ID="$(id -g)" \
            --net host \
            -w /apollo \
            --pid=host \
            -v "$(pwd)":/apollo \
            "apolloauto/apollo:dev-x86_64-18.04-20210517_1712" \
            /bin/bash
    fi
        
    echo "---------------------------enter docker to build:$lib---------------------------------"
    docker exec -u "root" ${container_name} /bin/bash -c "${BUILD_CMD}"
}

if [[ $lib == "all" && $OS != "N" && $SOC != "N" && $VERSION == "N" ]]; then

    if [[ $SOC =~ horizon-j3|horizon-j6 ]]; then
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
    cd ..
    bash ./third-party-compile.sh --lib $lib --os $OS --soc $SOC --version $VERSION
fi
pwd
