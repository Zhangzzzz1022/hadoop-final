# conf/ 说明

- `core-site.xml`、`hdfs-site.xml`、`yarn-site.xml`、`mapred-site.xml`、`hadoop-env.sh`、`workers`：**阶段③最终三节点集群**（Hadoop 3.3.4，node1 192.168.10.128 / node2 192.168.10.132 / node3 192.168.10.133，安装目录 `/usr/local/hadoop`）的原文配置，与报告第 2 章一致。
- 三台 XML 与 `workers` 由 node1 编辑后 `scp` 分发到 node2、node3；`hadoop-env.sh` 的 `JAVA_HOME` 按各节点实际 JDK 路径确认。
- 高可用（HA）阶段（阶段④）新增的 `dfs.nameservices`、`dfs.namenode.rpc-address.*`、`dfs.namenode.shared.edits.dir`、`dfs.ha.automatic-failover.enabled`、`ha.zookeeper.quorum`、`yarn.resourcemanager.ha.*` 等配置键及作用见报告 2.8 节表 2-3，完整 XML 以阶段④ node0 上实际使用的 `hdfs-site.xml`、`yarn-site.xml` 为准。
- Docker 容器化阶段使用 `apache/hadoop:3.3.6` 镜像与 Compose 管理，容器清单及端口见 `docker/README.md`。
