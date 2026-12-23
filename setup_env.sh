#!/usr/bin/env bash
# 环境准备脚本（阶段③：node1/node2/node3，Hadoop 3.3.4）
# 按报告 1.5 / 1.6 / 1.7 的命令整理；执行前请核对 IP、网卡名与 JDK 路径。
set -euo pipefail

NODE_NAMES=("node1" "node2" "node3")
NODE_IPS=("192.168.10.128" "192.168.10.132" "192.168.10.133")
SSH_USER="${SSH_USER:-hadoop}"
HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
JDK_PATH="${JDK_PATH:-/usr/lib/jvm/java-1.8.0-openjdk-1.8.0.412.b08-1.el7_9.x86_64}"
MARK_BEGIN="# >>> hadoop-lab hosts begin"
MARK_END="# <<< hadoop-lab hosts end"

usage() {
  cat <<'USAGE'
用法：
  sudo ./setup_env.sh hosts       在每台节点以 root 执行：写入 /etc/hosts（幂等）
  sudo ./setup_env.sh hostname    以 root 执行：按本机 IP 反查并设置主机名
  ./setup_env.sh ssh              以 hadoop 用户执行：生成密钥并分发到三台（会提示输入密码）
  ./setup_env.sh check            检查 hostname / hosts / java / jps / hadoop version
USAGE
}

configure_hosts() {
  [ "$(id -u)" -eq 0 ] || { echo "请用 root 执行：sudo $0 hosts"; exit 1; }
  cp /etc/hosts "/etc/hosts.bak.$(date +%Y%m%d%H%M%S)"
  sed -i "/${MARK_BEGIN}/,/${MARK_END}/d" /etc/hosts
  {
    echo "$MARK_BEGIN"
    for i in "${!NODE_NAMES[@]}"; do
      echo "${NODE_IPS[$i]} ${NODE_NAMES[$i]}"
    done
    echo "$MARK_END"
  } >> /etc/hosts
  echo "[/etc/hosts]"
  grep -A"$(( ${#NODE_NAMES[@]} + 1 ))" -F "$MARK_BEGIN" /etc/hosts
}

configure_hostname() {
  [ "$(id -u)" -eq 0 ] || { echo "请用 root 执行：sudo $0 hostname"; exit 1; }
  local ip name=""
  ip=$(hostname -I | awk '{print $1}')
  for i in "${!NODE_IPS[@]}"; do
    [ "${NODE_IPS[$i]}" = "$ip" ] && name="${NODE_NAMES[$i]}"
  done
  [ -n "$name" ] || { echo "本机 IP $ip 不在脚本清单内，请先修改 NODE_IPS"; exit 1; }
  hostnamectl set-hostname "$name"
  echo "本机主机名已设置为 $name"
}

setup_ssh() {
  [ "$(id -u)" -ne 0 ] || { echo "请以 hadoop 用户（普通用户）执行，不要用 root"; exit 1; }
  if [ ! -f "$HOME/.ssh/id_rsa" ]; then
    ssh-keygen -t rsa -P "" -f "$HOME/.ssh/id_rsa"
  else
    echo "已存在 $HOME/.ssh/id_rsa，跳过生成"
  fi
  for n in "${NODE_NAMES[@]}"; do
    echo "==> ssh-copy-id ${SSH_USER}@${n}"
    ssh-copy-id -o StrictHostKeyChecking=accept-new "${SSH_USER}@${n}"
  done
  for n in "${NODE_NAMES[@]}"; do
    echo "==> 测试 ${SSH_USER}@${n}"
    ssh -o BatchMode=yes -o ConnectTimeout=5 "${SSH_USER}@${n}" 'hostname && echo SSH_OK'
  done
}

check_env() {
  echo "== hostname / ip =="; hostname; hostname -I
  echo "== hosts =="; grep -E 'node[0-9]' /etc/hosts || true
  echo "== java =="; command -v java && java -version 2>&1 | head -3 || true
  echo "== jps =="; command -v jps && jps || echo "jps 不存在：确认安装的是 java-1.8.0-openjdk-devel"
  echo "== hadoop =="; [ -x "$HADOOP_HOME/bin/hadoop" ] && "$HADOOP_HOME/bin/hadoop" version | head -3 || echo "未找到 $HADOOP_HOME/bin/hadoop"
  echo "== JAVA_HOME 建议值 =="; echo "$JDK_PATH"
}

case "${1:-}" in
  hosts)    configure_hosts ;;
  hostname) configure_hostname ;;
  ssh)      setup_ssh ;;
  check)    check_env ;;
  *)        usage ;;
esac
