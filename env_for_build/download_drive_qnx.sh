#!/bin/bash -e

drive_qnx="drive_qnx"

rootpath=$(
    cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/toolchain

echo ${basepath}

if [ -d ${basepath}/${drive_qnx} ];then
    echo ${drive_qnx} "already exists"
    exit 0;
fi

cd $basepath
mkdir ${drive_qnx}

filename="drive_qnx.tar.gz"

if [ ! -f $filename ]; then
    wget "https://s3-davinci-inter.didistatic.com/houyi-mirrors/as-houyi_third-party/drive_qnx/drive_qnx.tar.gz"
fi

tar -zxvf ${filename} -C ${drive_qnx} || (echo "Download $filename failed, exit" && rm -rf ${drive_qnx} && exit 1)

echo "download succ"
