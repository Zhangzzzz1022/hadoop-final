#!/usr/bin/env bash
# 配置分发脚本（阶段③）：把 conf/ 下的文件同步到三台节点的 $HADOOP_HOME/etc/hadoop/
# 用法：
#   ./scripts/deploy.sh            # 只打印将执行的动作（dry-run）
#   ./scripts/deploy.sh --apply    # 实际分发并启动 HDFS/YARN
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CONF_DIR="${CONF_DIR:-$APP_DIR/conf}"
SSH_USER="${SSH_USER:-hadoop}"
HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
TARGET_DIR="${TARGET_DIR:-$HADOOP_HOME/etc/hadoop}"
NODES=("node1" "node2" "node3")
CONF_FILES=("core-site.xml" "hdfs-site.xml" "yarn-site.xml" "mapred-site.xml" "workers" "hadoop-env.sh")

APPLY=0
[ "${1:-}" = "--apply" ] && APPLY=1

run() {
  echo "+ $*"
  [ "$APPLY" -eq 1 ] && "$@"
  return 0
}

for f in "${CONF_FILES[@]}"; do
  [ -f "$CONF_DIR/$f" ] || { echo "缺少配置：$CONF_DIR/$f"; exit 1; }
done

for n in "${NODES[@]}"; do
  echo "== $n =="
  for f in "${CONF_FILES[@]}"; do
    run scp "$CONF_DIR/$f" "${SSH_USER}@${n}:${TARGET_DIR}/$f"
  done
done

echo "== 启动 HDFS / YARN =="
run ssh "${SSH_USER}@node1" "export HADOOP_HOME=$HADOOP_HOME; export PATH=\$HADOOP_HOME/bin:\$HADOOP_HOME/sbin:\$PATH; start-dfs.sh && start-yarn.sh && jps"

if [ "$APPLY" -eq 0 ]; then
  echo
  echo "以上为 dry-run。确认无误后执行： ./scripts/deploy.sh --apply"
fi
