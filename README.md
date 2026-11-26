# 东软颐养中心管理系统

> 面向养老机构的运营管理平台，覆盖老人档案、床位、出入登记、膳食、护理、服务、运营看板与 AI 智能辅助等日常工作场景。

[![Java](https://img.shields.io/badge/Java-17-007396?logo=openjdk&logoColor=white)](https://openjdk.org/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.3.5-6DB33F?logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Vue](https://img.shields.io/badge/Vue-3.5-4FC08D?logo=vuedotjs&logoColor=white)](https://vuejs.org/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)

## 项目概览

养老机构的日常运营往往需要在入住、照护、膳食、服务和人员之间频繁切换。本项目以统一的业务后台为入口，将这些流程集中管理，并通过角色权限控制不同岗位可见、可操作的内容。

- **业务闭环**：从客户建档、床位分配和入住登记，到膳食、护理、服务购买及退住管理。
- **运营可视化**：运营仪表盘聚合客户、床位、入住、护理等关键指标，支持日常巡检和决策。
- **权限清晰**：管理员、健康管家、护士、入住老人四类角色拥有差异化菜单与接口权限。
- **前端高复用**：常规业务列表由配置驱动的通用 CRUD 页面渲染，减少重复页面开发。
- **服务化架构**：Spring Cloud Gateway 统一对外，Nacos 负责服务注册发现，各业务模块可独立演进。
- **AI 辅助能力**：提供智能对话、RAG 检索问答、健康评估与护理方案推荐入口；未配置模型服务时不应将结果用于临床或照护决策。

## 界面展示

<p align="center">
  <img src="neusoft-elderly-care-system/home-page.png" alt="东软颐养中心管理系统登录页" width="100%" />
</p>

<table>
  <tr>
    <td width="50%"><img src="neusoft-elderly-care-system/6.png" alt="运营仪表盘" /><br /><sub>运营仪表盘：关键业务指标与趋势概览</sub></td>
    <td width="50%"><img src="neusoft-elderly-care-system/7.png" alt="客户管理" /><br /><sub>客户管理：老人档案、入住状态与基础信息</sub></td>
  </tr>
  <tr>
    <td><img src="neusoft-elderly-care-system/2.png" alt="膳食管理" /><br /><sub>膳食管理：每日餐单、饮食安排与维护</sub></td>
    <td><img src="neusoft-elderly-care-system/3.png" alt="膳食日历" /><br /><sub>膳食日历：按日期查看餐食计划</sub></td>
  </tr>
  <tr>
    <td><img src="neusoft-elderly-care-system/4.png" alt="护理级别" /><br /><sub>护理管理：护理级别、内容和记录</sub></td>
    <td><img src="neusoft-elderly-care-system/5.png" alt="AI 对话" /><br /><sub>AI 智能服务：对话与知识辅助入口</sub></td>
  </tr>
  <tr>
    <td><img src="neusoft-elderly-care-system/1.png" alt="用户管理" /><br /><sub>用户管理：账号、角色与状态维护</sub></td>
    <td><img src="neusoft-elderly-care-system/9.png" alt="个人信息" /><br /><sub>个人信息：账户资料与密码维护</sub></td>
  </tr>
</table>

## 功能清单

| 业务域 | 功能说明 |
| --- | --- |
| 运营总览 | 统计客户、床位、入住、护理等数据，以图表呈现趋势与分布。 |
| 入住管理 | 管理客户档案、床位状态与床位分配。 |
| 出入登记 | 支持入住登记、退住登记和外出登记，沉淀完整的居住状态变化。 |
| 膳食管理 | 维护早、中、晚餐及饮食说明，并提供日历视图按日期查询。 |
| 服务管理 | 维护服务项目、服务对象和服务购买记录。 |
| 护理管理 | 管理护理级别、护理内容、护理记录与护士负责区域。 |
| 用户与个人中心 | 管理系统账号、角色、账号状态，以及个人资料和密码。 |
| AI 智能服务 | 提供 AI 对话、RAG 检索问答、知识库管理、健康评估、护理方案推荐。 |

## 技术架构

```text
浏览器
  |
  +-- Vue 3 + Vite + Element Plus  (开发环境 :5173)
          |
          +-- /api 反向代理
                    |
              Spring Cloud Gateway (:8080)
                    |
      +-------------+----------------+------------------+
      |             |                |                  |
   认证鉴权      业务微服务        AI 服务          运营仪表盘
      |             |                |                  |
      +-------------+----------------+------------------+
                    |
      +-------------+----------------+------------------+
      |             |                |                  |
    MySQL 8       Nacos 2       RabbitMQ 3          Redis 7
```

### 后端服务

| 模块 | 端口 | 职责 |
| --- | ---: | --- |
| `elderlycare-gateway` | 8080 | API 网关、跨域处理、统一路由 |
| `elderlycare-auth` | 8081 | 登录、注册、JWT 签发与密码维护 |
| `elderlycare-customer` | 8082 | 客户档案与文件上传 |
| `elderlycare-bed` | 8083 | 床位管理、分配和释放 |
| `elderlycare-checkin` | 8084 | 入住、退住、外出登记 |
| `elderlycare-meal` | 8085 | 膳食计划与日历数据 |
| `elderlycare-service` | 8086 | 服务项目、服务对象与购买记录 |
| `elderlycare-nursing` | 8087 | 护理级别、内容、记录与区域 |
| `elderlycare-dashboard` | 8088 | 聚合业务数据并提供运营指标 |
| `elderlycare-user` | 8089 | 用户与角色管理 |
| `elderlycare-ai` | 8090 | RAG、对话、健康评估与护理推荐 |

### 技术选型

| 层级 | 主要技术 |
| --- | --- |
| 前端 | Vue 3、Vite、Vue Router、Pinia、Element Plus、Axios、ECharts |
| 后端 | Java 17、Spring Boot 3.3.5、Spring Cloud、Spring Cloud Alibaba、MyBatis-Plus、OpenFeign |
| 安全 | Spring Security、JWT、BCrypt 密码校验、前后端角色控制 |
| 基础设施 | MySQL 8、Nacos 2.3、RabbitMQ 3.13、Redis 7、Docker Compose、Nginx |
| AI | RAG 检索增强、向量嵌入模型与兼容 Anthropic 协议的大模型接口 |

### 仓库结构

```text
.
├── backend/                         # Maven 多模块后端
│   ├── elderlycare-common/           # 通用实体、鉴权、异常、配置与工具
│   ├── elderlycare-gateway/          # 网关
│   ├── elderlycare-auth/             # 认证服务
│   └── elderlycare-{user,...,ai}/    # 各业务微服务
├── frontend/                         # Vue 3 前端
│   ├── src/views/                    # 业务页面与通用 CrudPage
│   └── src/views/moduleConfig.js     # 配置驱动的字段定义
├── docker/                           # Compose、MySQL 初始化脚本和中间件配置
├── database/                         # 独立导入时使用的业务数据库脚本
├── docs/                             # 部署、数据模型、功能和测试文档
├── postman/                          # 接口测试集合
└── neusoft-elderly-care-system/      # README 界面截图资源
```

## 快速开始

### 1. 环境要求

| 工具 | 建议版本 | 用途 |
| --- | --- | --- |
| Git | 2.30+ | 拉取代码 |
| JDK | 17 | 编译和运行后端 |
| Maven | 3.8+ | 后端依赖与构建 |
| Node.js | 18+ | 运行前端 |
| Docker Desktop | 4.x+ | 启动依赖服务与容器化后端 |

### 2. 拉取代码

```bash
git clone git@github.com:lsh-src/neusoft-elderly-care-system.git
cd neusoft-elderly-care-system
```

### 3. 使用 Docker 启动后端与基础设施

该方式会启动 MySQL、Redis、RabbitMQ、Nacos 以及全部后端微服务。首次构建耗时取决于网络与本地镜像缓存。

```bash
cd docker

# macOS / Linux
cp .env.example .env

# Windows PowerShell 可使用：Copy-Item .env.example .env

# 检查 .env 后启动；首次启动加入 --build
docker compose up -d --build

# 查看运行状态与日志
docker compose ps
docker compose logs -f gateway
```

服务正常后，可以访问：

| 地址 | 说明 |
| --- | --- |
| `http://localhost:8080` | 后端统一网关 |
| `http://localhost:8848/nacos` | Nacos 控制台，默认账号 `nacos` / `nacos` |
| `http://localhost:15672` | RabbitMQ 控制台，默认账号 `guest` / `guest` |

> Docker 首次启动时会执行 `docker/mysql/init/` 中的初始化脚本并导入演示数据。若已存在同名 Docker 数据卷，初始化脚本不会重复执行；需要重新初始化时，请先确认无须保留数据，再自行移除相关数据卷。

### 4. 启动前端

从项目根目录另开一个终端执行：

```bash
cd frontend
npm install
npm run dev
```

打开 `http://localhost:5173`。Vite 已将 `/api` 请求代理到 `http://localhost:8080`，无需额外配置前端接口地址。

### 本地调试后端（不使用后端容器）

仍建议使用 Docker 启动 MySQL、Nacos、RabbitMQ 等中间件，再在 IDE 中分别运行各模块的 `*Application` 启动类；也可先整体构建：

```bash
cd backend
mvn clean package -DskipTests
```

随后先启动 `elderlycare-gateway`、`elderlycare-auth` 和所需业务服务。默认连接信息由 `backend/elderlycare-common/src/main/resources/application-common.yml` 提供，可通过以下环境变量覆盖：

| 变量 | 作用 | 本地默认值 |
| --- | --- | --- |
| `NACOS_ADDR` | Nacos 地址 | `127.0.0.1:8848` |
| `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` | MySQL 连接信息 | 本地 `neusoft_elderly_care` 数据库 / `root` / `123456` |
| `RABBITMQ_HOST` / `RABBITMQ_PORT` | RabbitMQ 地址 | `localhost` / `5672` |
| `JWT_SECRET` | JWT 签名密钥 | 仅限开发环境的默认值 |
| `AI_API_KEY` | 大模型服务密钥 | 未设置时 AI 能力不可用或受限 |

生产环境必须使用独立的强密码、强 JWT 密钥和受控的 AI 密钥，切勿提交 `.env`、生产配置或云端访问凭据。

## 演示账号

初始化数据提供以下账号，密码均为 `123456`。这些账号仅用于本地演示，请勿在公网环境保留默认密码。

| 角色 | 手机号 | 可访问范围 |
| --- | --- | --- |
| 系统管理员 | `13800000000` | 全部模块、用户管理和系统配置类操作 |
| 健康管家 | `13800000001` | 客户、入住、服务、膳食、护理与运营相关功能 |
| 普通客户 | `13800000002` | 个人相关的客户、膳食、外出和服务信息 |
| 护士 | `13900000111` | 护理相关功能及授权的业务信息 |

## API 与接口路由

所有业务接口统一经过网关，以 `/api` 为前缀。主要路由如下：

| 网关路径 | 对应服务 |
| --- | --- |
| `/api/auth/**` | 认证服务 |
| `/api/users/**` | 用户服务 |
| `/api/customers/**`、`/api/upload/**` | 客户与上传服务 |
| `/api/beds/**` | 床位服务 |
| `/api/check-ins/**`、`/api/check-outs/**`、`/api/outings/**` | 出入登记服务 |
| `/api/meals/**` | 膳食服务 |
| `/api/care-services/**`、`/api/service-relations/**`、`/api/service-purchases/**` | 服务管理 |
| `/api/nursing-levels/**`、`/api/nursing-items/**`、`/api/nursing-records/**`、`/api/nurse-areas/**` | 护理管理 |
| `/api/dashboard/**` | 运营仪表盘 |
| `/api/ai/**` | AI 智能服务 |

后端启动完成后可访问 Knife4j 文档：`http://localhost:8080/doc.html`。也可以导入 `postman/` 下的集合进行接口调试。

## 安全与权限

- 前端使用路由守卫与菜单过滤，避免不同角色看到无权入口。
- 网关与各服务使用 JWT 传递登录态；请求头格式为 `Authorization: Bearer <token>`。
- 后端在 URL 层和方法层执行角色校验，前端展示限制不能替代后端鉴权。
- 密码应以 BCrypt 哈希保存；演示数据仅作为本地开发样例。
- 文件上传依赖 OSS 配置。请通过环境变量注入 `ALIYUN_OSS_*` 配置，避免把访问密钥写入仓库。

## 常见问题

### Docker 容器启动失败或端口被占用

检查 `3306`、`6379`、`5672`、`15672`、`8848`、`8080` 是否已被本机服务占用。可通过 `docker compose ps` 查看容器状态，通过 `docker compose logs -f <服务名>` 查看具体错误。

### 前端提示网络连接失败

确认网关已就绪：访问 `http://localhost:8080`，并检查 `docker compose logs -f gateway`。若后端在 IDE 中启动，也要确认网关监听在 `8080`。

### Nacos 中没有服务实例

先确认 Nacos 容器健康，再检查后端启动日志及 `NACOS_ADDR`。Docker 模式下服务使用 `nacos:8848`；本地 IDE 模式默认使用 `127.0.0.1:8848`。

### 重置本地演示数据

初始化 SQL 仅会在 MySQL 容器的空数据目录执行。开发环境需重置数据时，应先备份需要保留的数据，再停止容器并按 Docker 的数据卷管理方式清理对应 MySQL 卷，最后重新执行 `docker compose up -d`。

## 更多文档

- [Docker 环境说明](docs/DOCKER_SETUP.md)
- [部署指南](DEPLOY.md)
- [详细部署文档](docs/deployment.md)
- [数据库结构说明](docs/database-schema.md)
- [ER 图](docs/ER.md)
- [功能规格](docs/feature-spec.md)
- [测试报告](docs/TEST_REPORT.md)

## 开源协议

本项目采用 [LICENSE](LICENSE) 文件中声明的协议。使用、修改或发布前，请先阅读协议内容并遵守其中的要求。
