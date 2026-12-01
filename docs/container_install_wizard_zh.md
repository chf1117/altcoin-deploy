# Docker Compose + 向导部署（B 方案）

本方案目标：
- 运行环境容器化（不依赖 systemd）
- 包含 backend + admin（以及 backend 内部启动的 ops-health / ops-supervisor）
- 首次部署由向导收集必要配置并自动启动

> 说明：本方案不包含反向代理；你可后续自行用 Caddy/Nginx 接入 HTTPS。

---

## 1. 目录与文件

- `deploy/container/Dockerfile`
- `deploy/container/docker-compose.yml`
- `deploy/container/install-wizard.sh`
- `deploy/container/manage.sh`
- `deploy/container/compose.env.example`

向导会生成（含敏感信息）：
- `deploy/container/compose.env`

运行时持久化目录（默认）：
- `/opt/altcoin-runtime/backend/`
  - `data/`
  - `logs/`
  - `rules/`
  - `.env.local`
- `/opt/altcoin-runtime/admin/`

---

## 2. 首次安装

在 `altcoin` 仓库目录执行：

```bash
bash deploy/container/install-wizard.sh
```

向导会：
1. 检查 `docker compose`
2. 询问代码目录、运行目录、端口、管理员账号、密钥/RPC
3. 生成后端 `.env.local` 与 `deploy/container/compose.env`
4. 构建镜像并 `up -d`
5. 输出状态与访问地址

---

## 3. 日常运维

```bash
# 查看状态
bash deploy/container/manage.sh status

# 看日志
bash deploy/container/manage.sh logs

# 重启
bash deploy/container/manage.sh restart

# 停止
bash deploy/container/manage.sh stop

# 启动
bash deploy/container/manage.sh start
```

---

## 4. 更新代码后重部署

```bash
git pull --ff-only
bash deploy/container/manage.sh stop
docker compose --env-file deploy/container/compose.env -f deploy/container/docker-compose.yml build
bash deploy/container/manage.sh start
```

---

## 5. 迁移到新服务器

最小迁移集合：
1. 两个代码目录：`altcoin`、`altcoin-admin`
2. 运行时目录：`/opt/altcoin-runtime`（或你自定义的 `RUNTIME_ROOT`）

新机步骤：
1. 安装 Docker + Compose
2. 放置两份代码目录
3. 拷贝运行时目录
4. 在 `altcoin` 执行 `bash deploy/container/manage.sh start`

如果不拷贝运行时目录，则在新机重新运行向导并重新输入密钥。

---

## 6. 兼容性说明（含 Synology DS220+）

- 本方案不依赖 systemd，适合 DSM 的 Container Manager 场景。
- 只要支持 `docker compose` 且 CPU 架构兼容（DS220+ 为 x86_64），可直接迁移。
