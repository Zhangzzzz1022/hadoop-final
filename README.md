# Docker 容器化（阶段④ 拓展）

- 镜像：`apache/hadoop:3.3.6`
- 网络：`hadoop-lab-net`
- Compose 启动的 5 个容器（`docker compose up -d` 后 `compose ps` 显示 Up）：
  - `hadoop-lab-resourcemanager-1`（服务 resourcemanager，宿主机端口 18088→8088）
  - `hadoop-lab-namenode-1`（服务 namenode）
  - `hadoop-lab-datanode-1`（服务 datanode，宿主机端口 19864→9864）
  - `hadoop-lab-nodemanager-1`（服务 nodemanager，宿主机端口 18042→8042）
  - `hadoop-lab-historyserver-1`（服务 historyserver）
- 相关截图：`evidence/bonus_ha_docker/` 图 5-51～5-53（`compose up -d` 与 `compose ps`）。
- 说明：完整 `docker-compose.yml` 以 node0 的 compose 目录实际文件为准；上表端口为 `compose ps` 截图中可见的映射，其余端口未在截图中完整显示。
