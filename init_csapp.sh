#!/bin/bash

# ==========================================
# CSAPP Environment Setup Script for WSL
# Author: Gemini & User
# Description: Automates dependencies, downloads (HTTP),
# directory structure, and extraction for all 9 labs.
# ==========================================

# 设置基础目录变量
BASE_DIR="$HOME/csapp"
SOURCE_DIR="$BASE_DIR/source"
LABS_DIR="$BASE_DIR/labs"
DOCS_DIR="$BASE_DIR/docs"

# 颜色输出函数
echo_green() { echo -e "\033[32m[OK] $1\033[0m"; }
echo_yellow() { echo -e "\033[33m[INFO] $1\033[0m"; }
echo_red() { echo -e "\033[31m[ERROR] $1\033[0m"; }

# 错误中断
set -e

echo_yellow "=== 开始配置 CSAPP 实验环境 ==="

# ------------------------------------------
# 1. 安装系统依赖
# ------------------------------------------
echo_yellow "1. 正在更新源并安装必要依赖 (需要 sudo 权限)..."
sudo apt update -y
# gcc-multilib 是最关键的，用于支持 32 位编译
sudo apt install -y build-essential gcc-multilib gdb valgrind make

echo_green "系统环境安装完成！"

# ------------------------------------------
# 2. 创建目录结构
# ------------------------------------------
echo_yellow "2. 正在创建目录结构..."
mkdir -p "$SOURCE_DIR"
mkdir -p "$LABS_DIR"
mkdir -p "$DOCS_DIR"

echo_green "目录已创建：$BASE_DIR"

# ------------------------------------------
# 3. 下载 Labs 压缩包 (Source)
# 注意：使用 HTTP 协议避免 SSL/DH key 错误
# ------------------------------------------
echo_yellow "3. 开始下载 Lab 源码包 (保存至 source 目录)..."
cd "$SOURCE_DIR"

# 定义下载函数 (URL, 保存文件名)
download_lab() {
    url=$1
    filename=$2
    if [ ! -f "$filename" ]; then
        echo "正在下载 $filename ..."
        wget -q --show-progress -O "$filename" "$url"
    else
        echo "$filename 已存在，跳过下载。"
    fi
}

# 开始批量下载 (URL 全部改为 http)
download_lab "http://csapp.cs.cmu.edu/3e/datalab-handout.tar"    "datalab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/bomblab-handout.tar"    "bomblab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/target1.tar"             "attacklab.tar" # 重命名 target1
download_lab "http://csapp.cs.cmu.edu/3e/cachelab-handout.tar"    "cachelab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/perflab-handout.tar"     "perflab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/shlab-handout.tar"       "shlab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/malloclab-handout.tar"   "malloclab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/proxylab-handout.tar"    "proxylab.tar"
download_lab "http://csapp.cs.cmu.edu/3e/archlab-handout.tar"     "archlab.tar"

echo_green "所有源码包下载完成！"

# ------------------------------------------
# 4. 下载 Writeups (Docs)
# ------------------------------------------
echo_yellow "4. 开始下载 Writeup PDF (保存至 docs 目录)..."
cd "$DOCS_DIR"

download_pdf() {
    url=$1
    filename=$2
    if [ ! -f "$filename" ]; then
        echo "正在下载 $filename ..."
        wget -q --show-progress -O "$filename" "$url"
    else
        echo "$filename 已存在，跳过下载。"
    fi
}

download_pdf "http://csapp.cs.cmu.edu/3e/datalab.pdf"    "datalab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/bomblab.pdf"    "bomblab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/attacklab.pdf"  "attacklab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/cachelab.pdf"   "cachelab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/perflab.pdf"    "perflab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/shlab.pdf"      "shlab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/malloclab.pdf"  "malloclab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/proxylab.pdf"   "proxylab.pdf"
download_pdf "http://csapp.cs.cmu.edu/3e/archlab.pdf"    "archlab.pdf"

echo_green "所有文档下载完成！"

# ------------------------------------------
# 5. 解压与重命名 (Labs)
# ------------------------------------------
echo_yellow "5. 正在解压并整理 Lab 目录..."
cd "$LABS_DIR"

# 辅助函数：解压并重命名 (处理 -handout 后缀)
# 用法: extract_and_rename <tar文件名> <解压后的原始文件夹名> <最终文件夹名>
extract_standard() {
    tar_file="$SOURCE_DIR/$1"
    original_name=$2
    final_name=$3

    if [ ! -d "$final_name" ]; then
        echo "配置 $final_name ..."
        tar xf "$tar_file"
        # 只有当原始名字和最终名字不同时才重命名
        if [ "$original_name" != "$final_name" ]; then
            mv "$original_name" "$final_name"
        fi
    else
        echo "$final_name 已存在，跳过解压。"
    fi
}

# --- 开始解压 ---

# 1. Data Lab
extract_standard "datalab.tar" "datalab-handout" "datalab"

# 2. Bomb Lab
extract_standard "bomblab.tar" "bomblab-handout" "bomblab"

# 3. Attack Lab (解压出来叫 target1)
extract_standard "attacklab.tar" "target1" "attacklab"

# 4. Cache Lab
extract_standard "cachelab.tar" "cachelab-handout" "cachelab"

# 5. Performance Lab (特殊处理：它没有文件夹！)
if [ ! -d "perflab" ]; then
    echo "配置 perflab (特殊解压)..."
    mkdir perflab
    tar xf "$SOURCE_DIR/perflab.tar" -C perflab
else
    echo "perflab 已存在，跳过。"
fi

# 6. Shell Lab
extract_standard "shlab.tar" "shlab-handout" "shlab"

# 7. Malloc Lab
extract_standard "malloclab.tar" "malloclab-handout" "malloclab"

# 8. Proxy Lab
extract_standard "proxylab.tar" "proxylab-handout" "proxylab"

# 9. Architecture Lab
extract_standard "archlab.tar" "archlab-handout" "archlab"

echo_green "所有 Lab 解压并整理完毕！"

# ------------------------------------------
# 6. 结束
# ------------------------------------------
echo ""
echo_green "=== 🎉 CSAPP 环境初始化全部完成！ ==="
echo "工作目录: $LABS_DIR"
echo "文档目录: $DOCS_DIR"
echo "源码备份: $SOURCE_DIR"
echo ""
echo "现在，你可以输入 cd $LABS_DIR/datalab 开始你的第一个实验了！"
