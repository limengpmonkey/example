#!/bin/bash -e

ndk_version=$1

rootpath=$(
    # cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath

if [ -d ${basepath}/android-ndk-${ndk_version}/toolchains ];then
    echo ${ndk_version} "already exists"
    exit 0;
fi

cd $basepath

if [ ${ndk_version} = "r19c" ]; then
    packageName="android-ndk-r19c-linux-x86_64.zip"
elif [ ${ndk_version} = "r26d" ]; then
    packageName="android-ndk-r26d-linux.zip"
elif [ ${ndk_version} = "r26b" ]; then
    packageName="android-ndk-r26b-linux.zip"
else
    echo "no ndk package !!"
    exit 0;
fi

filename=${basepath}/${packageName}

if [ ! -f $filename ]; then
    wget "https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/buildEnv/android/${packageName}"
fi

unzip -o ${filename} || (echo "Download $filename failed, exit" && rm -rf "android-ndk-${ndk_version}*" && exit 1)

echo "download succ"

