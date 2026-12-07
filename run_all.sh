#!/bin/bash
# 一键复现脚本：启动 Redis -> 清空旧数据 -> 执行全部命令
# 用法：bash run_all.sh
cd "$(dirname "$0")"

# 1. 启动 Redis（读取当前目录的 redis.conf，用 --daemonize yes 后台运行）
redis-server ./redis.conf --daemonize yes --logfile ./redis.log
sleep 1

# 2. 清空旧数据，保证每次运行结果一致
redis-cli -a 123456 --no-auth-warning FLUSHALL > /dev/null

# 3. 执行全部命令（命令与输出直接打印到屏幕）
bash commands.sh 2>&1
