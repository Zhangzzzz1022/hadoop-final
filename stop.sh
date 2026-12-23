#!/usr/bin/env bash
# 停止 HDFS 与 YARN（在 node1 以 hadoop 用户执行）
set -euo pipefail
HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export HADOOP_HOME
export PATH="$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

stop-yarn.sh
stop-dfs.sh

echo "== jps =="
for n in node1 node2 node3; do
  echo "-- $n --"
  if [ "$n" = "$(hostname -s)" ]; then jps || true; else ssh -o BatchMode=yes "$n" 'jps' || true; fi
done
