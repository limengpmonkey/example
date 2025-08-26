#!/bin/bash -e

qnx_version="prebuilt_QHS220"

rootpath=$(
    # cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath

if [ -d ${basepath}/${qnx_version} ];then
    echo ${qnx_version} "already exists"
    exit 0;
fi

cd $basepath

filename=${basepath}/"prebuilt_QHS220.tar.gz"

if [ ! -f $filename ]; then
    wget "http://inspurobject.navinfo.com:8009/houyi-mirrors/as-houyi_third-party/qnx/prebuilt_QHS220.tar.gz"
    # wget "http://inspurobject.navinfo.com:8009/houyi-mirrors/as-houyi_third-party/qnx/qnx710.tar.gz"
    # wget "http://inspurobject.navinfo.com:8009/houyi-mirrors/as-houyi_third-party/qnx/prebuilt_QHS220.tar.gz"
fi

# tar -zxvf ${filename} || (echo "Download $filename failed, exit" && rm -rf "qnx710.*" && exit 1)
tar -zxvf ${filename} || (echo "Download $filename failed, exit" && exit 1)
cp prebuilt_QHS220/host/linux/x86_64/usr/bin/aarch64-unknown-nto-qnx7.1.0-ld  prebuilt_QHS220/host/linux/x86_64/usr/bin/ld
# cp prebuilt_QHS220/target/qnx7/usr/include/aarch64le/python3.8/pyconfig.h prebuilt_QHS220/target/qnx7/usr/include/python3.8/

echo "download succ"
