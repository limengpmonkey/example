#!/bin/bash -e

horizion_version="arm-gnu-toolchain-12.2.rel1-x86_64-aarch64-none-linux-gnu"

rootpath=$(
    # cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/appsdk

if [ -d ${basepath}/toolchain/${horizion_version} ];then
    echo ${horizion_version} "already exists"
    exit 0;
fi
mkdir $basepath
cd $basepath

filename="AppSDK.tar.gz"

if [ ! -f $filename ]; then
    wget "http://inspurobject.navinfo.com:8009/houyi-mirrors/horizon/j6e/AppSDK.tar.gz" > /dev/null 2>&1       
fi

tar -zxvf ${filename} || (echo "Download $filename failed, exit" && rm -rf "AppSDK.*" && exit 1)

echo "J6E sdk handle ...."
rm -rf AppSDK.tar.gz > /dev/null 2>&1
dpkg-deb -x ./appuser/rootfs-sdk*.deb ./ > /dev/null 2>&1
dpkg-deb -x ./appuser/hbrootfs-sdk*.deb ./ > /dev/null 2>&1
dpkg-deb -x ./toolchain/aarch64-linux-hb-*.deb ./toolchain > /dev/null 2>&1
rm -rf ./appuser > /dev/null 2>&1
rm -rf ./toolchain/aarch64-linux-hb-*.deb > /dev/null 2>&1

echo "download succ"
