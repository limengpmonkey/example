#!/bin/bash -e

qnx_cuda_folder="qnx_cuda"

rootpath=$(
    cd $(dirname $0)/../..
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/toolchain

echo ${basepath}

if [ -d ${basepath}/${qnx_cuda_folder} ];then
    echo ${qnx_cuda_folder} "already exists"
    exit 0;
fi

cd $basepath
mkdir ${qnx_cuda_folder}

filename="release_qnx_11.4.tar.gz"

if [ ! -f $filename ]; then
    wget "https://s3-davinci-inter.didistatic.com/houyi-mirrors/as-houyi_third-party/cuda/release_qnx_11.4.tar.gz"
fi

tar -zxvf ${filename} -C ${qnx_cuda_folder} || (echo "Download $filename failed, exit" && rm -rf ${qnx_cuda_folder} && exit 1)

echo "download succ"
