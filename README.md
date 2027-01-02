# Memos（社区打包版）— TerraMaster TOS 7 Docker 应用

> **非官方声明**：本应用（App ID: `lfy-memos`）由第三方开发者基于开源项目 **Memos**（MIT 许可证）打包适配 TerraMaster TOS 7，并非 Memos 官方出品。
> 上游开源仓库：<https://github.com/usememos/memos>
> 官方容器镜像：`neosmemo/memos:26.11.3`（Docker Hub，支持 `linux/amd64` 与 `linux/arm64`）

## 简介

Memos 是一款轻量级、注重隐私的自托管笔记与个人时间线服务，所有笔记与附件均保存在您的本地 TerraMaster NAS 中：

- 支持 Markdown 写作、标签分类与全文检索
- 个人时间线浏览，随时记录灵感与日常备忘
- 灵活的公开/私密分享控制与多用户空间
- 内置 SQLite 存储与 REST / gRPC API、MCP 集成支持

## 安装要求与步骤

### 运行前提

- TerraMaster **TOS 7.0 及以上**（支持 `x86_64` 与 `aarch64` 双架构）
- 已从 TOS 应用中心安装并启用 **DockerEngine**

### 安装方式

1. 在 TOS 应用中心搜索 **Memos（社区打包版）** 点击安装（或通过开发者工具加载对应架构的发布包 `lfy-memos-x86_64.tar.gz` / `lfy-memos-aarch64.tar.gz`）。
2. 系统将自动拉取 `neosmemo/memos:26.11.3` 镜像、创建数据目录并启动容器。
3. **升级说明**：当前 TOS 7 平台的 Docker 应用不支持在线原地升级；升级版本时请先卸载旧版本（**切勿勾选“同时删除数据”**），再安装新版本，原有数据将自动保留。

## 使用说明

1. 安装启动后，点击桌面图标或访问 `http://<您的NAS局域网IP>:15230`（新标签页打开）。
2. 首次访问时，请按页面引导创建首个管理员账号。
3. **认证说明**：本应用为端口映射模式，采用 Memos 自身独立账号认证机制，不经过 TOS 网关统一登录；非管理员 TOS 用户需经 NAS 管理员授权后方可从桌面看到应用入口。
4. **数据备份**：全部数据持久化保存在 `/Volume<N>/DockerAppData/lfy-memos/data`，定期备份该目录即可完整备份所有笔记与附件。

## 端口说明

| 宿主机端口 | 容器端口 | 协议 | 用途 |
|---|---|---|---|
| `15230` | `5230` | TCP (HTTP) | Memos Web UI 与 API 访问入口 |

## 权限声明

| 权限项 | 说明与用途 |
|---|---|
| 网络：端口 `15230` | 提供 Memos Web UI 与 API 服务（桥接网络端口映射，未使用 `network_mode: host`） |
| 文件系统：`/Volume<N>/DockerAppData/lfy-memos/data` | 挂载至容器内 `/var/opt/memos`，持久化保存 SQLite 数据库与附件 |
| 用户：`lfy-memos`（TOS 平台用户）/ `10001:10001`（容器内 UID:GID） | 非 root 最小权限运行，未启用 `privileged` 特权模式 |
| 共享文件夹：无（`None`） | Docker 应用不使用 TNAS 共享文件夹 |

## 运行时文件清单

所有持久化运行时文件均写入容器内 `/var/opt/memos`（宿主机映射路径 `/Volume<N>/DockerAppData/lfy-memos/data`），不向宿主机 `/tmp`、`/etc` 等系统目录写入文件：

