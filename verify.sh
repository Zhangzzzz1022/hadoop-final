#!/usr/bin/env bash
# 只读验证脚本：进程、HDFS 容量/副本、YARN 节点、HDFS 目录
# 在 node1 以 hadoop 用户执行；不修改集群数据。
set -euo pipefail
HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export HADOOP_HOME
export PATH="$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

echo "===== 1. 进程 ====="
jps
for n in node2 node3; do
  echo "-- $n --"
  ssh -o BatchMode=yes "$n" 'jps'
done

echo "===== 2. HDFS 概要 ====="
hdfs dfsadmin -report 2>/dev/null | grep -E "Name:|Hostname:|Live datanodes|Dead datanodes|DFS Remaining|DFS Used%" || true

echo "===== 3. YARN 节点 ====="
yarn node -list 2>/dev/null || true

echo "===== 4. HDFS 根目录与 /output ====="
hdfs dfs -ls / 2>/dev/null || true
hdfs dfs -ls /output 2>/dev/null || true

echo "===== 5. 若已建 /verify/rep3.txt，执行 fsck ====="
if hdfs dfs -test -e /verify/rep3.txt 2>/dev/null; then
  hdfs fsck /verify/rep3.txt -files -blocks -locations 2>/dev/null | head -40 || true
else
  echo "/verify/rep3.txt 不存在，跳过 fsck"
fi

echo "===== Web UI ====="
echo "HDFS : http://node1:9870"
echo "YARN : http://node1:8088"
