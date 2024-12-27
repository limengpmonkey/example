#!/bin/bash -e

qnx_qcom_folder="qnx_qcom"

rootpath=$(
    cd $(dirname $0)/../..
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/toolchain

echo ${basepath}

if [ -d ${basepath}/${qnx_qcom_folder} ];then
    echo ${qnx_qcom_folder} "already exists"
    exit 0;
fi

cd $basepath
mkdir ${qnx_qcom_folder}

filename="qcom-sdk-v0.2.tar.gz"

if [ ! -f $filename ]; then
    wget "http://inspurobject.navinfo.com:8009/houyi-mirrors/as-houyi_third-party/qcom/qcom-sdk-v0.2.tar.gz"
fi

tar -zxvf ${filename} -C ${qnx_qcom_folder} || (echo "Download $filename failed, exit" && rm -rf ${qnx_qcom_folder} && exit 1)

echo "download succ"
