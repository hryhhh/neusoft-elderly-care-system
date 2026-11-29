# 安养智联（NexusCare）启动文档

本文面向第一次拿到本项目的开发者，目标是：**从零开始，在本机把整套系统跑起来，并在浏览器中登录成功**。

整个系统由三部分组成：

| 部分 | 技术 | 说明 |
| --- | --- | --- |
| 前端 | Vue 3 + Vite + Element Plus | 端口 `5173`，开发模式下 `/api` 请求自动代理到网关 |
| 后端 | Java 17 + Spring Boot 3.3.5 + Spring Cloud（Maven 多模块） | 网关统一入口 `8080`，共 11 个可运行服务 |
| 基础设施 | MySQL 8 / Nacos 2.3 / RabbitMQ 3.13 / Redis 7 | 通过 Docker Compose 启动 |

```text
浏览器 ──► 前端 Vite (:5173)
              │  /api 反向代理
              ▼
         Spring Cloud Gateway (:8080)
              │ 经 Nacos (:8848) 发现服务
    ┌─────────┼─────────┬─────────┬──────────┐
   auth     customer   nursing    meal  …   ai
    └─────────┴─────────┴─────────┴──────────┘
                        │
        MySQL(:3306)  RabbitMQ(:5672)  Redis(:6379)
```

---

## 1. 环境准备

### 1.1 软件要求

| 工具 | 版本要求 | 用途 | 检查命令 |
| --- | --- | --- | --- |
| Docker Desktop（含 Compose V2） | 4.x+ | 启动中间件与后端容器 | `docker compose version` |
| JDK | 17（推荐 Temurin） | 仅「本地 IDE 启动后端」时需要 | `java -version` |
| Maven | 3.8+ | 仅「本地 IDE 启动后端」时需要 | `mvn -v` |
| Node.js | 18+（建议 20 LTS） | 运行前端 | `node -v` |
| npm | 随 Node.js 安装 | 前端依赖管理 | `npm -v` |

> 只想用 Docker 一键启动的话，**只需要 Docker 和 Node.js**，不需要本机装 JDK / Maven（后端构建在 Docker 容器内完成）。

### 1.2 硬件与系统要求

- 内存：**8 GB 及以上**（Docker 需分配 6 GB+；整套共 15 个容器，后端每个 `-Xmx512m`）。
- 磁盘：预留 10 GB+（镜像 + Maven 依赖缓存 + 数据卷）。
- 启动前确保 Docker Desktop 正在运行。

### 1.3 端口占用检查

以下端口会被使用，若被其他程序占用请先释放或修改配置：

```text
3306  MySQL        5672  RabbitMQ (AMQP)     8848  Nacos
8080  后端网关      15672 RabbitMQ 管理界面   5173  前端开发服务器
```

> 注：`docker/docker-compose.override.yml` 刻意去除了 Redis 的宿主机端口映射（Redis 当前业务未使用，仅容器内部可用），所以本机 `6379` 被占用也不影响启动。

---

## 2. 拉取代码

```bash
git clone <本项目的仓库地址>
cd neusoft-elderly-care-system
```

---

## 3. 方式一：Docker 一键启动（推荐）

一条命令启动 MySQL、Redis、RabbitMQ、Nacos 和全部 11 个后端服务，前端单独用 npm 启动。

### 3.1 配置环境变量

Compose 从 `docker/` 目录读取 `.env` 文件，首次使用需从模板复制：

```bash
cd docker

# macOS / Linux
cp .env.example .env

# Windows PowerShell
Copy-Item .env.example .env
```

