#!/bin/bash -e

qnx_version="qnx700-j01"

rootpath=$(
    # cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/sdp

if [ -d ${basepath}/${qnx_version} ];then
    echo ${qnx_version} "already exists"
    exit 0;
fi

mkdir $basepath
cd $basepath

filename="qnx700-j01.tar.gz"

if [ ! -f $filename ]; then
    echo "sdp downloading......"
    wget "https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/buildEnv/qnx/qnx700-j01.tar.gz" > /dev/null 2>&1 
fi

echo "sdp installing ......"
tar -zxvf ${filename} > /dev/null 2>&1  || (echo "Download $filename failed, exit" && rm -rf "qnx710.*" && exit 1)
# cp host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx7.1.0-ld  host/linux/x86_64/usr/bin/ld
# cp qnx710/target/qnx7/usr/include/aarch64le/python3.8/pyconfig.h qnx710/target/qnx7/usr/include/python3.8/
rm -rf $filename

cd ..
echo "license install ......"
if [ ! -f ".qnx" ]; then
    rm -rf .qnx
    wget "https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/buildEnv/qnx/qnxLicense/.qnx.zip" > /dev/null 2>&1 
    unzip .qnx.zip > /dev/null 2>&1 
    rm -rf .qnx.zip
fi
echo "download succ"