| 路径（相对 `/Volume<N>/DockerAppData/lfy-memos/data`） | 用途 | 格式 | 创建时机 | 增长与轮转策略 | 生命周期 |
|---|---|---|---|---|---|
| `memos_prod.db` | Memos 主数据库（用户、笔记、标签、系统设置） | SQLite3 | 首次启动自动创建 | 随笔记量增长，建议定期备份 | 持久化：重启与重装均保留 |
| `memos_prod.db-wal` / `memos_prod.db-shm` | SQLite WAL 日志与共享内存索引 | 二进制 | 运行读写期间自动创建 | SQLite 自动 checkpoint 回收 | 临时运行时文件，停止时自动合并 |
| 附件/上传资源（由应用配置存储于数据目录内） | 笔记内上传的图片与文件附件 | 原始文件 | 用户上传附件时创建 | 随用户上传增长，可于应用内删除 | 持久化：重启与重装均保留 |
| 容器标准输出日志（Docker 日志驱动托管） | 服务运行与健康检查日志 | 结构化文本 | 容器启动后持续输出 | 由 TOS DockerEngine 日志驱动管理，可通过容器管理器或 `docker logs lfy-memos` 查看 | 随容器生命周期管理 |

## 配置与健康检查

- 环境变量：`TZ=${TZ:-Asia/Shanghai}`（支持时区覆盖）、`MEMOS_PORT=5230`
- 健康检查：每 30 秒调用容器内 `http://127.0.0.1:5230/healthz` 验证服务与数据库连通性

## 售后与技术支持

- 打包维护者：LFY
- 售后联系邮箱：2160763843a@gmail.com
- 打包仓库 Issue：`<https://github.com/2160763843a-cpu/lfy-memos-tos7/issues>`
- 上游项目文档：<https://usememos.com/docs>
- 上游项目仓库：<https://github.com/usememos/memos>

## 更新日志

### 26.11.3
- 首次发布，适配 TerraMaster TOS 7（`x86_64` / `aarch64` 双架构）
- 锁定上游多架构镜像 `neosmemo/memos:26.11.3`
- 非 root（`10001:10001`）运行、持久化挂载 `./data:/var/opt/memos`、配置 `/healthz` 健康检查与 `x-app-meta`

## 许可证

- 本打包配置与说明文档采用 **MIT License** 发布。
- 上游应用 **Memos**（Copyright (c) 2025 Memos, <https://github.com/usememos/memos>）同样采用 **MIT License** 开源，版权归上游项目作者与贡献者所有。

## Privacy Policy

Privacy policy (data stored on your NAS, retention, user rights, security
measures, third-party sharing, deletion channel):
https://github.com/2160763843a-cpu/lfy-memos-tos7/blob/main/PRIVACY.md

Third-party API disclosure: No third-party APIs are called by default.

## 审核整改说明（清单 TOS-APP-CL-20261231-01）

- C10/C2：源码仓库公开，README 完整；上游 MIT 许可证全文见 LICENSE，应用名为 Memos (Community)，图标自绘，与上游无隶属关系。
- C3/C4/C5/C6：隐私政策见 PRIVACY.md（https://github.com/2160763843a-cpu/lfy-memos-tos7/blob/main/PRIVACY.md），覆盖保存期、用户权利、安全措施、第三方共享与删除渠道；应用默认不向第三方上传数据，实际行为与声明一致。
- T1（CVE）：2026-12-31 以 Trivy 0.69.3 扫描官方镜像 neosmemo/memos:26.11.3，共 6 个 HIGH（golang.org/x/net CVE-2026-97044 及 Go stdlib CVE-2026-97048/97049/97050/97053 等），均需上游以新版 Go 重新构建修复；本包原样引用官方镜像不做修改，将在上游发布修复版本后第一时间升级。部署于局域网、非 root（10001:10001）运行，未修复前请勿直接暴露公网。

### aarch64 审核整改说明（清单 TOS-APP-CL-20270101-01）

2027-01-02 aarch64 版有条件批准上架，整改项 C10/C3/T1 与 x86_64 版相同：C10 源码仓库公开、README 完整；C3 隐私政策见 PRIVACY.md（https://github.com/2160763843a-cpu/lfy-memos-tos7/blob/main/PRIVACY.md）；T1 见上文 Trivy 0.69.3 扫描结论（官方镜像 neosmemo/memos:26.11.3 多架构同版，6 个 HIGH 需上游以新版 Go 重构建，本包原样引用官方镜像，上游修复后第一时间升级，局域网非 root 运行、勿直接暴露公网）。下个版本提交时将引用本清单号复核。