模板里的默认值（MySQL 密码 `123456`、RabbitMQ `guest/guest`、Nacos `nacos/nacos`）即可支撑本地演示，**不修改也能启动**；AI 大模型密钥见[第 6 节](#6-ai-功能配置可选)，不配置只影响 AI 功能，其余功能正常。

### 3.2 启动后端与中间件

仍在 `docker/` 目录下：

```bash
docker compose up -d --build
```

> **首次启动说明**
> - `--build` 会在容器内执行 Maven 构建全部后端模块，耗时约 10–20 分钟（取决于网络），之后再次启动走缓存，速度很快。
> - MySQL 容器首次初始化时会自动执行 `docker/mysql/init/` 下的全部 SQL（建库、建表、导入演示数据）。
> - 初始化脚本**只在数据卷为空时执行一次**。之后想重置数据，见[第 7 节](#7-日常操作速查)。

启动后观察状态（约 2–5 分钟后全部就绪）：

```bash
docker compose ps          # 15 个容器应为 Up / healthy
docker compose logs -f gateway   # 看到 "Netty started on port 8080" 即网关就绪
```

也可以用项目根目录提供的快捷命令（效果相同，自动带上 override 文件）：

```bash
# 回到项目根目录执行
npm run docker:up      # 启动（含 --build）
npm run docker:ps      # 查看状态
npm run docker:logs    # 跟踪日志
npm run docker:health  # 运行 docker/healthcheck.sh 健康检查脚本
```

### 3.3 启动前端

另开一个终端，在项目根目录：

```bash
cd frontend
npm install
npm run dev
```

看到 `Local: http://localhost:5173/` 即启动成功。Vite 已把 `/api` 代理到 `http://localhost:8080`，**前端无需任何额外配置**。

### 3.4 登录系统

浏览器打开 `http://localhost:5173`，使用**手机号 + 密码**登录（初始化数据自带演示账号，密码均为 `123456`）：

| 角色 | 手机号 | 可访问范围 |
| --- | --- | --- |
| 系统管理员 | `13800000000` | 全部模块、用户管理 |
| 健康管家 | `13800000001` | 老人档案、入住、服务、膳食、护理与运营 |
| 普通客户 | `13800000002` | 个人相关档案、膳食、外出与服务信息 |
| 护士 | `13900000111` | 护理相关功能 |

### 3.5 启动成功的判断标准

逐项核对（全部通过即可开始使用 / 联调）：

| 检查项 | 地址 / 命令 | 预期结果 |
| --- | --- | --- |
| 容器状态 | `docker compose ps` | 全部 `Up`，关键容器带 `(healthy)` |
| 网关健康 | `curl http://localhost:8080/actuator/health` | `{"status":"UP"}` |
| Nacos 控制台 | `http://localhost:8848/nacos`（`nacos` / `nacos`） | 服务列表里能看到各微服务实例 |
| RabbitMQ 控制台 | `http://localhost:15672`（`guest` / `guest`） | 能登录 |
| 接口文档 | `http://localhost:8080/doc.html` | Knife4j 页面正常打开 |
| 前端页面 | `http://localhost:5173` | 出现登录页，且演示账号能登录 |

---

## 4. 方式二：本地 IDE 启动后端（开发调试用）

适合需要打断点、改代码热验证的场景。思路：**中间件用 Docker，后端服务在 IDE（如 IntelliJ IDEA）里跑**。

### 4.1 只启动中间件

```bash
cd docker
docker compose up -d mysql rabbitmq nacos
```

MySQL 同样会自动完成建库和演示数据导入（数据卷为空时）。

### 4.2 数据库说明（使用自己的 MySQL 时）

如果不想用 Docker 里的 MySQL，而是连本机自装的 MySQL 8：

1. 创建数据库 `neusoft_elderly_care`（`utf8mb4` 字符集）；
2. 导入根目录 `database/neusoft_elderly_care.sql`（含表结构和演示数据）。

用 Docker MySQL 则跳过此步。

### 4.3 构建后端

```bash
cd backend
mvn clean package -DskipTests
```

或直接把 `backend/pom.xml` 作为 Maven 项目导入 IDEA，等待依赖下载完成。

### 4.4 运行服务

各模块的启动类为 `*Application.java`（如 `elderlycare-gateway` 的 `GatewayApplication`）。**建议先启动网关，再启动 `auth` 和需要的业务服务**；每个服务启动后自动注册到 Nacos。

不配置任何环境变量时，服务默认连接本机中间件（配置位于 `backend/elderlycare-common/src/main/resources/application-common.yml`）：

| 默认项 | 值 |
| --- | --- |
| Nacos | `127.0.0.1:8848`，账号 `nacos` / `nacos` |
| MySQL | `localhost:3306/neusoft_elderly_care`，`root` / `123456` |
| RabbitMQ | `localhost:5672`，`guest` / `guest` |

如需覆盖，通过环境变量设置（IDEA 的 Run Configuration → Environment variables）：

| 变量 | 作用 | 示例 |
| --- | --- | --- |
| `NACOS_ADDR` | Nacos 地址 | `127.0.0.1:8848` |
| `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` | MySQL 连接信息 | 自定义主机或密码 |
| `RABBITMQ_HOST` / `RABBITMQ_PORT` | RabbitMQ 地址 | `localhost` / `5672` |
| `JWT_SECRET` | JWT 签名密钥 | 生产必须设置强密钥 |
| `AI_API_KEY` / `AI_BASE_URL` / `AI_MODEL` | 大模型接入 | 见第 6 节 |

> 提示：本地模式**不要**激活 `docker` profile（那是给容器内服务用的，会把连接地址指向 `mysql`、`nacos` 等容器名）。

### 4.5 验证

与 3.5 节相同：网关 `8080`、Nacos 控制台出现实例、前端能登录即成功。

---

## 5. 服务与端口总览

### 基础设施（Docker）

| 服务 | 容器名 | 宿主机端口 | 控制台 / 凭据 |
| --- | --- | --- | --- |
| MySQL 8.0 | `elderlycare-mysql` | 3306 | 库：`neusoft_elderly_care`、`nacos_config` |
| Nacos 2.3.2 | `elderlycare-nacos` | 8848 | `http://localhost:8848/nacos`，`nacos` / `nacos` |
| RabbitMQ 3.13 | `elderlycare-rabbitmq` | 5672 / 15672 | `http://localhost:15672`，`guest` / `guest` |
| Redis 7 | `elderlycare-redis` | （不对宿主机映射） | 当前业务未使用 |

### 后端微服务

| 模块 | 端口 | 职责 |
| --- | ---: | --- |
| `elderlycare-gateway` | 8080 | API 网关、路由、跨域（**唯一对外入口**） |
| `elderlycare-auth` | 8081 | 登录、注册、JWT 签发 |
| `elderlycare-customer` | 8082 | 老人档案与文件上传 |
| `elderlycare-bed` | 8083 | 床位管理 |
| `elderlycare-checkin` | 8084 | 入住、退住、外出登记 |
| `elderlycare-meal` | 8085 | 膳食计划与日历 |
| `elderlycare-service` | 8086 | 服务项目与购买记录 |
| `elderlycare-nursing` | 8087 | 护理级别、记录与区域 |
| `elderlycare-dashboard` | 8088 | 运营仪表盘聚合 |
| `elderlycare-user` | 8089 | 用户与角色管理 |
| `elderlycare-ai` | 8090 | RAG、对话、健康评估等 AI 能力 |

> Docker 模式下只有网关映射了宿主机端口（8080），其余服务走容器网络，由网关经 Nacos 转发。

---

## 6. AI 功能配置（可选）

AI 服务（运营问答、护理记录质检、入住风险评估、关怀摘要、家属沟通摘要）需要一个兼容 OpenAI 协议的大模型接口。在 `.env` 中配置：

```bash
LLM_API_KEY=sk-xxxxxxxx          # 你的 API Key（示例为阿里云百炼工作区 sk-ws- 开头）
LLM_BASE_URL=https://.../compatible-mode/v1   # 兼容模式地址，带不带 /v1 均可
LLM_MODEL=glm-5.3                # 模型名
EMBEDDING_MODEL=text-embedding-v4 # 可选；留空时 RAG 自动降级为哈希向量检索
```

Compose 会将其映射为 AI 服务的 `AI_API_KEY` / `AI_BASE_URL` / `AI_MODEL` / `AI_EMBEDDING_MODEL`。**不配置时系统其余功能完全正常**，仅 AI 相关入口不可用或结果受限；本地 IDE 跑后端时直接给 AI 服务设置 `AI_API_KEY` 等环境变量即可。

修改 `.env` 后需要重建 AI 容器生效：`docker compose up -d --force-recreate ai`。

---

## 7. 日常操作速查

以下命令在 `docker/` 目录执行（或用根目录 `npm run docker:*` 快捷命令）：

```bash
docker compose ps                     # 查看状态
docker compose logs -f gateway        # 看某个服务日志（服务名即 compose 里的名字）
docker compose restart auth           # 重启某个服务
docker compose stop                   # 停止（保留容器与数据）
docker compose up -d                  # 再次启动
docker compose down                   # 停止并删除容器（保留数据卷）
docker compose down -v                # ⚠️ 停止并删除数据卷，演示数据全部清空
```

**重置演示数据**：初始化 SQL 只在数据卷 `elderlycare-mysql-data` 为空时执行。需要重新初始化时，确认数据可以丢弃后执行 `docker compose down -v`，再 `docker compose up -d` 即可。

**改了后端代码后**：`docker compose up -d --build` 重新构建镜像并滚动更新（Docker 有分层缓存，通常只需重编变化模块）。

---

## 8. 常见问题（FAQ）

### 端口被占用导致容器起不来

报错含 `address already in use` / `port is already allocated` 时，按 1.3 节排查占用进程（`lsof -i:<端口>` 或 `netstat -ano`），停掉冲突程序后 `docker compose up -d` 重试。

### MySQL 数据没有初始化 / 想重新导入

初始化脚本只在**空数据卷**时执行。若曾用同名数据卷启动过，脚本不会重复跑。重置方法见第 7 节（会清空数据）。

### Nacos 控制台里没有服务实例

1. 确认 Nacos 容器健康：`docker compose ps` 中 nacos 应为 healthy；
2. 看对应后端服务日志有没有注册成功 / 连接 Nacos 失败的报错；
3. 注意地址差异：Docker 模式下服务连 `nacos:8848`，本地 IDE 模式默认 `127.0.0.1:8848`，不要混用（本地跑服务却激活了 docker profile 会连不上）。

### 前端打开后提示网络错误 / 登录失败

前端依赖网关：先确认 `curl http://localhost:8080/actuator/health` 返回 UP，再看 `docker compose logs -f gateway`。网关未就绪时（首次启动约需 1–2 分钟）登录会失败，稍等重试。

### 后端容器反复重启

多数是依赖的 Nacos / MySQL 尚未就绪或内存不足。`docker compose logs -f <服务名>` 看具体报错；内存不足时调低 compose 里各服务的 `JAVA_OPTS`（如 `-Xmx256m`），或关闭暂时不用的服务（`docker compose stop meal service …`）。

### 首次 `--build` 时 Maven 下载依赖很慢 / 失败

容器内构建走 Maven 中央仓库，网络受限时可重试，或为 Docker 构建配置代理 / 镜像源（`backend/maven-settings.xml` 已预留，可写入镜像配置后按需挂载进构建容器）。

### AI 功能报错或不可用

未配置 `LLM_API_KEY` 时属预期行为（见第 6 节）；配置了仍报错时检查 Key 是否有效、`LLM_BASE_URL` 是否为兼容模式地址，并重建 ai 容器使配置生效。

---

## 9. 更多文档

- [README.md](README.md) — 项目背景、功能清单、权限矩阵、接口路由
- [DEPLOY.md](DEPLOY.md) — 云服务器部署指南（含生产编排 `docker/docker-compose.prod.yml`）
- [postman/](postman/) — 接口调试集合（网关前缀 `/api`）
- [database/](database/) — 独立导入用的业务库脚本
- [default.md](default.md) — 项目需求规格说明书
