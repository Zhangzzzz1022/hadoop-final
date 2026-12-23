#!/usr/bin/env bash
# 启动 HDFS 与 YARN（在 node1 以 hadoop 用户执行）
set -euo pipefail
HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export HADOOP_HOME
export PATH="$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

start-dfs.sh
start-yarn.sh

echo "== jps (node1) =="
jps
for n in node2 node3; do
  echo "== jps ($n) =="
  ssh -o BatchMode=yes "$n" 'jps'
done
echo "HDFS Web UI: http://node1:9870    YARN Web UI: http://node1:8088"
