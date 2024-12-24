#!/bin/bash -e

ndk_version="r21e"

rootpath=$(
    cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath

if [ -d ${basepath}/android-ndk-${ndk_version}/toolchains ];then
    echo ${ndk_version} "already exists"
    exit 0;
fi

cd $basepath

filename=${basepath}/android-ndk-${ndk_version}-linux-x86_64.zip

if [ ! -f $filename ]; then
    wget "https://s3-davinci-inter.didistatic.com/houyi-mirrors/android/repository/android-ndk-${ndk_version}-linux-x86_64.zip"
fi

unzip -o ${filename} || (echo "Download $filename failed, exit" && rm -rf "android-ndk-${ndk_version}*" && exit 1)

echo "download succ"
