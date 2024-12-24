#!/bin/bash -e

horizion_version="gcc-ubuntu-9.3.0-2020.03-x86_64-aarch64-linux-gnu"

rootpath=$(
    cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/toolchain/horizon/j5

if [ -d ${basepath}/${horizion_version} ];then
    echo ${qnx_version} "already exists"
    exit 0;
fi

cd $basepath

filename="gcc-ubuntu-9.3.0-2020.03-x86_64-aarch64-linux-gnu.tar.xz"

if [ ! -f $filename ]; then
    wget "https://s3-davinci-inter.didistatic.com/houyi-mirrors/toolschain/J5/gcc-ubuntu-9.3.0-2020.03-x86_64-aarch64-linux-gnu.tar.xz"
fi

tar -xvJf ${filename} || (echo "Download $filename failed, exit" && rm -rf "gcc-ubuntu-9.3.0-2020.03-x86_64-aarch64-linux-gnu.*" && exit 1)
#cp qnx710/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx7.1.0-ld  qnx710/host/linux/x86_64/usr/bin/ld
#cp qnx710/target/qnx7/usr/include/aarch64le/python3.8/pyconfig.h qnx710/target/qnx7/usr/include/python3.8/

echo "download succ"
