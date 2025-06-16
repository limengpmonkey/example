#!/bin/bash -e

sa8625_version="oecore-x86_64-aarch64-toolchain-nodistro.0.sh"
sdkpakcage="PNexus_V00_Aarm64_Fxauto_qcom_sa8620_snapdragon-auto-hgy-4-1-6-0_C_B2_NSYS-8620-SOC-SDK_D2025.0612.153135_SDK.tar.gz"

rootpath=$(
    # cd $(dirname $0)/../../
    pwd
)
echo "rootpath: $rootpath"

basepath=$rootpath/sdk
tempfolder=$rootpath/temp

if [ -d ${basepath} ]; then
    echo ${sa8625_version} "already exists"
    exit 1
fi


if [ ! -f $sdkpakcage ]; then
    echo "sdk download...."
    wget "https://ads-mirror.tos-cn-beijing-selfdrive.volces.com/buildEnv/linux/sa8620/${sdkpakcage}" > /dev/null 2>&1       

fi

mkdir -p $tempfolder
if ! tar -xzf ${sdkpakcage} -C "$tempfolder"; then
    echo "unzip failed"
    rm -rf $tempfolder
    exit 1
fi

find . -type f -name ${sa8625_version} -exec cp {} . \;

rm -rf $tempfolder
rm -rf $sdkpakcage

mkdir $basepath

sudo chmod a+x ./${sa8625_version}

sudo apt-get update && sudo apt-get install locales -y > /dev/null 2>&1
sudo locale-gen en_US.UTF-8
sudo update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

echo $LD_LIBRARY_PATH
unset LD_LIBRARY_PATH
./${sa8625_version} -y -d ${basepath}

# source /apollo/src/sdk/environment-setup-aarch64-oe-linux

# export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:"/usr/local/nvidia/lib:/usr/local/nvidia/lib64"
# echo $LD_LIBRARY_PATH
rm -rf ./${sa8625_version}

echo "download succ"
