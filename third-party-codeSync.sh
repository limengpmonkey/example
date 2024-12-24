#!/bin/bash

#set -x
set -o pipefail

#thirdParty_extranet_URL=("glog@https://github.com/google/glog.git" \
#                         "gflags@https://github.com/gflags/gflags.git" \
#                         "gtest@https://github.com/google/googletest.git" \
#                         "ADOL-C@https://github.com/coin-or/ADOL-C.git" \
#                         "boost@https://github.com/boostorg/boost.git" \
#                         "breakpad@https://github.com/google/breakpad.git" \
#                         "ceres-solver@https://github.com/ceres-solver/ceres-solver.git"\
#                         "civetweb@https://github.com/civetweb/civetweb.git"\
#                         "curl@https://github.com/curl/curl.git"\
#                         "Fast-RTPS@https://github.com/canonical/Fast-RTPS.git"\
#                         "fmt@https://github.com/fmtlib/fmt.git"\
#                         "glm@https://github.com/g-truc/glm.git"\
#                         "Ipopt@https://github.com/coin-or/Ipopt.git"\
#                         "ncurses@https://github.com/mirror/ncurses.git"\
#                         "opencv@https://github.com/opencv/opencv.git"\
#                         "openssl@https://github.com/openssl/openssl.git"\
#                         "gperftools@https://github.com/gperftools/gperftools.git"\
#                         "osqp@https://github.com/osqp/osqp.git"\
#                         "PROJ@https://github.com/OSGeo/PROJ.git"\
#                         "sqlite@https://github.com/sqlite/sqlite.git"\
#                         "qdldl@https://github.com/osqp/qdldl.git"
#)

                         
thirdParty_extranet_URL=("glog=git@codehub.devcloud.cn-north-4.huaweicloud.com:2719aa6c09214a0eba6edcf72c98d3d5/ThirdParty/glog.git" \
                         "gflags=git@codehub.devcloud.cn-north-4.huaweicloud.com:2719aa6c09214a0eba6edcf72c98d3d5/ThirdParty/gflags.git" \
                         "gtest=git@codehub.devcloud.cn-north-4.huaweicloud.com:2719aa6c09214a0eba6edcf72c98d3d5/ThirdParty/gtest.git")

thirdParty_intranet_URL="git@codehub.devcloud.cn-north-4.huaweicloud.com:2e2c25f56396439aa2cf8a8d7e68f2c7/ThirdParty/"

#testURL="www.baidu.com"
testURL="https://devcloud.cn-north-4.huaweicloud.com"

lib="all"

repositoryName="N"
repositoryExtranetURL="N"

function get_help() {
    echo "
Please enter: 'third-party-codeSync.sh [options] ...

Options:
    -h, --help           Display this help and exit
    --lib                library repository name,such as glog, gtest, gflag, the default is all

    "
}

options=$(getopt -o h -l help,lib:, -- "$@")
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
        [[ ! $lib =~ glog|gtest|gflags|all ]] && {
            echo "lib value must be: glog、gtest、all"
            exit 1
        }
        ;;
    --)
        shift
        break
        ;;
    esac
    shift
done

if curl --output /dev/null --silent --head --fail "$testURL"; then
    echo "network: $testURL access is well"
else
    echo "network: $testURL access is bad!!"
    exit 1
fi

function codeSync_ExtranetURL(){
    intranetRepositoryName=$1
    extranetRepositoryURL=$2
    extranetRepositoryName="${extranetRepositoryURL##*/}"
    git clone $extranetRepositoryURL --bare
    cd $extranetRepositoryName
    pwd
    
    git remote add codearts ${thirdParty_intranet_URL}${intranetRepositoryName}.git
    echo "${thirdParty_intranet_URL}${intranetRepositoryName}.git"
    #a="${thirdParty_intranet_URL}${intranetRepositoryName}.git"
    
    git config --add remote.origin.fetch +refs/heads/*:refs/heads/*
    git config --add remote.origin.fetch +refs/tags/*:refs/tags/*
    git config --add remote.origin.fetch +refs/change/*:refs/change/*
    git config --add remote.codearts.push +refs/heads/*:refs/heads/*
    git config --add remote.codearts.push +refs/tags/*:refs/tags/*
    git config --add remote.codearts.push +refs/change/*:refs/change/*
    
    git remote update origin
    git push codearts --mirror
    
    cd ..
    # rm -rf $extranetRepositoryName

}

for ((i=0; i < ${#thirdParty_extranet_URL[@]}; i++))
do
    repositoryName=$(echo ${thirdParty_extranet_URL[${i}]} | cut -d '=' -f1)
    repositoryExtranetURL=$(echo ${thirdParty_extranet_URL[${i}]} | cut -d '=' -f2)
    
    if [[ $lib != "all" ]]; then
        echo $repositoryName "<------>" $repositoryExtranetURL
        codeSync_ExtranetURL $repositoryName $repositoryExtranetURL
        break
    fi
    echo $repositoryName------$repositoryExtranetURL
    codeSync_ExtranetURL $repositoryName $repositoryExtranetURL
    
done

echo "sync finished!..."




