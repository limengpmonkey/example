#!/bin/bash -e

horizion_version="gcc-ubuntu-9.3.0-2024.11-x86_64-aarch64-linux-gnu"

rootpath=$(
    cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/toolchain/horizon/j3/appsdk

if [ -d ${basepath}/${horizion_version} ];then
    echo ${horizion_version} "already exists"
    exit 0;
fi
mkdir $basepath
cd $basepath
# mkdir $horizion_version
# cd $horizion_version

filename="gcc-ubuntu-9.3.0-2024.11-x86_64-aarch64-linux-gnu.tar.gz"

if [ ! -f $filename ]; then
    wget "http://inspurobject.navinfo.com:8009/houyi-mirrors/toolschain/J3/gcc-ubuntu-9.3.0-2024.11-x86_64-aarch64-linux-gnu.tar.gz"
fi

tar -zxvf ${filename} || (echo "Download $filename failed, exit" && rm -rf "appsdk.*" && exit 1)
# rm -rf $filename > /dev/null 2>&1

echo "download succ"
