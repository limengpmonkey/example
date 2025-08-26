#!/bin/bash -e

qnx_version=$1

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

filename="${qnx_version}.tar.gz"

if [ ! -f $filename ]; then
    echo "sdp downloading......"
    wget "https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/buildEnv/qnx/${qnx_version}.tar.gz" > /dev/null 2>&1 
fi

echo "sdp installing ......"
tar -zxvf ${filename} > /dev/null 2>&1 || (echo "Download $filename failed, exit" && rm -rf "qnx*.*" && exit 1)
# cp ${qnx_version}/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx7.1.0-ld  ${qnx_version}/host/linux/x86_64/usr/bin/ld
rm -rf $filename

cd ..
#echo "license install ......"
#if [ ! -f ".qnx" ]; then
#    rm -rf .qnx
#    wget "https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/buildEnv/qnx/qnxLicense/.qnx.zip" > /dev/null 2>&1 
#    unzip .qnx.zip > /dev/null 2>&1 
#    rm -rf .qnx.zip
#fi
echo "download succ"
