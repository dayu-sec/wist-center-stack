# Changelog

本仓是 `wist-center`（中心后端）+ `wist-center-web`（管理前端）的一站式编排。
版本以仓库根 `version.txt` 为权威，标签 `v<version>-<channel>`。

## [0.37.1-beta] - 2027-01-02

与 `0.37.1-alpha` 内容相同，推进到 beta 通道（代码与制品内容无变化）。

## [0.37.1-alpha] - 2027-01-02

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.10-alpha` → **`v0.82.11-alpha`**：暴露面调查结果与外部地址
  文案统一「可达」→「可访问」；「发现快照」页「立即触发」不再把未注册 Agent 的历史行计入待应用。

## [0.37.0-alpha] - 2027-01-02

### 跟版

- `CENTER_IMAGE_TAG` `v0.72.0-alpha` → **`v0.73.0-alpha`**：暴露面调查派发回执带灯塔探测授权摘要
  （含未签发的跳因）；通用 `/commands` 建带 `agent_id` 的指令前按目标网关核对 Agent 是否存在。
- `CENTER_WEB_IMAGE_TAG` `v0.54.0-alpha` → **`v0.55.0-alpha`**：「指令」页展示派发回执里的灯塔探测
  授权摘要（单条「立即下发」/ 批量「确认下发」后逐条列出签发结果与跳因）。

## [0.36.0-alpha] - 2027-01-02

### 跟版

- `CENTER_WEB_IMAGE_TAG` `v0.53.0-alpha` → **`v0.54.0-alpha`**：「指令」页调查下发前按 Agent 自报
  能力面 ∩ 授权过滤（不支持的题面跳过并说明原因）；批量待下发确认栏移到列表上方并持久化，
  刷新后仍可一次「确认下发」。

## [0.35.0-alpha] - 2027-01-02

### 跟版

- `CENTER_IMAGE_TAG` `v0.71.0-alpha` → **`v0.72.0-alpha`**：网关上报 Agent 状态按全量注册表同步，
  网关侧已删除 / 吊销的 Agent 不再残留在中心清单里。
- `CENTER_WEB_IMAGE_TAG` `v0.52.0-alpha` → **`v0.53.0-alpha`**：「指令」页的 Agent 调查 / 自检 /
  限时观测 / 事实抽取支持「所选网关全体 Agent（批量）」（可跨多网关，网关区新增全选 / 清空）；
  批量高危指令保持两步，先建待下发、页面「确认下发」二次确认后才下发。

## [0.34.0-alpha] - 2027-01-02

### 跟版

- `CENTER_WEB_IMAGE_TAG` `v0.51.0-alpha` → **`v0.52.0-alpha`**：「指令」页的
  「发现快照（立即重采）」支持「该网关全体 Agent」下发范围（单网关，逐台展开）。

## [0.33.0-alpha] - 2027-01-02

### 跟版

- `CENTER_IMAGE_TAG` `v0.70.0-alpha` → **`v0.71.0-alpha`**：新增指令种类
  `gateway.agent-fact-refresh`（发现快照立即重采）与单 Agent 下发入口；生成接入券支持
  可选 `mode`（`self` / `platform`）。
- `CENTER_WEB_IMAGE_TAG` `v0.50.0-alpha` → **`v0.51.0-alpha`**：新增「指令」页（列表 / 筛选 /
  新建 / 取消 / 目标回执）、Agent 详情「其它指令」面板与发现快照立即重采入口；调查题面
  补齐 `weak-passwords` 与三条迁出通道；接入券支持选择部署模式。
- `GATEWAY_WEB_IMAGE_TAG` `v0.82.8-alpha` → **`v0.82.10-alpha`**：发现快照「立即触发」只向
  已注册 Agent 下发 `refresh_facts`，快照每台机器新增 `registered` 字段。

### 升级注意

- 「发现快照（立即重采）」需配套 `wist-gateway ≥ 0.105.0-alpha` 与
  `wist-gwlinkd ≥ 0.38.0-alpha`。

## [0.32.1-alpha] - 2026-12-31

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.7-alpha` → **`v0.82.8-alpha`**：网关控制台日志页文件
  模糊过滤与完整绝对路径，调查时间本地化与「查看证据表」按钮不换行。

## [0.32.0-alpha] - 2026-12-30

### 跟版

- `CENTER_IMAGE_TAG` `v0.69.0-alpha` → **`v0.70.0-alpha`**：支持 Gateway 部署模式与平台 infra 发布；
  状态上报/运行态视图新增 `deployment_mode`，发布 `wparse-release` 时按模式匹配目标网关。
- `CENTER_WEB_IMAGE_TAG` `v0.49.0-alpha` → **`v0.50.0-alpha`**：发布页新增 `wparse-infra-platform`
  入口，按仓库 `mode` 过滤目标网关并展示部署模式。
- `GATEWAY_WEB_IMAGE_TAG` `v0.82.6-alpha` → **`v0.82.7-alpha`**：顶栏移除自动刷新/手动刷新，
  新增部署模式标识。

### 新增

- 新增 `PLATFORM_INFRA_REPO_URL` 平台模式 infra 仓配置并纳入 Git Proxy 白名单；
  `wparse_release` 启用条件改为「规则仓 + 至少一个 infra 仓」。
- Center 渲染值新增 `git_proxy_base`，供网关全量安装脚本生成 `WPARSE_PROJECT_*_REPO`。

## [0.31.14-alpha] - 2026-12-30

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.5-alpha` → **`v0.82.6-alpha`**：指标采集页对齐
  `ApplicationMetrics` 正式采集面，并增加常用应用模板（WarpParse monitor / 含租户网关 / 通用 JSONL）。

### 升级注意

- 指标采集页依赖目标网关运行 `wist-gateway` ≥ 0.102.0（`ApplicationMetrics` 采集面），
  知识库需 ≥ 1.1.0（`catalog_version` 47）。

## [0.31.13-alpha] - 2026-12-30

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.3-alpha` → **`v0.82.5-alpha`**：网关控制台新增「客户端证书」页
  （证书到期时间、剩余天数，单台 / 全部「更新证书」）与机队面板「更新客户端证书」入口。

### 升级注意

- 「更新证书」需目标网关运行 `wist-gateway` ≥ 0.101.1。

## [0.31.12-alpha] - 2026-12-29

### 跟版

- `CENTER_IMAGE_TAG` `v0.68.0-alpha` → **`v0.69.0-alpha`**：管理面新增取消灰度发布计划接口
  `POST /api/v1/admin/rollout-plans/cancel`。
- `CENTER_WEB_IMAGE_TAG` `v0.48.0-alpha` → **`v0.49.0-alpha`**：新增平台 / 客户视图切换与客户范围页
  （节点 / Agent / 探测授权 / 外部 IP），发布执行页支持取消未终结计划。

## [0.31.11-alpha] - 2026-12-29

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.2-alpha` → **`v0.82.3-alpha`**：调查报告详情识别外部可达性的
  「证明 / 证伪 / 未决 / 证据」行并降一档展示。

## [0.31.10-alpha] - 2026-12-29

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.1-alpha` → **`v0.82.2-alpha`**：调查证据表展示外部归属
  `not_exposed`、`inbound_match` / `marker_hops` / `dscp_cleared`。

## [0.31.9-alpha] - 2026-12-29

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.82.0-alpha` → **`v0.82.1-alpha`**：调查证据表补充「入站 SYN 归属」
  （`inbound_ambiguous`）标签与取值翻译。

## [0.31.8-alpha] - 2026-12-28

### 跟版

- `CENTER_IMAGE_TAG` `v0.67.0-alpha` → **`v0.68.0-alpha`**：新增灯塔周期同步客户外部地址接口
  `GET /api/v1/gateway/lighthouse/external-addresses`（供互联网灯塔预热扫描缓存）。

## [0.31.7-alpha] - 2026-12-28

### 跟版

- `CENTER_IMAGE_TAG` `v0.65.0-alpha` → **`v0.67.0-alpha`**：管理面新增客户列表与外部地址接口，
  灯塔许可对 `kind=internet` 下发客户外部地址与外部目标策略，任务视图含外部地址计数。
- `CENTER_WEB_IMAGE_TAG` `v0.47.0-alpha` → **`v0.48.0-alpha`**：新增「客户列表」页与外部 IP 展示。
- `GATEWAY_WEB_IMAGE_TAG` `v0.81.0-alpha` → **`v0.82.0-alpha`**：调查证据表支持外部地址可达性展示。

## [0.31.6-alpha] - 2026-12-28

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.80.1-alpha` → **`v0.81.0-alpha`**：调查证据表支持报告中英双语展示，
  并展示暴露面本机入站观测（`local_inbound` / `terminated_at_host=confirmed`）与 `note_en`。

## [0.31.5-alpha] - 2026-12-28

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.80.0-alpha` → **`v0.80.1-alpha`**：调查证据表把
  `side_effect=tcp_handshake_only` 展示为「探测方式：仅 TCP 连接尝试（成功则握手即关，
  不发送应用层数据）」。

## [0.31.4-alpha] - 2026-12-28

### 跟版

- `CENTER_IMAGE_TAG` `v0.64.0-alpha` → **`v0.65.0-alpha`**：互联网灯塔忽略灯塔侧网段，
  仅 internal 灯塔下发与展示 `network`（清除历史脏值影响）。

## [0.31.3-alpha] - 2026-12-28

### 跟版

- `CENTER_IMAGE_TAG` `v0.63.0-alpha` → **`v0.64.0-alpha`**：存储、管理面展示并在调查命令
  `lighthouses[]` 下发灯塔节点网段 CIDR。

## [0.31.2-alpha] - 2026-12-27

### 跟版

- `CENTER_IMAGE_TAG` `v0.62.0-alpha` → **`v0.63.0-alpha`**：`[light].max_targets` 默认值与范围
  调整为 256（`1..=256`），随灯塔许可拉取响应下发。

### 变更

- 中心配置模板 `[light]` 显式渲染 `max_targets = 256`（与组件默认值一致）。

## [0.31.1-alpha] - 2026-12-27

### 跟版

- `GATEWAY_WEB_IMAGE_TAG` `v0.79.0-alpha` → **`v0.80.0-alpha`**：调查证据表结论先行、状态与证据备注可读性整理。

## [0.31.0-alpha] - 2026-12-27

### 变更：节点/探灯区分与 WarpLightStack 录入

- 安装包来源新增 `wist-light-stack`（WarpLightStack）：GitHub `dayu-sec/wist-light-stack` + COS 前缀
  `wist-light-stack`，制品录入页可选/自动探测最新灯塔运行时包。
- 节点态势 / 节点管理按 `GET /api/v1/admin/lighthouse/nodes` 区分「网关」与「探灯」
  （`kind=internet` ⇒ 探灯；`kind=internal` ⇒ 网关 · 办公灯塔），页面提供「全部 / 网关 / 探灯」
  TAB 与卡片类型标签。
- 发布计划按组件过滤不匹配节点（网关组件排除探灯、`wist-light-stack` 只发探灯）；
  「升级」组新增 `wist-light-stack`。
- 「证书下发」只保留中心 CA-G 根（`center-ca-g`）：移除中心服务端 CA（`center-ca-s`）选项与派发支持。

### 跟版组件

- `CENTER_IMAGE_TAG` `v0.61.0-alpha` → **`v0.62.0-alpha`**：
  - 新增管理面 `GET /api/v1/admin/lighthouse/nodes`（已注册灯塔节点列表）；
  - 「证书下发」不再接受/派发 `center-ca-s`，只派发 `center-ca-g`。
- `CENTER_WEB_IMAGE_TAG` `v0.46.0-alpha` → **`v0.47.0-alpha`**：
  - 侧边导航与页面改称「节点」（节点态势 / 节点管理）；
  - 节点态势 / 节点管理区分网关与探灯并加 TAB；发布编辑目标按组件过滤不匹配节点；
  - 安装包录入页按 系统 / 服务 / 工具 / 知识库 分类，新增 `WarpLightStack`（wist-light-stack）录入与升级入口；
  - 发布计划「证书下发」只保留「中心 CA-G 根」。
- 宿主接入器 `wist-gwlinkd` 同步跟版 `v0.36.0-alpha`（随宿主侧升级使用）。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.30.0-alpha] - 2026-12-27

### 变更：灯塔实测开关改为运行态

- 移除 `LIGHT_ENABLED` / `LIGHT_TASK_TTL_SECONDS` / `LIGHT_MAX_TARGETS` /
  `LIGHT_INTERNET_GATEWAYS` 变量；`[light]` 段始终渲染，仅保留 `LIGHT_ENVIRONMENT_ID`。
  灯塔实测开关改由中心管理面 `GET/PUT /api/v1/admin/light/settings` 运行态控制（默认开启、热生效），
  办公灯塔按网关自述的 `light_enabled` 运行态入队/拉取。
- `init-center.sh` 相应精简，`dev/tests/light-config.test.sh` 同步。

### 跟版组件

- `CENTER_IMAGE_TAG` `v0.59.0-alpha` → **`v0.61.0-alpha`**：
  - 0.60.0：灯塔实测运行态开关（关闭时 `exposure` 调查不入队许可、拉取返回空任务），
    办公灯塔按网关运行态开关（取自 gwlinkd 上报的 `X-Wist-Light-Enabled`），移除
    `[light].internet_gateways` 白名单与转发授权；
  - 0.61.0：新增「证书下发」灰度计划动作 `push-certificate`，派发时按类型写入
    `GatewayUpgradePlan.certificate_pem`（中心 CA-G 根 / 中心服务端 CA）与证书 DER 指纹。
- `CENTER_WEB_IMAGE_TAG` `v0.44.0-alpha` → **`v0.46.0-alpha`**：
  - 0.45.0：探测授权页新增「灯塔实测」运行态开关与 `light_disabled` 跳过说明展示；
  - 0.46.0：发布计划「分发」组新增「证书下发」与「弱口令字典下发」，安装包页新增
    「弱口令字典」录入标签。
- `GATEWAY_WEB_IMAGE_TAG` `v0.78.1-alpha` → **`v0.79.0-alpha`**：节点配置新增探测灯塔开关，
  暴露面等级改为 Tab。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.29.2-alpha] - 2026-12-27

### 跟版：center 0.59.0-alpha

- `CENTER_IMAGE_TAG` `v0.58.0-alpha` → **`v0.59.0-alpha`**：新增网关 agent CA 中间证书签发
  （`POST /api/v1/gateway/agent-ca`、`GET /api/v1/gateway/agent-ca/root`）；灯塔任务新增
  `gateway_id`（随许可下发与管理面展示），支持共享灯塔以中心 CA 为唯一信任锚。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.29.1-alpha] - 2026-12-26

### 跟版：gateway-web 0.78.1-alpha

- `GATEWAY_WEB_IMAGE_TAG` `v0.78.0-alpha` → **`v0.78.1-alpha`**：修复中心托管控制台
  （`/gateways/<id>/console/`）代理模式识别（默认 `console-config.js` 注入空对象不再阻断代理前缀推导，
  修复「Agent 总览」等页面 404）。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.29.0-alpha] - 2026-12-26

### 新增

- 暴露面实测灯塔（`[light]`）配置：新增 `LIGHT_ENABLED` / `LIGHT_ENVIRONMENT_ID` /
  `LIGHT_TASK_TTL_SECONDS` / `LIGHT_MAX_TARGETS` / `LIGHT_INTERNET_GATEWAYS` 变量，
  `wist-center.toml.tpl` 仅在 `light_enabled` 时渲染 `[light]` 段；`init-center.sh` 在早段
  校验取值范围（TTL 1..=900、max_targets 1..=64、字符串不含引号/反斜杠/换行），默认关。
- 跟版组件：
  - `CENTER_IMAGE_TAG` `v0.57.0-alpha` → **`v0.58.0-alpha`**：暴露面灯塔授权 / 许可拉取、
    发现端口模式、弱口令字典下发计划（`push-weak-password-dictionary`）；
  - `CENTER_WEB_IMAGE_TAG` `v0.43.1-alpha` → **`v0.44.0-alpha`**：探测授权页与暴露面灯塔
    授权回执；
  - `GATEWAY_WEB_IMAGE_TAG` `v0.77.0-alpha` → **`v0.78.0-alpha`**：暴露面等级设置、弱口令题面、
    灯塔探测与发现快照页面。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.28.0-alpha] - 2026-12-24

### 新增

- 跟版组件：
  - `CENTER_IMAGE_TAG` `v0.56.0-alpha` → **`v0.57.0-alpha`**：集合定义表生成与刷新
    （`[credentials] secret_schema_path`，默认 `state/secret-schema.json`）、内嵌 cred-peer 经 mTLS 暴露
    定义表接口供 cred 拉取、网关代理队列租出脱敏/响应一次性消费/过期清理，依赖 `wist-cred-peer 0.9`；
  - `CENTER_WEB_IMAGE_TAG` `v0.43.0-alpha` → **`v0.43.1-alpha`**：网关控制台入口路径与不可用原因统一
    （隔离 / 归档），补充控制台托管与登录分离契约测试；
  - `GATEWAY_WEB_IMAGE_TAG` 保持 `v0.77.0-alpha`。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.27.0-alpha] - 2026-12-24

### 新增

- 跟版组件：
  - `CENTER_IMAGE_TAG` `v0.55.0-alpha` → **`v0.56.0-alpha`**：内嵌 `wist-cred-peer 0.8` 安全资源存储，
    网关代理维护码可由中心内存里托管的密文条目自动取用（请求头仍然优先）；
  - `CENTER_WEB_IMAGE_TAG` `v0.42.0-alpha` → **`v0.43.0-alpha`**：维护码改为平台托管（移除手输/localStorage）；
  - `GATEWAY_WEB_IMAGE_TAG` `v0.76.0-alpha` → **`v0.77.0-alpha`**：中心托管模式下不再前端保存/发送维护码，
    401/403 提示引导联系管理员在「资源管理」更新。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.26.0-alpha] - 2026-12-24

### 新增

- 跟版组件：
  - `CENTER_IMAGE_TAG` `v0.54.1-alpha` → **`v0.55.0-alpha`**：中心级 Agent 总览接口（轻量摘要、归档过滤）；
  - `CENTER_WEB_IMAGE_TAG` `v0.41.1-alpha` → **`v0.42.0-alpha`**：Agent 总览页（版本→网关→台数、
    agentd_id / IP / 主机名检索）与 IP 经验过滤；
  - `GATEWAY_WEB_IMAGE_TAG` 保持 `v0.76.0-alpha`。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.25.1-alpha] - 2026-12-23

### 修复

- 跟版组件：
  - `CENTER_IMAGE_TAG` `v0.54.0-alpha` → **`v0.54.1-alpha`**：`galaxy-ops` 批量发布只要求两个 Linux musl 平台；
  - `CENTER_WEB_IMAGE_TAG` `v0.41.0-alpha` → **`v0.41.1-alpha`**：包管理 `galaxy-ops` 移除 macOS 槽位，不再提示「缺少 macOS · ARM」；
  - `GATEWAY_WEB_IMAGE_TAG` 保持 `v0.76.0-alpha`。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.25.0-alpha] - 2026-12-23

### 新增

- 中心站点新增网关控制台托管：`gateway-web` 容器（`GATEWAY_WEB_IMAGE_TAG`）以静态产物运行，
  `web` 的 nginx 将 `/gateways/<id>/console/` 剥前缀反代到它；控制台与 center-web 同源（同标签页读
  中心会话，API 经中心代理前缀），新增 `GATEWAY_WEB_NGINX_CONF` 与 `sys/configs/gateway-web/nginx.conf.tpl`，
  `operators.gxl` localize 时渲染配置并预建目录。
- 跟版组件：
  - `CENTER_IMAGE_TAG` `v0.53.0-alpha` → **`v0.54.0-alpha`**：网关控制台代理（共享队列、路径白名单、
    `no-store`、归档网关 409）；
  - `CENTER_WEB_IMAGE_TAG` `v0.40.0-alpha` → **`v0.41.0-alpha`**：独立登录页与退出登录、网关详情客户归属、
    隔离/归档禁控制台入口、隔离网关分区；
  - `GATEWAY_WEB_IMAGE_TAG` 新增并设为 **`v0.76.0-alpha`**：维护授权页、中心代理模式、独立登录页与退出。
- `sys/db/initdb/01_schema.sql` 与 `wist-center 0.54` 同步：补齐历史幂等补列（隔离 / 轮换宽限 /
  `wp_ins_id` / 机器画像 / 调查运行态 / `compat_json`）、`commands` / `target_commands` 与
  `gateway_proxy_requests` 表及索引。

### 注意

- 升级后执行 `gops sys localize` 渲染 gateway-web 的 nginx 配置并刷新 `.env`，再 `gops run start`。

## [0.24.0-alpha] - 2026-12-22

### 变更

- `CENTER_WEB_IMAGE_TAG` `v0.39.0-alpha` → **`v0.40.0-alpha`**：管理前端调查面板对齐 7 个调查题面
  （补 `logins`、按题参数、授权/能力门槛），数据清单采集展示对齐网关（状态文案、逐目标结果、
  `missing_input` 归类）并优化详情页空间利用；`CENTER_IMAGE_TAG` 保持 `v0.53.0-alpha`。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.23.0-alpha] - 2026-12-21

### 变更

- `CENTER_IMAGE_TAG` `v0.52.0-alpha` → **`v0.53.0-alpha`**：中心向 cred 暴露信任证书配置
  （`[[credentials.trust_anchors]]`，依赖 `wist-cred-peer 0.7`）；`CENTER_WEB_IMAGE_TAG` 保持 `v0.39.0-alpha`。
- `wist-center.toml.tpl`：`[credentials]` 启用时渲染 `[[credentials.trust_anchors]]`
  （`file = "/wist-center/ca/control-center.pem"`，hosts 留空由 cred 回落 `peer.host`），
  cred 可直接主动拉取控制中心 CA，无需人工上传。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.22.0-alpha] - 2026-12-20

### 变更

- 证书生成统一为 ECDSA P-384，并固化到 `wist-pki` CLI：
  - `gen-center-ca.sh` / `ensure-center-server-cert.sh` / `init-center.sh` 的 CA、服务器叶证书与
    网关客户端 CA 改由 `wist_pki ca/leaf ensure` 生成/刷新；已有 RSA CA 继续复用，换 SAN 只重签叶；
  - 移除脚本内 openssl 生成与 SAN 判定逻辑；新增 `dev/tests/p384-identity.test.sh`。
- 部署包内置 `wist-pki` 预编译件：`bin/<triple>/wist-pki`（`v0.2.1`，
  `x86_64-unknown-linux-musl` / `aarch64-unknown-linux-musl` / `aarch64-apple-darwin`），
  现场无需装 Rust / `cargo install`。
- CI Scripts 回归测试改用下载的 `wist-pki` 资产（`WIST_PKI_BIN`）。

## [0.21.0-alpha] - 2026-12-20

### 变更

- `CENTER_IMAGE_TAG` `v0.51.0-alpha` → **`v0.52.0-alpha`**：接入 wist-cred trust bundle / issuer keyset 与
  P-384 校验（Ed25519 / ECDSA P-384 双格式、root 签名 keyset、trust bundle 落盘）；
  `CENTER_WEB_IMAGE_TAG` 保持 `v0.39.0-alpha`。
- `scripts/init-center.sh`：重新生成接入命令示例时带上 `--insecure`（首次自签入口），
  并在 `identity/center/cred/issuer-root.pub` 缺失时提示重新接入/导出（开启 bundle 内嵌 keyset 后必需）。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步。

## [0.20.0-alpha] - 2026-12-20

### 变更

- `CENTER_IMAGE_TAG` `v0.50.0-alpha` → **`v0.51.0-alpha`**：采集数据清单透传/持久化
  覆盖逐目标采集结果 `collection_targets`（D10），并删除旧 `collection_status` /
  `collection_detail` 字段；依赖升级 `wist-control 0.27` / `wist-contracts 0.23`。
- `CENTER_WEB_IMAGE_TAG` `v0.38.0-alpha` → **`v0.39.0-alpha`**：采集数据清单对齐
  D10 新模型（逐目标结果归一化与去旧状态字段）。
- `sys/merged_vars.yml` 由 `gops sys update` 重新生成。

## [0.19.0-alpha] - 2026-12-19

### 变更

- `CENTER_IMAGE_TAG` `v0.49.0-alpha` → **`v0.50.0-alpha`**：调查收敛为 7 个
  `EvidenceTable` 题面，新增自检 / 限时观测 / 事实抽取三条迁出通道入口
  （中心铸号 → gwlinkd → 网关），开放面移除 `flow-watch` 题面；`logins` 参数
  与跨题参数校验同步收紧。
- `CENTER_WEB_IMAGE_TAG` 保持 `v0.38.0-alpha`。
- `sys/merged_vars.yml` 由 `gops sys update` 重新生成。

## [0.18.0-alpha] - 2026-12-18

### 变更

- `CENTER_IMAGE_TAG` `v0.48.1-alpha` → **`v0.49.0-alpha`**：接口说明自检与平台服务面探活增强
  （TLS 信任站点 CA、Atlas 快照自检），并修复知识库包 `.sig` 镜像无法处理预签名 URL 的问题。
- `CENTER_WEB_IMAGE_TAG` `v0.37.0-alpha` → **`v0.38.0-alpha`**：发布页按组件分入口、
  版本选择改为通道页签、接口说明与制品页文案收敛。
- `sys/merged_vars.yml` 由 `gops sys update` 重新生成。

## [0.17.1-alpha] - 2026-12-17

### 变更

- `CENTER_IMAGE_TAG` → `v0.48.1-alpha`：平台服务路由随原 OPEN listener（`CENTER_OPEN_ADDR`
  端口 3104）暴露；不再新增 3105 平台服务端口。
- 从模板与编排中移除 3105 附加端口：去掉 `wist-center.toml.tpl` 的 `internal_addr`、
  `CENTER_INTERNAL_BIND_IP` / `CENTER_INTERNAL_HOST_PORT` 变量、compose 映射、
  `schema.yml` 与 stackcheck 对应项；`sys/merged_vars.yml` 同步移除。
- 平台服务路由（`/api/v1/open/atlas/**`）继续走原开放面端口；`CENTER_WEB_IMAGE_TAG`
  保持 `v0.37.0-alpha`。

## [0.17.0-alpha] - 2026-12-17

### 新增

- 平台服务面独立内网 listener：新增 `CENTER_INTERNAL_BIND_IP` / `CENTER_INTERNAL_HOST_PORT`
  （默认 `127.0.0.1:3105`）、compose 端口映射，以及 `wist-center.toml.tpl` 中的
  `internal_addr = "0.0.0.0:3105"`；`schema.yml` 与 stackcheck 同步。

### 变更

- `CENTER_IMAGE_TAG` → `v0.47.0-alpha`：平台服务面、Atlas 数据快照接收与读回、公开 AI 接口文档。
- `CENTER_WEB_IMAGE_TAG` → `v0.37.0-alpha`：接口可用性页分组布局与 AI 阅读入口。
- 移除栈内本地开发脚本 `dev/svc.sh` / `dev/lib.sh` / `dev/push-images.sh` 及 `sys-prj.yml`
  中对应 dev 态忽略项（本地调试按文档流程热替换）。
- `sys/merged_vars.yml` 同步新变量与镜像 tag。

## [0.16.1-alpha] - 2026-12-16

### 变更

- `CENTER_IMAGE_TAG` → `v0.46.0-alpha`：调查下发支持 `on_busy` 排队，并透出配额、重试时间、
  在飞命令与每台 Agent 的调查运行态；`sys/merged_vars.yml` 同步。

## [0.16.0-alpha] - 2026-12-16

### 新增

- 变量 `HUB_SOURCE_ENABLED` / `HUB_SOURCE_BASE_URL`：开启后在 `wist-center.toml` 渲染
  `[packages.hub]`，安装包录入的最新版本探测优先走 Hub 开放面 API，失败回退 GitHub / COS。
  token 来自 `.wist/sec-value.yml` 的 `hub_source_token`（`${SEC_HUB_SOURCE_TOKEN}`），
  `init-center.sh` 在开启时校验令牌已配。

### 变更

- `CENTER_IMAGE_TAG` → `v0.45.0-alpha`、`CENTER_WEB_IMAGE_TAG` → `v0.36.0-alpha`：
  安装包录入支持 wist-hub 来源与 target 选择，wist-agentd 支持 Windows 四平台制品。
- `sys/merged_vars.yml` 同新变量与新 tag 同步。
- `sys/configs/web/nginx.conf.tpl` 给 `index.html`（含 `/` 与 SPA 回退）加 `Cache-Control: no-cache`，
  避免升级后浏览器继续加载旧前端 bundle。

## [0.15.0-alpha] - 2026-12-14

### 新增

- `scripts/enable-open-face.sh`：把「已接入 cred、但还没开开放面」的现场一步收敛 ——
  校验材料与证书 SAN、修 `cred.toml` 的 `roles`、按现场值写入 4 个变量、
  `gops sys localize` + `gops run stop && gops run start`，并探活开放面。

### 变更

- `CENTER_WEB_IMAGE_TAG` → `v0.35.1-alpha`：开放面未启用时「执行自检」置灰并说明原因；
  自检错误码行内展示，全部 401 时给出「令牌未通过鉴权」的结论。
- **开开放面不再被 `cred.toml` 的注释态 `roles` 拦住**：`sys/setting/schema.yml` 新增
  `cred_role_defaults: [admin, api]`。`cred.toml` 没有 `roles` 键时按 center 运行期默认
  （0.41+ = `admin` + `api`）判；显式 `roles = []` 仍按失败处理。
  本版随 `wist-stackcheck-core` **0.3.3** 发布（`Cargo.lock` 已同步）。

## [0.14.10-alpha] - 2026-12-13

**跟版中心 0.44.0 / 前端 0.35.0：开放面 Agent 发现、TLS 证书自检、写路径 dry_run。**

### 变更

- `CENTER_IMAGE_TAG` → **`v0.44.0-alpha`**：新增 `GET /api/v1/open/agents`、
  `POST /api/v1/open/investigations?dry_run=true`；控制台「接口状态」新增对外 TLS 证书探活。
- `CENTER_WEB_IMAGE_TAG` → **`v0.35.0-alpha`**：接口可用性页展示 TLS 证书状态 / 到期时间，
  「执行自检」新增写路径 dry_run。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步抬档。

### 升级注意

- 两个镜像一起升。新中心 + 旧前端：页面会把 TLS 的 `warning` / `not_verified` 显示成红色；
  旧中心 + 新前端：自检少 dry_run 一条、接口状态少 TLS 一条，其余功能不受影响。
- 要看到「对外 TLS」探活，现场需要配好 `CENTER_OPEN_PUBLIC_URL`（或域名派生）与中心证书；
  TLS 在 LB 终止时该探活会显示「未验证」，不是故障。

## [0.14.9-alpha] - 2026-12-10

**跟版中心 0.43.0 / 前端 0.34.3：开放面的「执行」改由中心代发。**

### 变更

- `CENTER_IMAGE_TAG` → **`v0.43.0-alpha`**：新增 `POST /api/v1/admin/open-api/exe`（admin token、
  只收 `{token}`），由中心在本机回环调开放面四条只读自检。
- `CENTER_WEB_IMAGE_TAG` → **`v0.34.3-alpha`**：接口可用性页的逐接口「试一试」换成「执行自检」。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步抬档。

### 升级注意

- 两个镜像一起升。旧中心 + 新前端：「执行自检」会 404；新中心 + 旧前端：旧按钮仍是浏览器直连，
  在员工电脑上依旧 `NetworkError`（不影响其他功能）。
- 页面不再依赖浏览器能到 3104，也不需要为 3104 开任何入站白名单。

## [0.14.8-alpha] - 2026-12-10

**跟版中心 0.42.0 / 前端 0.34.2：开放面只看角色，页面里能直接验证接口。**

### 变更

- `CENTER_IMAGE_TAG` → **`v0.42.0-alpha`**：开放面不再做对象级授权（带 `api` 角色即全量，
  `resources` 不参与判定）；开放面响应补 CORS，预检 `OPTIONS` 直接 `204`。
- `CENTER_WEB_IMAGE_TAG` → **`v0.34.2-alpha`**：接口可用性页新增 token 输入框与逐接口「试一试」
  （浏览器直连开放面，依赖上面的 CORS）。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步抬档。

### 升级注意

- 只升前端不升中心：页面的「试一试」会 `failed to fetch`（跨域），其余功能不受影响。
- ⚠ 中心 0.42 起任何 `api` 令牌都能查 / 下发到**全部客户**的机器；收口手段只剩「不发 `api` 角色」。
- 现场凭据的 `subject` 目前全是 `default`：幂等键按 `subject` 分命名空间，
  **不同调用方用同一个 `Idempotency-Key` 会串号**，建议签发时按调用方给 subject。

## [0.14.7-alpha] - 2026-12-10

**跟版中心 0.41.0 / 前端 0.34.1：开放面角色收敛为 `api`，接口可用性页能直接复制示例。**

### 变更

- `CENTER_IMAGE_TAG` → **`v0.41.0-alpha`**：开放面要求角色 `investigation:run` → `api`
  （兼容期旧名仍放行，错误码 `investigation_role_required` 不变）；
  `credentials.known_roles` 默认收敛为 `["admin","api"]`。
- `CENTER_WEB_IMAGE_TAG` → **`v0.34.1-alpha`**：接口可用性页按 `api` 角色说明、
  逐接口标出要什么令牌、探活地址标注「本机回环」。
- ⚠ **现场顺序**：先升级中心（0.41.0 起才允许「有对外地址、没 `open_addr`」），
  再升前端 —— 旧中心对那种组合是拒启的。
- `sys/merged_vars.yml` 与 `sys/setting/vars.yml` 同步抬档。
- `tools/stackcheck` 的 `wist-stackcheck-core` 跟到 **0.3.2**（纯对齐，判据输出无差异：
  中心栈不跑 `prereq.container_gid` / `layout.bind_source_type`）。

### 升级注意

- 已接入 wist-cred 的现场：`cred.toml` 的 `roles` 不改也能用（旧名兼容）；
  但**重新签券**时会按新词汇表渲染，建议顺手改成 `--roles 'admin,api'`。
- 开放面若只声明了域名、还没开 listener：0.41.0 起可以启动，控制台会显示对外地址与 curl 示例。

## [0.14.6-alpha] - 2026-12-10

**跟版核心引擎 `wist-stackcheck-core` 0.3.0：栈结构（路径 / 挂载 / 身份 / TLS 面）也是数据。**

### 变更（跟版 `wist-stackcheck-core` 0.3.0）

- **`tools/stackcheck/src/profile.rs` 已删**：渲染对 / 占位值文件 / 密钥文件 / 身份文件 /
  挂载对 / `public_url` / 建表脚本 / 项目名回落，全部搬进 `sys/setting/schema.yml`。
  栈检查器现在只剩 `lib.rs`（编排）+ `tests.rs`（行为测试），**没有任何路径常量**。
- `tls.san_covers_domain` 改用共享实现：证书路径是 `schema.yml` 的 `tls.cert`，
  要覆盖哪些域名看 `domains` 里的 `san: true`（本栈 = Web / 网关面 / Git Proxy）。
- 判据数量 26 → 27：`image.reachable` 重新纳入默认组（README/USAGE 早就写着它）。

---

### 0.14.6 的另一半：跟版 0.2.1

### 变更

- **`CREDENTIALS_ENABLED` 默认改为 `'true'`**（`sys/setting/vars.yml`）：中心默认就是 `wist-cred`
  的验证方，管理面 `Authorization: Bearer` 优先按 cred 推来的摘要验，`center_admin_token`
  只作 break-glass 兜底。
- ⚠ **行为变化（fail-closed）**：默认开启后 `identity/center/cred/` 的 `server.crt` / `server.key` /
  `client-ca.pem` / `issuer-signing.pub` 成为 `gops sys localize` 的**硬前置** —— 没跑过 cred 接入
  命令的现场会在这里直接失败，不再静默降级成「只认 break-glass」。
- 升级到本版本的现场：已接入 cred 的（`values/<系统名>/sys_value.yml` 显式 `'true'`）行为不变；
  **还没接入又不想接的，必须显式设 `'false'`**，否则 localize 失败。
- `CREDENTIALS_BIND_IP` 默认仍是 `127.0.0.1`：cred 跨机推送 / 走域名连中心时，仍要按现场改成
  内网可达地址。
- 角色词汇表定为 **`admin`（管理面）+ `api`（开放面）**：接入时 `--roles 'admin,api'`，`read`
  不再默认；开放面角色旧名 `investigation:run` 中心仍收（兼容期），新部署一律用 `api`。
- 开放面**对外地址可先行声明**：`CENTER_OPEN_DOMAIN` 只要填了就生成
  `CENTER_OPEN_PUBLIC_URL = https://<域>:<CENTER_OPEN_HOST_PORT>`，**不必先开面**
  （控制台「接口可用性」页会自动把它填进 curl 示例）；`CENTER_OPEN_ADDR` 仍决定 listener 起不起。
  需要中心 ≥ 0.41.0（旧版对「有对外地址但没 `open_addr`」是拒启的）。

### 新增（现场变量判据，栈检查器 23 → 24 项）

- **判据表离开代码，进 `sys/setting/schema.yml`**（随栈入库、**只有关系没有现场值**）：
  `site_required`（必改项 + 示例值）、`default_secret`、`retired`（旧名 / 已删变量）、
  `relations`（固定谓词：`var_present` / `one_of_present` / `var_equals` / `files` / `cred_role_any`）、
  `faces`（宿主端口冲突要看的绑定/端口变量）、`domains`、`cred_toml`、`not_stack_vars`、
  `public_surface`（对外反代面的绑定变量）。
  改规则不用动 Rust；字段拼错被 `deny_unknown_fields` 直接拒（`values.schema` 阻断）——
  否则一条规则会静默失效，而「静默失效」正是这组判据要消火的东西。
- **逻辑上提共享引擎**：`values.*` / `stamp.*` / `port.unique` / `dns.face` 已进
  `wist-stackcheck-core`（0.2.0），本仓只剩 `profile.rs` + `checks.rs`；换一份 schema 就能给
  别的栈用（gateway-stack 已接入）。
- **域名清单只留一份**（`schema.yml` 的 `domains`，支持 `derive` 派生与 `san` 标记）：
  `domain.configured` / `tls.san_covers_domain` / `dns.face` 三条判据读同一份数据，
  `profile.rs` 里那份「两个域名」的 Rust 常量已删。
  ⚠ 顺手补上一个真漏洞：`init-center.sh` 一直把 `GIT_PROXY_DOMAIN` 写进叶证书 SAN，但旧判据只看
  Web/网关面两个域名 —— 叶证书缺 `wp-git.*` 也报绿；现在会拦。开放面标 `san: false`（对外地址
  允许走 NAT / 外部域名），只查解析不查 SAN。

- `wist-stackcheck` 新增 `values.*` 组（6 条，见 README 表格）：
  - `values.unknown`：现场值里的键仓库不认识（拼错 / 旧名 / 已删变量）→ **阻断**，
    并直接给出替代名（如 `PG_PORT → PG_HOST_PORT`、`WEB_WGS_DOMAIN` 已删除）——
    gops 对不认识的键是**静默忽略**的，这类问题以前只能靠人猜。
  - `values.site_required`：域名等必改项仍是仓库示例值 → 阻断。
  - `values.implies`：跨变量关系（开开放面 ⇒ 凭据开 + `cred.toml` 含 `api` 角色 + 材料齐；
    开凭据 ⇒ cert/key/client-ca/验签公钥；evidence ⇒ `FIELD_API_URL`）→ 阻断。
  - `values.default_secret`（WARN）、`exposure.public_surface`（WARN）、`values.source`（事实）。
- 挂在 `flow localize` 的 **⓪′（写盘前）** 与 ⑦（末尾）两处：前者让「键写错了」不再等到
  配置落盘、甚至容器起来之后才发现。
- 现场值文件发现顺序：`values/*/sys_value.yml`（栈内与 ops 项目布局），`WIST_STACKCHECK_VALUES`
  可覆盖（**覆盖不是追加**，便于 CI 验反例）。

### 新增（部署指纹 + 启动前置）

- `scripts/deploy-stamp.sh`：`localize` 末尾把「这一版产出了什么」固化成**逐文件 sha256**
  （`sys/merged_vars.yml` / `.env` / 渲染产物 / 现场态声明与值 / `cred.toml` + `server.crt`），
  写 `.run/deploy.json` 与 `.env` 的 `WIST_DEPLOY_STAMP`（算 hash 时排除自己那一行）。
  同时提供 `check` 入口：拿指纹对盘 → localize 之后手改 `.env` / 渲染产物 / `cred.toml` 再启动会被**拒**，
  并列出**哪几个文件变了**。
- `flow start`（`gx run start`）：`deploy-stamp.sh check` → `gops run start`，作为运维统一入口。
  `gops run start` 没有钩子，直接用它仍绕得过 —— 这是栈侧能拿到的最硬一刀。
- **体检里能看到绕过**（栈检查器 21 → 23 项）：`stamp.matches`（磁盘 vs 指纹，阻断）、
  `stamp.applied`（内容真的变过之后容器有没有重启，WARN，只看 `changed_at` ——
  无聊的重渲不会误报）。`flow diagnose` 跑两轮（`--only stamp` + 全量）——
  闸门模式会跳过 `stamp.*`（localize 末尾刚重渲，指纹必然过期）。

### 新增（live 检查）

- `port.unique`（阻断）：同一个宿主端口被两个面占用 —— compose 不会报错，只会有一个面
  起不来；绑定到**不同网卡**的同端口是合法的，按 `(bind, port)` 判。
- `dns.face`（WARN，**只在 `--only dns`**）：对外域名能不能解析，并把解析结果列出来供人对照。
  刻意不判「解析到的是不是本机」—— NAT / 负载均衡 / 多网卡下栈内部判不了，误报会让人学会忽略它。
  放在单独一轮是因为要网络、且解析超时不可控，不能拖慢 localize。

### 新增（机制自检，栈检查器 24 → 26 项）

- `values.schema_refs`（阻断）：`schema.yml` 里提到的变量必须真的在变量表里 ——
  改了名/删了变量却忘了改契约，规则就会变成一个永远不会触发的摆设。
- `values.undeclared`（阻断）：`sys/docker-compose.yml` 与 `sys/configs/**/*.tpl` 里
  `${VAR}` 引用的变量必预在变量表里（注释行不算，`SEC_*` 与 `NOT_STACK_VARS` 显式豁免）——
  变量改名后忘改模板时，gops 不报错，现场看到的是「配项为空」。

### 依赖

- `wist-stackcheck-core` → **0.2.1**（crates.io registry）。本地联调用的 `[patch.crates-io]`
  本地路径已删 —— 否则发布包里的 `Cargo.toml` 会指向一个不存在的相对路径。

## [0.14.5-alpha] - 2026-12-06

### 变更

- `CENTER_IMAGE_TAG` → `v0.40.0-alpha`：发布通道新增计划动作 `push-approver-package`，
  中心把 `wist-approve` 三平台制品（全平台清单 + 摘要）下发给网关。
- `CENTER_WEB_IMAGE_TAG` → `v0.34.0-alpha`：发布页「运行时」新增「③ 审批终端包下发」，
  内容与配置页签顺延为 ④ 知识库 / ⑤ wparse-rules / ⑥ wparse-infra。

## [0.14.4-alpha] - 2026-12-06

### 变更

- `CENTER_IMAGE_TAG` → `v0.39.0-alpha`：制品发布支持 `wist-approve`，与 agentd 同口径三平台
  一次录入；中心镜像并提供下载，供网关「审批终端安装包」按平台取件。
- `CENTER_WEB_IMAGE_TAG` → `v0.33.0-alpha`：安装包管理 / 录入新增「审批终端（wist-approve）」；
  实例卡片隔离改两步确认、卡片布局整理；「发布计划」页移除「已部署版本」区块。

## [0.14.3-alpha] - 2026-12-02

### 变更

- `CENTER_IMAGE_TAG` → `v0.38.0-alpha`：网关实例新增**隔离**（隔离后中心不再向它下发发布计划 /
  命令，在线网关也可隔离、不自动解除）、实例可达性三值（在线 / 离线 / 无上报）、生命周期
  `Running` 改名 `Linked` 并移除无写入方的 `Failed`。
- `CENTER_WEB_IMAGE_TAG` → `v0.32.0-alpha`：配套的隔离操作（含原因）、可达性与有效
  判读徽标、发布候选排除已隔离网关。

## [0.14.2-alpha] - 2026-11-15

### 变更

- `CENTER_IMAGE_TAG` → `v0.37.0-alpha`：绑定客户新增 `wp_ins_id`（wparse 事件号实例段），
  **全中心唯一** + 已归档离线网关显式释放 + 重新上线自动补空闲车道。
- `CENTER_WEB_IMAGE_TAG` → `v0.31.0-alpha`：绑定面板新增实例号输入、释放入口、
  释放状态（时刻 / 操作者）展示。

### 升级注意

- **center-web 与 center 同批升级**：新中心要求 `wp_ins_id`，旧页面绑定会被 422 拒绝。
- 旧绑定迁移为 `100`；已存在的重复实例号不会自动改写，重新绑定时会被要求换空闲车道。

## [0.14.1-alpha] - 2026-11-13

### 变更

- 前端 `v0.30.1-alpha`：开放面的 curl 示例不再内联令牌真值，统一写成
  `-H "authorization: Bearer ${WCR_TOKEN}"`；页面不再收集 / 存留令牌。
- 开放面对外地址**由域名生成**，不再要现场手写完整 URL：
  - 新增变量 `CENTER_OPEN_DOMAIN`（留空 = 沿用网关面域名 `API_WGC_DOMAIN`，再留空 = `api.<WEB_WGC_DOMAIN>`）；
  - `CENTER_OPEN_PUBLIC_URL` 留空时由 `https://<域名>:<CENTER_OPEN_HOST_PORT>` 生成；只有
    NAT / 负载均衡等「域名 + 端口不够」的现场才显式填它。
  - 由 `scripts/init-center-pub.sh` 写入 `identity/center/.env`，声明在中心的现场态
    （`wist-center-pub.toml` 的 `${CENTER_OPEN_PUBLIC_URL}`）；compose 不再传
    `WARP_INSIGHT_CENTER_OPEN_PUBLIC_URL`（避免栈 `.env` 与现场态两份真相）。
  - 关面（`CENTER_OPEN_ADDR` 为空）会**同时清空对外地址** —— 否则中心会因
    「有 `open_public_url` 但没 `open_addr`」拒启。

### 升级注意

- 默认行为不变：`CENTER_OPEN_DOMAIN` 默认空，开口仍然需要显式填 `CENTER_OPEN_ADDR`。
- 已按 0.14.0 手填过 `CENTER_OPEN_PUBLIC_URL` 的现场：可以删掉改用 `CENTER_OPEN_DOMAIN`，
  也可以保留（非空即显式覆盖，不会被推平）。

### 文档

- README 新增「开放面（第三方调查 API）」小节：启用顺序、变量表、探活为什么不带令牌、
  cred 收数地址与「不要用宿主 `/etc/hosts`」的坑；订正接入命令（`--advertise` 已不存在，
  收数地址在 cred 的「认证系统」里登记）。

## [0.14.0-alpha] - 2026-11-12

### 变更

- 中心 `v0.36.0-alpha` / 前端 `v0.30.0-alpha`：新增**开放面（第三方调查 API）**。
  - 独立 listener `3104`（`${CENTER_OPEN_BIND_IP}:${CENTER_OPEN_HOST_PORT}`），只挂
    `/api/v1/open/**`；与网关面 / 管理面 / 单 listener 模式都隔离。
  - 控制台新增「接口可用性」页（`/interfaces`）：开放面探活 + 接口清单 + curl 示例。
  - 新增变量：`CENTER_OPEN_ADDR`（容器内监听地址，**默认空 = 不开面**）、
    `CENTER_OPEN_BIND_IP` / `CENTER_OPEN_HOST_PORT`（宿主映射）、
    `CENTER_OPEN_PUBLIC_URL`（页面 curl 示例的对外地址，可留空）。

### 升级注意

- 开放面**默认关闭**，升级本身不会改现有行为。要开面就显式两步：先把
  `CREDENTIALS_ENABLED` 打开并完成 `wist-cred` 接入，再填 `CENTER_OPEN_ADDR`
  （如 `0.0.0.0:3104`）并把 `CENTER_OPEN_BIND_IP` 改成对外网卡。
- **顺序不能反**：开放面依赖程序访问凭据（`[credentials]`）。配了 `CENTER_OPEN_ADDR`
  但 `CREDENTIALS_ENABLED=false`（或 `known_roles` 缺 `investigation:run`），中心会**拒绝启动**。
- 开放面对第三方暴露，建议只对必要来源放行 `3104`；令牌是 `wist-cred` 签发的
  `wcr_…`（`roles` 含 `investigation:run`，`resources` 限定可调查的机器）。

## [0.13.4-alpha] - 2026-11-10

### 变更

- 中心 `v0.35.2-alpha` / 前端 `v0.28.2-alpha`：调查下发与回执的三个可见缺陷
  - **不再卡在「已下发」**：前端下发后继续轮询（原来任务行为空时轮询就停了，
    而任务行要等网关 60s 机队上报才出现）；超过 10 分钟降频，机器离线也能自己好。
  - **状态分档**：中心回 `tasks[].state` 新增 `expired` / `superseded`，页面不再把
    「过期未执行」显示成「已回执」；非成功结论（失败 / 不支持 / 无上送通道 / 被节流）
    另起徽标。
  - **空态说真话**：「已下发 N 分钟」+「网关已经 M 分钟没收到这台机器状态」。

### 兼容性

- 需 center ≥ 0.35.2、center-web ≥ 0.28.2（两者在同一栈里一起升）。
- `state` 加性扩值：旧前端遇到新值原样显示，不会被当成终态。

## [0.13.3-alpha] - 2026-11-10

### 变更

- 中心 `v0.35.1-alpha` / 前端 `v0.28.1-alpha`：新增「中心下发调查」。
- **调查报告读口（可选）**：`EVIDENCE_ENABLED=true` 时渲染 `[evidence]`，中心经计算区 BFF
  （field 栈 web → field-api，`GET /api/evidence/{cmd_id}`）读取报告元数据与正文；
  鉴权令牌来自 `.wist/sec-value.yml` 的 `evidence_read_token`（`wcr_…`）。
  缺省关闭 —— 中心只显示任务状态，不报未解析变量。
- 新增变量：`EVIDENCE_ENABLED` / `FIELD_API_URL` / `EVIDENCE_CA_FILE`；center 服务加
  `host.docker.internal:host-gateway`（Linux 宿主访问同机计算区）。

### 升级注意

- 计算区自签站点：把 field 栈的 `identity/web/public/web-ca.crt.pem` 放到本栈
  `identity/center/evidence-ca.pem`（`identity/center` 只读挂在 `/wist-center/ca`）。
- 上位能力（下发调查到 agentd）还需要**宿主侧 gwlinkd ≥ 0.22.0**；
  旧 gwlinkd 下中心下发会回 409（`agent_investigate_unsupported`）。

## [0.13.2-alpha] - 2026-11-09

### 变更

- `CENTER_WEB_IMAGE_TAG` → `v0.27.0-alpha`：新增 Agent 详情页；Agent 卡片改成「摘要 + 资源
  迷你趋势」，明细全部移进详情页。`CENTER_IMAGE_TAG` 不变（`v0.34.1-alpha`）。

### 兼容性

- 纯前端改动，不依赖新后端接口；工具链与 0.13.1 相同。

## [0.13.1-alpha] - 2026-11-09

### 修复

- `CENTER_IMAGE_TAG` → `v0.34.1-alpha`：修 `agent 状态` 写库 500。0.34.0 的
  `upsert_agent_status` SQL 里一行 `--` 注释被 Rust 续行符吃掉尾部，整句语法错误 ——
  agent 的 `last_seen_at` / 内存 / CPU 全停更，数据清单自然也落不了库。
- `CENTER_WEB_IMAGE_TAG` 不变（`v0.26.0-alpha`）：本次只动后端。

## [0.13.0-alpha] - 2026-11-09

### 变更

- `CENTER_IMAGE_TAG` → `v0.34.0-alpha`，`CENTER_WEB_IMAGE_TAG` → `v0.26.0-alpha`：
  中心落库/读口 Agent 数据清单，页面展示「采集授权 / 调查数据」并提供「立即刷新」。

### 兼容性

- center 与 center-web **必须同批**：新前端的「立即刷新」依赖中心 ≥ 0.34.0 的
  `/api/v1/admin/gateways/{id}/agents/refresh`；只升前端会 404。

## [0.12.12-alpha] - 2026-11-09

### 修复

- **升级不再被自己的门禁误判回滚**（与 `wist-gateway-stack` 0.10.13 同一套根因）：
  - **本地门禁不再自己推导容器 gid**：`secrets.mode` / 属组判据从 `scripts/lib/local-gates.sh` 移除，
    只保留 `secrets.declared`（配置形状）。容器身份只能由 gops 从 `docker compose config` 派生 ——
    旧写法（`grep 'user:' | head -1`）遇到 compose 里新增的 root 初始化服务就会把 gid 算成 0。
  - **`scripts/check-stack.sh` 的 `--only <前缀>` 现在也传给本地门禁**：`flow localize` 在 ⓿ 用
    `--gate --only prereq`，那一刻 `gops sys perms --apply`（第 ⑥ 步）还没生产权限状态。
    注意 `--only` 只认**空格**形式，`--only=prereq` 会让 stackcheck 以 exit 2 退出。

### 新增

- `dev/tests/local-gates.test.sh`：钉住上述职责边界与 `--only` 过滤（`dev/lint.sh` 已收录 `dev/tests/`）。
- CI 增加 shell 回归测试 job（`.github/workflows/scripts.yml`）。

### 升级注意

- 本栈对 gops 的要求不变（`localize` 里的内联判据仍是 **≥ 2.9**，那是密钥属组共享的起点）。

## [0.12.11-alpha] - 2026-11-05

### 组件跟版

- `CENTER_IMAGE_TAG` → **`v0.33.3-alpha`**：发布列表的兼容性检查改为按**整个纳管面**算
  （本机 `wist-center` + 各网关上报的 `wist-gateway` / `wist-gwlinkd` 最低版本），
  `wist-gwlinkd` 不再是「未知」—— 之前每个 gateway-stack 包都挂一条永远消不掉的告警，
  而中心其实已经从 status 上报里拿到了 gwlinkd 版本。
- `CENTER_WEB_IMAGE_TAG` 不变（`v0.25.0-alpha`）：页面只是渲染后端给的 `compatibility`，无需改。

## [0.12.10-alpha] - 2026-11-05

### 变更

- **把安装链路 e2e 从仓库 CI 里拿掉**（`.github/workflows/scripts.yml` 只留 shellcheck），
  取代 0.12.8 的「e2e 进 CI」。原因：`--contract` 需要**真实中心地址 + 管理面地址 +
  admin token**，还会在那个中心的网关列表 / 登记表里建临时对象 —— 这些是**部署态信息**，
  不是仓库的属性。中心又会部署**多个实例**、每份登记表各归自己的运营，仓库 CI 没有立场
  代表其中任何一个（和 0.12.9 「不做自动登记」是同一条边界）。
- e2e 改为由运维在目标环境上手跑，脚本头部已写明位置和原因：
  `dev/e2e-install.sh --center … --admin … --token-from-gops <中心栈目录>`。
- 同时去掉每日 cron：仓库侧没有需要每日重跑的内容（lint 只在变更时有意义）。

### 不发版说明

`.github/` 不进部署包（`git archive` 排除），本版制品与 0.12.9 无功能差异，
所以**不主动登记到中心**：要不要采纳由各中心的运营决定（见 0.12.9 的设计约束）。

## [0.12.9-alpha] - 2026-11-05

### 新增

- **e2e 每天打印一行「有新版本可采纳」**：把中心 `GET /api/v1/admin/package-sources/latest`
  的 `up_to_date` / `imported` 从「录入页上的一个按钮」变成日常可见的状态。
  动机：2026-11-05 gateway-stack 的 0.8.37/0.8.38/0.8.39 都已构建并传到对象存储，
  中心登记表还停在 0.8.36，`install-all` 一直在给现场发旧包 —— 而当时所有检查都是绿的。

### 设计约束（重要，别改成自动登记）

- **只提醒、不判定**：新网关版本要不要下发给现场是**运营决策**，不进退出码。
- **不做自动登记**：中心会部署**多个实例**，每个中心一份登记表、各自的 admin token，
  网关仓的 CI 无权代表任何一个中心「采纳」新版。要解决的是「人忘了看」，不是「人不用决策」。
- 探测超时 / 未配来源也输出 `!` 而不是静默：看不见的信号等于没有信号。
  （该端点在 COS 上要从基准版本往后探候选，实测 30~42s，所以超时给到 90s，
  且放在全部关键断言**之后**，不拖慢主链路。）

## [0.12.8-alpha] - 2026-11-05

### 修复

- **安装链路 e2e 自己会误报**（而且是**时好时坏**）：断言写成了
  `printf '%s' "$script" | grep -q '...'`，`grep -q` 命中后立刻退出，上游 `printf`
  收到 SIGPIPE(141)，`set -o pipefail` 让整条管道判失败 → `if` 走进 else。
  同一份脚本两次运行会分别报「缺 GIT_SSL_CAINFO」和「没有系统信任库落地」，
  而这两行其实都在。改成内建 `case` 的子串匹配（不再经管道），并用 herestring
  取 URL / 版本号，彻底消掉这类竞态。
- **e2e 的临时网关 id 会撞车**：`e2e-<秒>` 在同一秒内并发（或归档后重跑）会命中
  `gateway_already_exists`。改成 `时间戳 + pid + 随机数`，并对 409 重试一次。

### 变更

- **e2e 默认零副作用**：不给 `--gateway` 时临时建一台 `e2e-*` 网关取安装材料，
  结束时归档；只有显式 `--gateway <id>` 才轮换现场那台的接入券。此前默认行为是
  直接轮换现网接入券，会让运维手里那张券突然失效。
- **e2e 新增两条断言**（对应现场真实事故）：
  - install 命令的 URL 必须是 `install-all` 端点（抽错 URL 时前几条断言照样绿）；
  - 中心下发的**栈包真的能取到**（HTTP 200/206）—— 版本没录进中心 / 包没推完这类
    「装到一半才 404」的问题提前到 CI。

### 新增

- **`dev/lint.sh`** + `.github/workflows/scripts.yml`：center-stack 之前没有静态检查，
  改脚本全靠 CI 事后发现 shellcheck 告警（本轮又踩了一次）。命令与 gateway-stack 的
  `dev/lint.sh` 逐字一致（`-S warning` + `SC2006`），顺手清掉 5 处存量告警。
- **安装链路 e2e 进 CI**：push（main/beta/alpha）+ PR + **每日巡检**跑 `--contract`；
  没配 `vars.E2E_CENTER_URL` 时自动跳过。每日跑是因为「装不上」多半是现场状态漂了，
  只跑 push 触发永远看不见。

## [0.12.7-alpha] - 2026-11-05

### 修复

- **门禁的退出码约定搞错，导致 localize 每次回滚**：`--gate` 的契约是「只按阻断类 FAIL 判定、
  WARN 返回 0」，而 0.12.5/0.12.6 在 WARN 时返回 1 —— `gx.cmd` 把任何非零当失败，
  于是 `gops prj upgrade` 走到 regenerate 就回滚（现场 2026-11-05 16:42 那次）。现在改成
  「FAIL 或 stackcheck 自身退出码 2 → 2；否则 0」。
- `GATE_RENDER_FILES` / `GATE_EXTRA_GATES` 改为 `export`（由 source 进来的库消费，shellcheck
  不再当作未使用变量）。

## [0.12.6-alpha] - 2026-11-05

### 修复

- `scripts/lib/local-gates.sh` 的 shellcheck 告警（SC2034 / SC2318 / 未用变量）：与 gateway-stack
  的同名文件保持逐字一致（两边都是 `-S warning` 零告警）。

## [0.12.5-alpha] - 2026-11-05

### 组件跟版

- `CENTER_IMAGE_TAG` → **`v0.33.2-alpha`**：网关安装脚本改为 **gops 直接回源取 gateway-stack 包**
  （CA 已由脚本落进系统信任库/钥匙串），`ops-prj.yml` 的 `addr` 天然是 `{version}` 热地址 ——
  不会再被记成本地临时路径。
- `CENTER_WEB_IMAGE_TAG` 不变（`v0.25.0-alpha`）。

### 新增：栈级本地门禁（`check-stack.sh --gate`）

之前的 `--gate` 只有 stackcheck（Rust）的**配置语法**判断；2026-11-05 一天 6 次现场事故里
5 次是**部署事实不一致**，语法检查全绿。现在 `--gate` 额外跑 `scripts/lib/local-gates.sh`：

- `secrets.declared` / `secrets.mode` / `secrets.group`：有 `.wist/sec-value.yml` 就必须声明
  `secrets:`，且权限/属组与容器 gid 一致（否则 `gops sec` 静默回退旧路径）；
- `render.applied`：渲染产物比容器启动时间新 → 提醒“配置改了但进程没重载”；
- `port.owner`：`port.available` 失败时直接列出**占用者容器名**，不用现场再猜。

### 新增：安装链路 e2e（`dev/e2e-install.sh`）

向中心要 prepare / install 脚本 → `bash -n` + 关键断言（回源取包 / `GIT_SSL_CAINFO` /
系统信任库落地）→ 验 Git Proxy 真能 `ls-remote` 模板仓；`--ssh ... --run` 还能在目标机
真装并断言（`gops sec` 非空 / `ops-prj.yml` 地址可跟版 / gwlinkd 已接入）。CI 可只跑默认的
只读模式。

### 升级注意

- 只换中心镜像（`gops prj upgrade -v 0.12.5-alpha`）。
- 已经装坏 addr 的工桋工程：把 `ops-prj.yml` 的 `addr` 改成
  `url: <中心>/api/v1/releases/artifact/wist-gateway-stack/v{version}/wist-gateway-stack-v{version}.tar.gz`
  即可继续升级，不用重装。

## [0.12.4-alpha] - 2026-11-05

### 新增

- **localize 自检：中心下发的模板仓地址本代理能不能提供**。中心把 `GATEWAY_PRJ_TPL_REPO` 渲染进
  `install-all`，网关机据此 `git clone`；指到本代理却拉不到就是必然 404（2026-11-05 现场：升级成功、
  装网关才挂在 `repository not found`）。现在在 `init-git-proxy-conf.sh` 阶段就拦：
  - 短路径 `…/gateway-tx.git` → 提示实际会拉的上游路径（`<前缀>/gateway-tx.git`）；
  - 完整路径（已带前缀）→ 直接放行；
  - **多写了一层前缀**（如 `/wist/gateway-tx.git` + 前缀 `…/wist` → `…/wist/wist/…`）→ **报错并终止**，
    并打印实际会拼出的路径；
  - `GIT_PROXY_REPO_PREFIX=off`（只放行显式仓库）时，不在白名单里 → **报错并终止**；
  - 指向别的域名（直连 CNB / GitHub）→ 不检查（合法形态）。

## [0.12.3-alpha] - 2026-11-05

### 变更（默认值）

- **`GIT_PROXY_REPO_PREFIX` 默认改为「自动」**：留空（默认）/ `auto` 时取两个规则仓的**公共上级目录**
  （`…/wist/wp-rules` + `…/wist/wp-infra` → `/dy-sec/jingang-cust/wist`），该前缀下任意仓都放行 ——
  于是部署工程模板、以后新增的仓**不用现场再配一次**（0.12.1/0.12.2 的「默认空」是错的：
  升级成功但 `git clone` 仍 404，现场只能靠猜）。
  - 不写死 `/dy-sec/jingang-cust/wist`：产品默认值不带客户组结构（`WP_RULES_REPO_URL` 本就是空）；
  - 要恢复「只放行两个显式仓库」：`GIT_PROXY_REPO_PREFIX=off`；
  - ⚠ 默认更宽：该前缀下所有仓对能连到代理的客户端可读，仍由 `GIT_PROXY_ALLOW_CIDR` / mTLS 把门。

## [0.12.2-alpha] - 2026-11-05

### 修复

- **`gops prj upgrade` 不再在 `port.available` 上假失败**：Docker 会把相邻的宿主端口折叠成区间
  （`127.0.0.1:3102-3103->3102-3103/tcp`），旧版检查只认单端口，于是本栈自己的 3102/3103 没被
  算进「自己的端口」，栈运行中跑 `--gate` 就报「宿主端口已被别的进程占用」并整工程回滚。
  升 `wist-stackcheck-core` **0.1.3 → 0.1.5**（区间展开 + 宽度上限）。升级无需再先 `gops run stop`。

## [0.12.1-alpha] - 2026-11-05

### 变更（取代 0.12.0 的「第三个白名单仓」）

- **Git Proxy 改为「路径前缀映射」**（`GIT_PROXY_REPO_PREFIX`）：配了它，前缀下**任意仓**都放行
  （仍只 `info/refs` / `git-upload-pack` / `HEAD` 三个只读端点），且 `/<仓>` 自动补成 `<前缀>/<仓>`。
  例：`GIT_PROXY_REPO_PREFIX=/dy-sec/jingang-cust/wist` → `/gateway-tx.git` 实际拉到
  `/dy-sec/jingang-cust/wist/gateway-tx.git`。新增仓（如部署工程模板）不用再改代理配置。
  - 留空该变量 = 旧行为（只放行 `WP_RULES_REPO_URL` / `WP_INFRA_REPO_URL` 两个显式仓库）；
  - ⚠ 代价：前缀下**所有**仓对能连到代理的客户端可读，仍由 `GIT_PROXY_ALLOW_CIDR` /
    `GIT_PROXY_CLIENT_CERT_VERIFY` 把门；
  - `0.12.0` 的 `WP_TPL_REPO_URL` / 固定别名 `/gateway-tx` 已撤回（未在任何环境部署过）。

## [0.12.0-alpha] - 2026-11-05

### 新增

- **Git Proxy 第三个白名单仓：部署工程模板**（`WP_TPL_REPO_URL`）。中心从 0.25 起让网关安装脚本
  `git clone` 一个部署工程模板，但代理之前只放行「规则仓 / 基建仓」，
  `https://wp-git.<域名>/gateway-tx.git` 一律 404（TLS 通了也拉不到）。
  现在配了 `WP_TPL_REPO_URL`（与另两个仓必须同主机）后，代理额外放行 `/gateway-tx.git`（也收
  `/gateway-tx`）并补回上游真实路径 —— **上游仓名不必叫 gateway-tx**（例如
  `…/dayu-sec/gateway-tx-01`），于是 `GATEWAY_PRJ_TPL_REPO` 可以写代理短地址，CNB 凭据只留在中心机。
  - 现成的两个短别名（`/wp-rules`、`/wp-infra-alpha`）不受影响：模板仓不参与「公共上级目录」推算；
  - 留空 = 行为与之前完全一致（不提供模板仓）。

### 升级注意

- 走代理需同时把 `GATEWAY_PRJ_TPL_REPO` 指向 `https://<GIT_PROXY_DOMAIN>/gateway-tx.git`（443 可省端口）；
  升级后 `gops sys localize` 重建 `configs/git-proxy/nginx.conf`，`gops run start` 重建 git-proxy 容器，
  再用 `git ls-remote https://<wp-git>/gateway-tx.git` 确认白名单生效。

## [0.11.4-alpha] - 2026-11-05

### 组件跟版

- `CENTER_IMAGE_TAG` → **`v0.33.0-alpha`**（含两个安装链路修复）：
  - 全新安装不再挂在 `git clone`：`SSL_CERT_FILE` 对 GnuTLS 后端的 git 无效，已补 `GIT_SSL_CAINFO`
    （上一版 0.32.2）；
  - **中心 CA 落系统信任库**：`prepare-script` / `install-all` 会把 CA 装进
    `/usr/local/share/ca-certificates`（Debian）或 `/etc/pki/ca-trust/source/anchors`（RHEL），
    之后宿主上的 git / curl / docker / gops 直接信任这套中心，不用再摆弄环境变量。
- `CENTER_WEB_IMAGE_TAG` 不变（`v0.25.0-alpha`）。

### 升级注意

- `gops prj upgrade -v 0.11.4-alpha` 后重新生成网关安装命令：全新机器先跑环境准备
  （会把 CA 装进系统信任库），再跑安装。
- 不想动系统信任库：环境准备时加 `WIST_TRUST_CENTER_CA=0`。

## [0.11.3-alpha] - 2026-11-04

### 组件跟版

- `CENTER_IMAGE_TAG` → **`v0.32.1-alpha`**：修 macOS 上跑网关安装脚本必挂在 `gops prj import`
  （`UnknownIssuer`）—— 产物改由 curl（带中心 CA）下到本地，gops 只吃本地包。
- `CENTER_WEB_IMAGE_TAG` 不变（`v0.25.0-alpha`）。

### 升级注意

- 只换中心镜像（`gops prj upgrade -v 0.11.3-alpha` 或 `gops sys localize` + `gops run start`）；
  升级后再重新生成网关安装命令，拿到的就是修好的脚本。

## [0.11.2-alpha] - 2026-11-04

### 组件跟版

- `CENTER_IMAGE_TAG` → **`v0.32.0-alpha`**：中心新增 `agent_host_info{agent,gateway_id,hostname,host_ip}`
  序列（VM 侧不用先 join 网关就能回答「这台机器叫什么、是哪个地址」；`agent_info` 的 label 集合不变）；
  并修非 root 主机跑网关安装命令时报 `bash: TOOL_DIR?: unbound variable`（变量紧邻全角括号未写 `${VAR}`）。
- `CENTER_WEB_IMAGE_TAG` 不变（`v0.25.0-alpha`，前端本次无改动）。

### 升级注意

- 只换中心镜像：`gops prj upgrade -v 0.11.2-alpha`（或 `gops sys localize` + `gops run start`）后
  确认 center 容器是 `v0.32.0-alpha`，`GET /api/v1/version` 的 `version` 应为 `0.32.0`。

## [0.11.1-alpha] - 2026-11-04

### 组件跟版

- `CENTER_IMAGE_TAG` → **`v0.31.0-alpha`**：`GET /api/v1/version` 新增可省的 `stack_version`
  （部署版本），供页面左下角显示栈版本。
- `CENTER_WEB_IMAGE_TAG` → **`v0.25.0-alpha`**：版本块变三行（前端 / 后端 / 栈）。
- `GIT_PROXY_IMAGE_TAG` → **`1.26-alpine`**。

### 新增

- **页面左下角显示 center-stack 版本**：compose 把栈根的 `version.txt` 只读挂进 center 容器
  （`/config/stack-version.txt`）并设 `WIST_CENTER_STACK_VERSION_FILE`；后端 `GET /api/v1/version`
  多返回一个可省的 `stack_version`（与 gateway-stack 同口径：版本号只在 `version.txt` 里，
  不在镜像 / 环境变量里复制一份）。前端版本块因此变成「前端 / 后端 / 栈」三行。

## [0.10.1-alpha] - 2026-11-03

### 组件跟版（中心 0.29：agent 指标名与标签对齐规范）

- `CENTER_IMAGE_TAG` → **`v0.29.0-alpha`**。中心写入 VictoriaMetrics 的 agent 自身指标改用规范名与
  规范单位：`agent_cpu_percent` → `agent_cpu_ratio`（0–1 单核比例）、
  `agent_admin_latency_ms` → `agent_admin_latency_seconds`；序列 label `agent_id` → `agent`。
- 管理面响应字段不变（`cpuPercent` / `adminLatencyMs`），**页面无感**；换算在中心读取时做一次。
- `CENTER_WEB_IMAGE_TAG` / `VM_IMAGE_TAG` / `GIT_PROXY_IMAGE_TAG` / `PG_IMAGE_TAG` 不变。

### 升级注意

- **直接查中心 VM 的看板 / 告警需要改名**：按 `agent_cpu_percent` / `agent_admin_latency_ms` /
  `agent_id` 写的查询，从本版起不再有新数据；`agent_up` / `agent_info` / `agent_health` 名字不变
  但标签跟随改成 `agent`。历史曲线在切换点断档（不回填）。
- 升级后先 `gops sys localize` 让新 tag 落进 `.env`，再 `gops run start`。

## [0.10.0-alpha] - 2026-11-03

### 新增：程序访问凭据（跟版中心 0.28）

- `CENTER_IMAGE_TAG` → **`v0.28.0-alpha`**：中心可作为 `wist-cred` 的验证方，接收程序凭据。
  管理面 `Authorization: Bearer` 先按摘要表验，`admin` 进管理面、`read` 只读；
  `center_admin_token` 降级为 break-glass（命中记 `warn`）。
- **授权记录验签**：cred 用 Ed25519 签每条记录，中心收到时与从磁盘加载时各验一次；
  改角色 / 延长有效期 / 清撤销标记的记录会被丢弃（启动日志打印 `rejected on load`）。
- compose 新增内网端口 `CREDENTIALS_HOST_PORT`（默认 `3103`，只绑回环）。
- `scripts/init-center.sh` 启用凭据时校验 `identity/center/cred/` 四件材料齐全；
  新增 `CREDENTIALS_ENABLED` / `CREDENTIALS_BIND_IP` / `CREDENTIALS_HOST_PORT` 三个变量。
- `issuer-signing.pub` 支持**一行一把**（轮换期双跑）；`CREDENTIALS_REQUIRE_SIGNATURE='false'`
  的灰度窗口允许该文件缺失或为空，不阻断中心启动。

### 升级注意

- 需要 `wist-cred 0.4.0`（签名）与 `wist-cred-peer 0.2`（验签）已发布。
- 已接入过的现场要重跑一次 cred 接入命令，补下 `issuer-signing.pub`；旧的无签名记录
  在开启 `require_signature` 后会被丢弃，需在 cred 页面「重推」。
- 未启用 `[credentials]` 的现场行为不变（只是多了一个不监听的宿主端口映射）。

## [0.9.4-alpha] - 2026-11-01

### 变更（组件跟版：中心 0.27.1）

- `CENTER_IMAGE_TAG` → **`v0.27.1-alpha`**：修复多网关灰度发布的结果回填串台 —— 后到的回执
  不再写到前一个网关的条目上（此前第二个阶段永远停在「已下发」，`推进` 被 `409` 挡住）。
- 同一网关在计划里的条目已成功 / 已失败后，中心不再反复下发同一份计划（失败请走「重试」）。
- 纯控制面修正：无数据库迁移、无 wire 协议变化；中心前端（`v0.24.0-alpha`）不变。

## [0.9.3-alpha] - 2026-11-01

### 变更（组件跟版：中心前端 0.24）

- `CENTER_WEB_IMAGE_TAG` → **`v0.24.0-alpha`**：网关详情新增独立的「Agent 状态」tab（`/gateways/:id/agents`，
  概览不再被 Agent 卡片占位）；任务队列（`/jobs`）内容宽度收到 `--content-max`，宽屏不再拉满整行。
- **配套**：只改前端镜像，`CENTER_IMAGE_TAG`（`v0.27.0-alpha`）不变 —— 该前端版本只用到既有的
  `GET /api/v1/admin/gateways/{id}/agents`；数据面规则、授权模型、落盘路径均无变化。
- 无需数据库迁移：纯前端发布，重启 `web` 即生效。

## [0.9.2-alpha] - 2026-11-01

### 变更（发布火车：中心 0.27 + 中心前端 0.23）

- `CENTER_IMAGE_TAG` → **`v0.27.0-alpha`**：`agent_status` 新增 `node_id` / `hostname` / `ip_addresses`
  三列（`TEXT[]`），并在 `GET /api/v1/admin/gateways/{id}/agents` 读出；**存量库启动自动补列**
  （`PgStore::connect` 每次启动整份执行 `initdb/01_schema.sql`，新增 `ALTER TABLE … IF NOT EXISTS`），
  不需要人工迁移。
- `CENTER_WEB_IMAGE_TAG` → **`v0.23.0-alpha`**：网关详情「Agent 状态」卡片显示 **hostname / IP**
  （悬停看 `node_id`），一个网关下几十台机器时能分清谁是谁。
- **配套**：网关 ≥ `0.33.0-alpha`（环回 Agent 明细面）+ gwlinkd ≥ `0.19.0-alpha`（60s 代报）；
  数据面规则、授权模型、落盘路径均无变化。

### 已知（与本次无关）

- `./dev/push-images.sh` 报 `postgres:16` 在 TCR 上不存在、且当前账号无 `cloud/postgres` 的 push 权限
  （`unauthorized`）。**只影响把镜像源指到 TCR 的部署**；compose 默认仍走 docker.io，不受影响。
  补推需要换一个有 push 权限的账号后重跑该脚本。

## [0.9.1-alpha] - 2026-10-30

### 变更（组件跟版：镜像通道改为可勾选）

| 变量 | 旧 | 新 |
|---|---|---|
| `CENTER_IMAGE_TAG` | `v0.26.0-alpha` | **`v0.26.1-alpha`** |
| `CENTER_WEB_IMAGE_TAG` | `v0.22.0-alpha` | **`v0.22.1-alpha`** |

带来的能力：录入安装包时**可勾选是否经 githubproxy**（默认勾选），取消即直连 `github.com`。
来源配置里的 `github_proxy` 仍是通道地址本身：不配 = 没有勾选框、也不会有通道。

> 现场升级：`gops sys localize` + 重建 `center` / `web`。若在 `.env` / `sys_value.yml` 里覆盖了两个 tag，需同步改掉（覆盖值优先）。

## [0.9.0-alpha] - 2026-10-30

### 新增（组件跟版 + GitHub 镜像通道）

| 变量 | 旧 | 新 |
|---|---|---|
| `CENTER_IMAGE_TAG` | `v0.25.0-alpha` | **`v0.26.0-alpha`** |
| `CENTER_WEB_IMAGE_TAG` | `v0.21.0-alpha` | **`v0.22.0-alpha`** |

- **`[[packages.sources]].github_proxy`**：GitHub 制品的**镜像 / 加速通道**（每组件一份，本栈默认
  全部配 `https://githubproxy.cc`）。与 COS 同一套逻辑：**解析 GitHub Release 时就把
  `artifact_url` 写成 `<通道>/<https://github.com/...>`**，录入进库、下发给网关的就是镜像地址，
  安装 / 升级脚本只管照 URL 下载。某组件不配 = 直连 github.com（不隐式走第三方代理）。
  现场改通道 / 关掉：改渲染出的 `wist-center.toml` 对应 `[[packages.sources]]` 再重建 `center`。
- 管理前端跟版 `v0.22.0-alpha`：录入页在「GitHub Release」下提示该组件走的镜像通道。

> 现场升级：先等 `ghcr.io/dayu-sec/wist-center:v0.26.0-alpha` 发布完，再拉本栈、
> `gops sys localize`、`gops run start`（`CENTER_IMAGE_TAG` 已同步改）。

## [0.8.1-alpha] - 2026-10-30

### 变更（组件跟版：安装流程走新中心）

| 变量 | 旧 | 新 |
|---|---|---|
| `CENTER_IMAGE_TAG` | `v0.24.1-alpha` | **`v0.25.0-alpha`** |

带来的能力：网关「全量安装」改为 clone 部署工程（不再是 `gops prj new`），
`GATEWAY_PRJ_TPL_REPO` 真正生效；安装材料不全时 503 会点名缺哪个组件。

> 现场升级：`gops prj upgrade`（或栈目录 `git pull` + `gops sys localize`）拉本栈后重建
> `center`；若现场在 `.env` / `sys_value.yml` 里覆盖了 `CENTER_IMAGE_TAG`，需同步改掉（覆盖值优先）。

## [0.8.0-alpha] - 2026-10-30

### 新增

- **`GATEWAY_PRJ_TPL_REPO`**：网关部署工程（ops-prj）模板仓库。中心生成的「网关全量安装」命令
  clone 它来落工程（替代 `gops prj new`），默认
  `https://wgc-git.beta.jingang.cloud/gateway-tx.git`；渲染进 `wist-center.toml` 的
  `[artifacts] gateway_project_repo`。现场换仓库：在 ops-prj 的
  `values/<系统名>/sys_value.yml` 覆盖本项，`gops sys localize` 即生效。
- 网关安装的前置依赖多了 `git`（「环境准备」脚本会自动补装）。

### 升级注意

- 该变量需 **`wist-center >= 0.25.0-alpha`** 才生效：旧版中心不认识 `[artifacts] gateway_project_repo`，
  仍用内置默认地址（当前两者相同，所以**不冲突**）。中心镜像已在 `0.8.1-alpha` 抬到
  `v0.25.0-alpha`。

## [0.7.1-alpha] - 2026-10-29

### 变更（组件跟版：兼容性检查与展示）

三个镜像 tag 跟到对应仓库当前发布版（`sys/setting/vars.yml` 改，`gops sys update` 重新生成
`sys/merged_vars.yml`）：

| 变量 | 旧 | 新 |
|---|---|---|
| `CENTER_IMAGE_TAG` | `v0.23.0-alpha` | **`v0.24.1-alpha`** |
| `CENTER_WEB_IMAGE_TAG` | `v0.20.0-alpha` | **`v0.21.0-alpha`** |
| `GATEWAY_IMAGE` | `…/wist-gateway:v0.17.0-alpha` | **`v0.27.0-alpha`** |

带来的能力：中心发布 / 建计划 / 批准计划按包内 `compat.json` 做升级兼容检查（`409 release_incompatible` /
`rollout_target_incompatible`），包管理页展示「兼容范围 + 检查结果」；中心生成的网关安装命令指向当前网关版。

> 现场升级：`gops prj upgrade` 拉本栈后重建 `center` / `center-web`；现场若在 `.env` 里覆盖了上述
> 变量，需同步改掉（覆盖值优先于产品默认）。

## [0.7.0-alpha] - 2026-10-29

### 变更（需检查现场 values）

- **产品默认值不再绑定客户仓库地址**：`WP_RULES_REPO_URL` / `WP_INFRA_REPO_URL` 的默认值改为**空**
  （此前写死 `https://cnb.cool/dy-sec/jingang-cust/wist/wp-rules|wp-infra`）。模板从此不含任何
  客户 / 仓库路径，换客户不必改本仓。
  - 两项都留空时中心**照常启动**：`[wparse_release] enabled = false`（发布页没有 ④/⑤），
    Git Proxy 白名单为空（拒绝一切 git 请求，网关 `project_remote` 拉不到规则）；
  - `scripts/init-center.sh` / `scripts/init-git-proxy-conf.sh` 会打印一行提示（不阻断 localize）；
  - **升级注意**：老现场若一直靠默认值（values 里没写这两项），升级后会被置空 ——
    升级前先在 `values/<系统名>/sys_value.yml` 里显式写上两个 URL。

## [0.6.0-alpha] - 2026-10-28

### 新增

- **Git Proxy 支持双向证书（mTLS）**：`GIT_PROXY_CLIENT_CERT_VERIFY=off|optional|on`（默认 `off`）。
  网关的客户端证书直接复用 CA-G（与中心网关面同一套 per-gateway 身份），中心侧只挂 CA-G 的
  **公钥证书**；access log 新增 `verify=`，建议先 `optional` 观测覆盖率再切 `on`。
  注：网关侧要让 wparse 把证书交出去需上游支持（wp-labs/warp-parse#371），在此之前停在
  `optional` 是安全的（不拦流量）。
- **Git Proxy 可用独立域名**：`GIT_PROXY_DOMAIN`（默认空 = 沿用 `API_WGC_DOMAIN`），并**自动加入
  服务器证书 SAN** —— 网关可改用 `https://wp-git.<zone>/...` 拉取；配合主机第二个 IP 与 443
  即可去掉端口（证书复用同一张叶，CA 不动，网关无需重入网）。
- **Git Proxy 短路径**：`GIT_PROXY_SHORT_PREFIX`（留空 = 自动取两个仓库 URL 的公共上级目录，
  `off` 关闭）让 `https://<wp-git>:<端口>/wp-infra` 等价于长路径。
  别名命中后 `rewrite ... last` 回到同一组全路径白名单 —— 端点限制 / 限流 / 上游凭据只有一份，
  白名单没有变宽（仍不是通用反代）。
  网关侧改用短地址的顺序：**先升 Center，再改 `WPARSE_PROJECT_*_REPO`**。
- **dev 也能起 Git Proxy**：`./dev/svc.sh start proxy`，复用发布态已渲染好的 `nginx.conf` 与站点证书。
- **补齐缺失的渲染脚本** `scripts/init-git-proxy-conf.sh`：此前 `git-proxy.value.json` 没有生成者
  （README 说“由脚本写入”但仓里没有），**全新的现场会在渲染阶段失败**。

### 变更（**破坏性**：需改现场 values）

- **两个变量改名**：`CENTER_BIND_IP` → **`CENTER_API_BIND_IP`**、`CENTER_HOST_PORT` →
  **`CENTER_API_HOST_PORT`**。center 有两个 listener（网关面 API / 管理面），旧名看不出是哪一面；
  改名后与既有的 `CENTER_ADMIN_BIND_IP` / `CENTER_ADMIN_HOST_PORT` 成对。
  - **升级必做**：把 `values/<系统名>/sys_value.yml` 里的旧键改名。
    **gops 对 values 里的未知键不报错**（只进 `.env`），不改会被静默忽略 →
    `BIND_IP` 回落到 `0.0.0.0`（扩大暴露面）、`HOST_PORT` 回落到 `3100`（alpha 上网关连不上中心）。
  - **已加守卫**：`scripts/check-stack.sh` 发现旧键仍在环境里 → 退出码 2（FAIL），
    localize 末尾的 `--gate` 会阻断启动并打印改名指引。

## [0.5.6-alpha] - 2026-10-28

### 变更

- **中心后端跟版 `v0.23.0-alpha`**：从远程下载安装包不再挂在一次请求里 —— 发布端点只落一条
  持久化任务，worker 串行执行「取包 → 核对 sha256 → 镜像 → 落库」，带 `Prefer: respond-async`
  直接回 `202`。新增通用任务读面（`GET /api/v1/admin/jobs`）、仅排队中可取消、终态任务按
  `WIST_CENTER_JOB_RETENTION_DAYS`（默认 7 天）清理。中心重启时残留的「执行中」任务会自动
  排回队列。`/releases/*` 与 `/release-jobs/*` 的路径与回执形状不变。
- **管理前端跟版 `v0.20.0-alpha`**：
  - 新增「任务队列」页（`/jobs`）：能看到中心在忙什么、进度、失败原因，**排队中可取消**，
    有在飞任务时自动刷新。以前只在录入页按组件看得到下载任务。
  - 发布目标可以**逐台勾选**（升级安装 / Agent 包 / 知识库）：默认全选在线，可取消 / 加回，
    **选中的范围就是灰度切分的范围**（目标 0 台时禁止提交）。
- **`sys/db/initdb/01_schema.sql` 同步到中心 0.23.0**：补上之前落下的
  `gwlinkd_version`、`gateway_customer_bindings`、`gateway_binding_audit`，以及本次的 `jobs` 表
  （含 `subject` 列、认领 / 清理 / 主体索引与历史行回填）。

### 升级注意

- 两个镜像都换：`CENTER_IMAGE_TAG=v0.23.0-alpha`、`CENTER_WEB_IMAGE_TAG=v0.20.0-alpha`，
  然后 `gops run start`。
- 中心启动时会自己对库做一次幂等迁移（建表 / 补列 / 回填 `subject`）；**生产库若不给应用
  DDL 权限**，请先按 `sys/db/initdb/01_schema.sql` 手工跑一遍，否则 `jobs` 表不存在时
  发布与任务队列会直接报错。
- 任务保留期是环境变量：默认 7 天；`0` 或负数表示不清理（脏值也按不清理，不会回退默认）。

## [0.5.5-alpha] - 2026-10-27

### 变更

- **管理前端跟版 `v0.17.0-alpha`**（两个前端口径一起发，后端不动，仍是 `v0.22.2-alpha`）：
  - **发布执行记录支持归档 / 取消归档**：终结态（完成 / 失败 / 取消）的计划卡可收起进「已归档」分区，
    两个分区都带计数；执行中（draft / rolling）的计划不提供归档（避免把未批/未推完的计划藏起来）。
  - **安装包管理页新增组件快捷筛选**：「在用 / 已过期」之外再按组件收窄（胶囊带当前状态下的包数），
    选中的组件在当前状态下无包时给明确空态。

### 升级注意

- 只换前端镜像：站点 `.env` 的 `CENTER_WEB_IMAGE_TAG` 跟到 `v0.17.0-alpha` 后 `gops run start`。
- 归档是**标记**：中心只对终结态做归档，计划与逐目标条目全留；旧中心不提供 `archived_at` 时
  前端按“未归档”处理，不会报错。

## [0.5.4-alpha] - 2026-10-26

### 变更

- **管理前端跟版 `v0.15.0-alpha`**：与网关控制台统一视觉 —— 深色底改用深海军蓝 `#0a1220`、
  主色从靛蓝换为紫罗兰 `#8b5cf6`（favicon / 品牌蜂巢 / `theme-color` 同步）；
  右上角状态胶囊把“吃了示例数据”从“未设置 token”里拆出来，不再看起来像鉴权出错。

## [0.5.3-alpha] - 2026-10-25

### 变更

- **中心后端跟版 `v0.22.2-alpha`**，**管理前端跟版 `v0.14.1-alpha`**：
  - 绑定在数据面没生效时（网关回执 `wparse_applied=false`），把网关给的原因写进绑定记录，
    页面不再只显示「已下发」。
  - 网关详情页分四个分区 —— 概览 / 绑定客户 / **运行时控制** / 升级；
    每个分区是独立路由（`/gateways/:id/binding|runtime|upgrade`），刷新与分享都能回到同一分区。
  - 绑定客户页新增「**下发记录**」：命令 ID、队列状态（排队中 / 执行中 / 已完成 / 失败 / 过期）、
    回执状态、数据面是否真的生效、未生效原因，在飞时自动刷新。

### 升级注意

- 「重启 gwlinkd」需要 **`wist-gwlinkd ≥ 0.17.1-alpha`**：旧版在 macOS system 域下
  会静默失败（回执说已重启，进程其实是旧的）。

## [0.5.2-alpha] - 2026-10-25

### 变更

- **管理前端跟版 `v0.13.1-alpha`**：修复运行中的网关看不到「绑定客户」入口的问题 ——
  从网关列表点进来的详情页（`/gateways/:id`）现在同样展示绑定面板与当前绑定，
  不再只能从「接入材料」页操作。

## [0.5.1-alpha] - 2026-10-25

### 变更

- **中心后端跟版 `v0.22.0-alpha`**：网关可以绑定客户（业务身份），绑定状态（已下发 / 已生效 /
  漂移 / 失败）可见，并支持换绑审计；中心启动时自动补建相关表。
- **管理前端跟版 `v0.13.0-alpha`**：详情页展示当前绑定与换绑审计，漂移时有明确告警；
  绑定失败不再被当成成功。

### 升级注意

- 绑定能力需要 `wist-gwlinkd ≥ 0.17.0-alpha` 才能落到数据面；旧版会明确拒绝，页面显示未生效。
- 中心库会自动补表（`gateway_customer_bindings` / `gateway_binding_audit`）；若生产库不给应用 DDL 权限，
  请手工执行包内 `docker/initdb/01_schema.sql`。

## [Unreleased]

### 新增

- **栈级配置检查 `wist-stackcheck`**（`tools/stackcheck`，Rust lib + bin）：15 项只读判据，覆盖
  渲染新鲜度、占位值、两个域名、密钥/私钥权限、站点身份文件、证书 SAN、compose 挂载与 localize
  落点、现场态 `public_url`、PG 建表脚本、宿主端口、镜像可达。
  - `scripts/check-stack.sh`：按本机 triple 选预编译件；开发态回落 `cargo run`；找不到就退出 2。
  - `flow localize` 末尾加 `--gate` 守门（只拦阻断类 FAIL），新增 `flow diagnose` 把 `checks[]`
    追加到 `GOPS_DIAGNOSE_RESULT`。
  - 发布包按 triple 追加三份二进制（`bin/<triple>/wist-stackcheck`），仍是单包单地址。
- 判据按 `StackProfile` 参数化（路径/变量/挂载对都在 `tools/stackcheck/src/profile.rs`），
  与 `wist-gateway-stack` 的栈级检查方案同一套输出契约。

### 工程

- **通用引擎抽到公共仓 `wist-stack-tools/stackcheck-core`**（tag 固定）：Flow Result / CLI /
  渲染/密钥/挂载/端口/镜像/compose/x509 只有一份实现；本仓只保留 center profile、TLS 策略与薄 main。
  `tools/stackcheck/src/checks.rs` 从 2934 行降到 1311 行。

### 修复

- `scripts/init-center.sh` 把 `wist-center.value.json` 收紧到 **600**（含 DB 应用账号口令）；
  内容无变化的幂等分支也会修正既有 644 权限。
- 端口占用检查按 compose 的 `*_BIND_IP` 探测，并正确解析 `docker ps` 的**多行**输出
  （此前每行第一个映射会被静默漏掉，导致把本栈自己的端口误报成冲突）。
- 检查器边界收紧：长语法 compose 挂载只在**本条目**内找 `target`（不再把上一个的 target 配给下一个）；
  端口支持 `[::1]:…` 与行内 `ports: […]`；`.env` 存在但读不了时不再静默回落默认值；
  只有渲染产物、找不到值文件/模板时报 WARN（不报假绿）。

## [0.5.0-alpha] - 2026-10-22

### 组件

- **中心后端 `CENTER_IMAGE_TAG` → `v0.21.0-alpha`**：规则/配置发布纳入统一审批——
  `publish` 只建 `draft` 发布计划，批准后由中心经 wparse-proxy 入队，并把命令结果回填到计划条目。
- **中心前端 `CENTER_WEB_IMAGE_TAG` → `v0.12.0-alpha`**：④/⑤ `wparse-rules` / `wparse-infra` 改走计划审批；
  发布页按「运行时 / 内容与配置」分组；逐台执行反馈拆分「消息 / 日志路径」，详情与日志路径支持点击复制。
- 两个组件必须**成对升级**：`center-web 0.12` 依赖 `center ≥ 0.21`（旧中心返回 `targets` / `errors`，页面会报契约漂移）。

### 移除

- **取消对 WarpStation 的集成**：删除 `warp-station` / `warp-toolchain` 服务、`station-toolchain` 卷、
  `STATION_*` / `WARPPARSE_*` / `WEB_WGS_DOMAIN` 变量，以及 `scripts/init-station.sh`、
  `scripts/provision-station-device.sh`、`sys/configs/station/`、`sys/sandbox/`、`sys/station/default_configs/`。
- `db-init` 不再创建 `station_app` 角色与 `wp-station` 库；`web` 不再提供 `station.*` 虚拟主机与 basic auth。
- `sys-prj.yml` 移除 `knowledge/station` 的 ignore/protect/backup 与 `SEC_STATION_*` 注入。

### 保留

- Center 的 `[wparse_release]`（tag 列表）、`wparse-proxy`（`:3101`）、`git-proxy`（`:8443`）保持不变：
  规则/配置发布通道仍可独立使用，不依赖 WarpStation。

### 升级提示（手动清理，脚本不会自动删数据）

- 目录：`configs/station/`、`identity/station/`；`knowledge/station/`（含两个 Git 工作副本）按需保留或自行备份后删除。
- 容器/卷：`docker volume rm wp-station-toolchain`（容器由 `up -d --remove-orphans` 清理）。
- 数据库（如不再需要）：`DROP DATABASE "wp-station"; DROP ROLE station_app;`。
- `.wist/sec-value.yml` 中的 `station_db_password` / `station_web_password` / `wp_git_push_*` 可删除；
  `wp_git_pub_*` 仍被 Git Proxy 与 `[wparse_release]` 使用。

## [0.4.1-alpha] - 2026-10-22

### 修复

- **中心后端 `CENTER_IMAGE_TAG` → `v0.20.1-alpha`**：修复规则 / 配置发布时 tag 带 `v` 前缀导致的 500
  （wparse 的 `version` 字段期望版本号，Center 现在统一去掉前导 `v`）。

## [0.4.0-alpha] - 2026-10-22

### 变更

- **中心后端 `CENTER_IMAGE_TAG` → `v0.20.0-alpha`**：规则 / 配置发布入口（`wparse-rules` / `wparse-infra`）。
- **中心前端 `CENTER_WEB_IMAGE_TAG` → `v0.11.0-alpha`**：发布页新增两个入口，选 tag 后直接发布。

### 新增

- **Center 规则 / 配置发布入口**：`[wparse_release]` 由 `WP_RULES_REPO_URL` / `WP_INFRA_REPO_URL`
  渲染；两个都配了才 `enabled = true`，只配一个时保持关闭并告警。
- tag 读取复用 `.wist/sec-value.yml` 的 `wp_git_pub_token`（`${SEC_WP_GIT_PUB_TOKEN}`）；
  CNB 访问令牌需补 `repo-release:r`（`repo-code:r` 只够 Git clone/fetch）。

### 兼容

- 未配置两个 repo 的现场不受影响；Center 不会因缺少 token 占位而拒启（repo 段整段不渲染）。

## [0.3.9-alpha] - 2026-10-21

### 变更

- **中心后端 `CENTER_IMAGE_TAG` → `v0.19.7-alpha`**：升级计划一律带 `artifact_sha256`（与 `artifact_url` 同源）。
  宿主工具（`galaxy-ops` / `galaxy-flow`）是 gwlinkd 就地把二进制覆盖掉，制品名不是内容寻址 ——
  没有摘要就没有内容校验，而 gops 又是后续升级的执行者。

### 升级注意

- 网关侧配合 `wist-gwlinkd 0.16.3+` 才能把摘要用到 gops 路径的取件校验；不升也能跑（摘要“有才核”）。
- 发布记录有摘要但与制品字节不符时，升级会在取件阶段失败（fail-closed）。

## [0.3.8-alpha] - 2026-10-21

### 变更

- **中心后端 `CENTER_IMAGE_TAG` → `v0.19.6-alpha`**：网关控制命令（体检 / 重启 gateway / 重启 gwlinkd）
  的管理面（`POST/GET …/diagnose`、`POST …/restart`、`GET …/commands/{id}`）。
- **中心前端 `CENTER_WEB_IMAGE_TAG` → `v0.10.9-alpha`**：网关详情页「运行时操作」面板
  （三个按钮 + 体检报告 + 重启进度）。

### 升级注意

- 控制命令的**执行侧**是 gwlinkd：栈升级后还需要中心侧升级到 `wist-gwlinkd 0.16.2+`，否则命令会停在
  `pending` 直到 60s 后变 `expired`。
- `gateway_commands` 新增 `kind` 列：中心启动时随 schema 幂等补列，无需手工 DDL。

## [0.3.7-alpha] - 2026-10-21

### 变更

- **中心前端跟随上游**：`CENTER_WEB_IMAGE_TAG` → `v0.10.8-alpha`（中心后端不变，仍 `v0.19.5-alpha`）。
  该版本修复**网关态势页整页白屏**：CPU / 内存的历史序列整列为空时，趋势行把空数组当成有值、
  直接取 `points[0].x` 抛 `TypeError`，React 卸载整棵组件树 —— 表现为页面闪一下变空白。

## [0.3.6-alpha] - 2026-10-21

### 变更

- **中心组件跟随上游**：`CENTER_IMAGE_TAG` → `v0.19.5-alpha`、`CENTER_WEB_IMAGE_TAG` → `v0.10.7-alpha`。
  网关详情页与接口新增 **gwlinkd 自身版本**（与网关容器版本、gops / gx 并列），自更新进度能在页面与
  `gateway_gwlinkd_info` 指标上直接核对；中心落库新增 `gwlinkd_version` 列（重启自动补列）。

### 修复

- **镜像同步脚本可用了**：`dev/push-images.sh` 改用 `--project-directory`，让 compose 的相对路径按
  栈根解析（此前会去找 `sys/configs/...`，缺 station.env 就直接报错）。
- **WarpStation 沙盒 / 工具链**：随栈交付 `sys/station/default_configs` 并挂进容器
  （`/app/default_configs`）；工具链复制补上 `wpadm / wfadm / wprescue`；去掉从未生效的
  `WARP_STATION_SKIP_SANDBOX`。

### 移除

- **`CENTER_EXTRA_SANS` 配置项**：证书 SAN 只从 `CENTER_DOMAIN` / `API_WGC_DOMAIN` / `WEB_WGS_DOMAIN`
  （+ localhost / 127.0.0.1）派生。现场若用其它名字访问中心，应让那个名字成为上述域名之一，
  而不是再加一个补充列表。

  ⚠️ **升级注意**：本项删除后，下一次 `init-center.sh` 会按新的 SAN 集合**重签叶证书**（CA 不变）。
  若现场正用额外域名访问中心，请先把网关侧地址改成证书内已有的域名，再执行。

## [0.3.5-alpha] - 2026-10-21

### 变更

- **WarpStation 工具链基镜像 `WARPPARSE_IMAGE_TAG` `0.30.0-alpha` → `0.31.1-alpha`**，
  与 `wist-gateway-stack 0.1.52` 对齐。两边必须同版本：规则在网关上跑（`WPARSE_TAG`），
  在 WarpStation 里校验 / 生成（本变量）；错版本会让「校验通过但发布后跑不起来」。

## [0.3.4-alpha] - 2026-10-20

### 变更

- **镜像钉子抬到 `wist-center v0.19.4-alpha` + `wist-center-web v0.10.6-alpha`**：失败任务的
  日志摘要除目录外还带 **任务 ID**，管理面在「任务日志」标题上直接显示 —— 同一份计划重试
  会换 `task_id`，只有目录路径容易看串。
- `sys/db/initdb/01_schema.sql`：`gateway_commands` 补 `task_id` 列（`IF NOT EXISTS`）。

> 网关侧需 `wist-gwlinkd ≥ 0.15.7`。

## [0.3.3-alpha] - 2026-10-20

### 变更

- **镜像钉子抬到 `wist-center v0.19.3-alpha` + `wist-center-web v0.10.5-alpha`**：失败任务
  （升级 / Agent 包 / 知识包 / 规则发布）的日志摘要现在随回执上中心并入库，管理面计划
  条目下多一个「任务日志」折叠块，展开就是现场。网关侧需 `wist-gwlinkd ≥ 0.15.6`。
- `sys/db/initdb/01_schema.sql`：`gateway_commands` 加 `log_dir` / `log_excerpt` 两列
  （`CREATE TABLE IF NOT EXISTS` + `ALTER TABLE ... IF NOT EXISTS`，老库自动补）。

> 现场迁移：`values/<系统名>/sys_value.yml` 里显式钉的 `CENTER_IMAGE_TAG` /
> `CENTER_WEB_IMAGE_TAG` 需同步到 `v0.19.3-alpha` / `v0.10.5-alpha`。

## [0.3.2-alpha] - 2026-10-20

### 变更

- **镜像钉子抬到 `wist-center v0.19.2-alpha` + `wist-center-web v0.10.4-alpha`**：
  0.19.2 把 gwlinkd 回执里的任务日志目录规范化成 `entries[].log_dir`（不再是只能从
  `detail` 里正则捞），0.10.4 的前端据此直接展示日志目录。
  两端的任务日志也补齐了：gwlinkd `0.15.3` 修了脱敏漏项（`Authorization: Basic/Digest`、
  `x-api-key`、JSON 形态的 `"token":"..."`）、目录名消毒与保留策略。

> 现场迁移：`values/<系统名>/sys_value.yml` 里显式钉的 `CENTER_IMAGE_TAG` /
> `CENTER_WEB_IMAGE_TAG` 需同步到 `v0.19.2-alpha` / `v0.10.4-alpha`，否则覆盖优先生效。

## [0.3.1-alpha] - 2026-10-20

### 修复

- **`CENTER_IMAGE_TAG` 默认值提升到 `v0.19.1-alpha`**。0.19.0 的面分离把公网 listener 收窄成
  `/api/v1/gateway/**` + `/api/v1/version`，漏掉了 `/api/v1/releases/artifact/**` ——
  结果是 **gwlinkd / 网关侧任何制品下载都 404**（文件在 `artifacts/` 里，但两个 listener
  都不放行）。升级到这个栈版本前，现场若钉的是 `v0.19.0-alpha`，网关升级、agent 包下发都会失败。
  0.19.1 已把该前缀纳入网关面白名单；本栈默认值同步，并加了防回归测试：
  **注册的每一条 `/api/...` 路由都必须被某个 listener 面放行**。

> 现场迁移：`values/<系统名>/sys_value.yml` 里若显式钉了 `CENTER_IMAGE_TAG: v0.19.0-alpha`，
> 需一并改为 `v0.19.1-alpha`（否则覆盖优先生效，仍会跑旧镜像）。

## [0.3.0-alpha] - 2026-10-20

### 新增

- **管理面 / 网关面分离（需 `wist-center` ≥ 0.19.0）**：中心的 `[server] admin_addr` 由模板渲染
  （容器内 `3102`），两侧 listener 的路由**互斥**：
  - 网关面 `listen_addr`（宿主 `CENTER_HOST_PORT`，**公网**，mTLS）：只挂 `/api/v1/gateway/**` + `/api/v1/version`；
  - 管理面 `admin_addr`（宿主 `CENTER_ADMIN_HOST_PORT`，默认只绑回环）：只挂 `/api/v1/admin/**` + `/api/v1/version`；
  - 白名单外统一 404 —— admin token 泄露也打不到公网 listener 上的管理 API。
- **`*_BIND_IP` 按面绑定**：`CENTER_BIND_IP` / `GIT_PROXY_BIND_IP` 对外（`0.0.0.0`），
  `CENTER_ADMIN_BIND_IP` / `WEB_BIND_IP` / `PG_BIND_IP` / `VM_BIND_IP` / `WPARSE_PROXY_BIND_IP`
  默认 `127.0.0.1`。内网开放时改成内网网卡 IP，**不要**把管理面 / 数据库改成 `0.0.0.0`。
- **域名三分**：`CENTER_DOMAIN` → `WEB_WGC_DOMAIN`（管理面 / Web UI）；新增 `API_WGC_DOMAIN`
  （网关面：`public_url`、gwlinkd 直连 `3100`、Git Proxy）与 `WEB_WGS_DOMAIN`（原 `STATION_DOMAIN`，
  WarpStation Web）。服务器证书 SAN 同时包含三者；留空时分别派生 `api.` / `station.` 前缀。
- **`scripts/provision-station-device.sh`** 入库（README 已引用）：设备地址默认 `API_WGC_DOMAIN`，
  Center API 指管理面端口，设备 token 走 `gops sec`。

### 变更

- `web` 的 `/api/` 反代从 `center:3100` 改为 **`center:3102`（管理面）**；前端宿主端口改由
  `${WEB_BIND_IP}:${WEB_HOST_PORT}` 控制（默认仍只绑 `127.0.0.1`）。
- `CENTER_IMAGE_TAG` 默认值提升到 **`v0.19.0-alpha`**（`admin_addr` 需要该版本才生效）。

### 变量改名（现场 `values/<sys>/sys_value.yml` 需同步）

本次把系统变量按「镜像 / 宿主端口 / 域名」重新命名（只改名字，语义不变）：

| 旧名 | 新名 |
|---|---|
| `WIST_SPC` / `NGINX_SPC` / `WARP_SPC` | `CENTER_REGISTRY` / `GIT_PROXY_REGISTRY` / `WARPPARSE_REGISTRY` |
| `CENTER_TAG` / `WEB_TAG` | `CENTER_IMAGE_TAG` / `CENTER_WEB_IMAGE_TAG` |
| `VM_TAG` / `STATION_TAG` / `WARPPARSE_TAG` / `NGINX_TAG` / `PG_TAG` | `VM_IMAGE_TAG` / `STATION_IMAGE_TAG` / `WARPPARSE_IMAGE_TAG` / `GIT_PROXY_IMAGE_TAG` / `PG_IMAGE_TAG` |
| `CENTER_PORT` / `CENTER_ADMIN_PORT` / `WEB_PORT` / `PG_PORT` | `CENTER_HOST_PORT` / `CENTER_ADMIN_HOST_PORT` / `WEB_HOST_PORT` / `PG_HOST_PORT` |
| `VM_PORT` / `STATION_PORT` / `GIT_PROXY_PORT` / `WPARSE_PROXY_PORT` | `VM_HOST_PORT` / `STATION_HOST_PORT` / `GIT_PROXY_HOST_PORT` / `WPARSE_PROXY_HOST_PORT` |
| `RETENTION_PERIOD` | `VM_RETENTION_MONTHS` |
| `PG_USER` / `PG_PASSWORD` | `PG_SUPERUSER` / `PG_SUPERUSER_PASSWORD` |
| `STATION_MODELS_REPO_URL` / `STATION_INFRA_REPO_URL` | `WP_RULES_REPO_URL` / `WP_INFRA_REPO_URL` |
| `STATION_PROJECT_MODELS_DIR` / `STATION_PROJECT_INFRA_DIR` | `STATION_MODELS_DIR` / `STATION_INFRA_DIR` |
| `CENTER_DOMAIN` / `PUBLIC_API_DOMAIN` / `STATION_DOMAIN` | `WEB_WGC_DOMAIN` / `API_WGC_DOMAIN` / `WEB_WGS_DOMAIN` |

旧名不会被识别（不会报错，但覆盖会静默失效）。升级时按上表改现场值文件。

## [0.2.3-alpha] - 2026-10-20

### 变更

- **`sys localize` 的 gops 版本门禁提升到 2.9**：`secrets.mode` / `perms.services` 需要 gops ≥ 2.9；
  旧版（2.8）会在解析 `sys-prj.yml` 时因未知字段 `mode` 失败。门禁现在直接检查 `gops --version`，
  并提示 `gops self update --channel alpha`。
- 与 0.2.2 的密钥组共享模型配套；无配置/行为变化。

## [0.2.2-alpha] - 2026-10-20

### 变更

- **密钥改为“组共享”模型（需要 gops ≥ 2.9）**：`.wist/sec-value.yml` 不再要求属主为 root/999，
  而是 **属主 = 部署账号、属组 = 容器 gid(999)、`secrets.mode: "0640"`**。部署账号按 owner 读、
  center 按 group 读；`gops sys perms --apply` 只做 chmod/chgrp，**不需要 root、不 chown 到容器 uid**。
- **`sys-prj.yml: perms.services.postgres { uid: 999, gid: 999 }`**：官方 postgres 以 root 启动、
  `gosu` 到 999 后才读 `/docker-entrypoint-initdb.d`；该声明让 `sys/db/initdb` 按 999 对齐，
  避免它被当作 root 服务跳过。
- `sys localize` 的 gops 版本门禁提升到 **2.9**（2.8 的 `secrets` 节是 `deny_unknown_fields`，
  会拒绝 `secrets.mode`）。

### 文档

- README 与初始化脚本（`init-center.sh` / `init-station.sh` / `init-web-conf.sh`）的密钥说明从
  `600` 改为 `0640`（属主=部署账号、属组=999），并补充一次性前置 `usermod -aG 999 <deploy>`
  与“不 chown 给容器 uid、不提权”的说明。

## [0.2.1-alpha] - 2026-10-20

### 新增

- **统一 Web 入口**：中心与 WarpStation 共用一个 nginx、一个端口（`WEB_PORT=2443`），
  按 `server_name` 分流；WarpStation 虚拟主机带 basic auth。证书 SAN 自动包含两个域名。
- **`sys-prj.yml: secrets` 声明密钥文件**，`gops run` / `gops sec` 共用一套加载与校验；
  `secrets.expose` 按消费方（`run` / `localize` / `sec`）限定注入范围。
- **`scripts/lib/sec.sh`**：宿主机侧脚本读取密钥的唯一入口（转调 `gops sec get`），
  删掉 4 份手写 YAML 解析。

### 变更

- **WarpStation 工作区独立挂载**：`knowledge/station/`（原 `configs/station/gitea/`），
  不再落在 `configs/` 下；首次为空时由 `init-station.sh` 从外部 Git 克隆。
- **密钥是运维输入**：`center_admin_token` / `center_hmac_secret` / `center_db_password` /
  `station_db_password` / `station_web_password` 与 Git 读写 token 必须在
  `.wist/sec-value.yml`（600）预先提供；`gops sys localize` 只校验，缺失/为空直接报错，
  不再生成、补键、迁移或改写文件。
- `STATION_GITEA_ROOT_DIR` → **`STATION_KNOWLEDGE_DIR`**（默认 `./knowledge/station`）。


## [0.2.0-alpha] - 2026-10-19

### 新增

- **WarpStation 规则管理 / 发布控制台**：`warp-station`（v0.2.14-alpha）+ 真实 WarpParse
  工具链命名卷 + WarpStation Web（仅绑 `127.0.0.1:18081`）。`wparse__models` / `wparse__infra`
  两个工作副本随 `configs/station` 落盘，版本化仍走外部私有 Git（git-only，不调 API）。
- **Center Git Proxy**：nginx 只读反代 CNB 私有仓库的 smart HTTP 端点，CNB 读 token 只存在
  Center；Gateway 不持有任何 CNB 凭据。默认端口 `18082`。
- **Center wparse-proxy**：`[wparse_proxy]` 独立 HTTPS listener（容器 `3101` / 宿主 `18083`）+
  PostgreSQL 命令队列。WarpStation 发布时经 Center → gwlinkd 短轮询 → 本机 wparse 管理面，
  Gateway 仍然不开放任何入站控制端口。
- **PG 分账号**：`center_app` 只连 `insight_demo`、`station_app` 只连 `wp-station`；
  `scripts/db-init.sh` 幂等建库/建号，并做跨库连接自检（隔离失败直接报错）。
- **`scripts/init-station.sh`**：生成 DB/Station 密钥、预克隆两个工作区、渲染 `station.env`
  与 Git Proxy 配置，并产出 Gateway 对接片段。

### 变更（组件版本）

- `CENTER_TAG → v0.18.0-alpha`：新增规则发布兼容入口（wparse-proxy）、proxy token
  签发/轮换/撤销、mTLS 命令通道、发布请求校验与队列保护。
- 新增端口：`STATION_PORT=18081`、`GIT_PROXY_PORT=18082`、`WPARSE_PROXY_PORT=18083`
  （均可在 `values/value.yml` 覆盖）。

### 修复

- **WarpStation 校验/发布临时目录**：给 `/app/tmp` 挂 tmpfs（1777），修复
  `Permission denied (os error 13)`。
- **容器解析 Center 域名**：`warp-station` 加 `extra_hosts`，避免宿主 hosts 把域名指到
  `127.0.0.1` 时容器 clone 到自己。
- **`dev/svc.sh` 端口兜底误杀**：端口清理现在必须匹配目标进程特征；不再把容器端口转发
  （OrbStack / Docker Desktop helper）当成 dev 进程杀掉。

### 文档

- README 补充 WarpStation / Git Proxy / wparse-proxy 的链路、端口、密钥边界与安全待办；
  说明 `values/value.yml` 只放现场覆盖值、密钥仍走 `.wist/sec-value.yml`。

### 说明

- `sys/sandbox/`（沙盒容器原型）随仓保留，但 v1 编排**未启用**；WarpStation 目前直接执行
  真实工具链（开发态用 `WARP_STATION_SKIP_SANDBOX=1`，生产启用前需去掉）。

## [0.1.16-alpha] - 2026-10-18

### 变更（组件版本）

- **中心 / 前端镜像 tag 跟进**：`CENTER_TAG → v0.17.2-alpha`、`WEB_TAG → v0.10.2-alpha`。本轮：
  - 中心：安装包来源配置 `[packages.sources]` + `GET /api/v1/admin/package-sources`、
    `.../package-sources/latest`；未配置/非法来源返回 400（不再 502）；GitHub tag 兼容带/不带 `v`；
    COS 制品 key 覆盖 `v` / 裸版本 × 平台制品 × 单制品。
  - 前端：录入页按版本号拼地址、自动探测最新版本并预填；操作者手改后不再被自动结果覆盖。
- **`[packages.sources]` 自本版起真正生效**（0.1.15 已把段写进模板，但钉的中心 0.17.1 会忽略它）。

### 文档

- 纠正 `contract` 与 `backup` 的关系：`gops prj backup` **只收 `backup:` 表**，不含 `identity/`；
  站点身份走显式 `gops prj contract export`（归档含私钥，注意收紧权限并离机保存）。
- 补「升级时端口被占 -> 回滚停在中间态（容器无网络）」的处置；`gops run *` 必须在系统根执行；
  中心 API 实为 HTTPS。

## [0.1.15-alpha] - 2026-10-18

### 变更

- **中心挂载按语义拆开**（与 `wist-gateway-stack` 对齐）：`configs/center` 不再是整目录读写挂载源，
  改成 `wist-center.toml`（只读）+ `state/`（读写，JSON store）+ `logs/`（读写）。
  compose 契约与真实意图一致，权限对齐能精确到「配置只读、运行态可写」。
- **权限对齐统一走 `gops sys perms`**（gops ≥ 2.7，本栈硬要求），删除 `scripts/align-host-perms.sh`。
  名单从 `docker compose config` 派生（服务 `user:` + `volumes.read_only`），增减挂载只需改 compose。
  `gops sys localize` 的阶段流程末尾自动 `gops sys perms --apply`；`gops run start` preflight
  会在未对齐时拦住启动。
- **安装包来源配置进模板**：`wist-center.toml.tpl` 新增 `[[packages.sources]]`（wist-agentd /
  wist-gateway-stack / wist-gwlinkd / galaxy-ops / galaxy-flow / wist-knowledge 的 GitHub 仓库与
  COS 桶前缀）。录入页可按版本号自动拼地址 + 探活，不再每次手填完整 URL。
  注：解析 `[packages]` 需要中心 ≥ 0.17.2；当前钉的 `CENTER_TAG=v0.17.1-alpha` 会**忽略**该段
  （serde 不拒未知字段，启动不受影响），升中心后自动生效。
- `dev/configs/` 纳入 `.gitignore` 与 `sys-prj.yml` 的 `ignore`/`protect`（开发态运行物，含密钥）。
- `dev/push-images.sh` 收尾提示改成本栈真实变量（`WIST_SPC` / `PG_SPC` / `VM_SPC`）—— 之前是从
  gateway-stack 拷来的，写的是 `WARP_SPC`。

### 升级要求

- **gops ≥ 2.7**（`gops sys perms`）、**gx ≥ 0.14**（`localize` 阶段流程）。
- 升级后先 `gops sys localize`（备料 + 渲染 + 末尾权限对齐），再 `gops run start`。
  直接 `docker compose up` 会绕过 preflight —— 别这么做。

## [0.1.14-alpha] - 2026-10-18

### 变更

- **中心 / 前端镜像 tag 跟进**：`CENTER_TAG → v0.17.1-alpha`、`WEB_TAG → v0.10.1-alpha`。本轮：
  - 创建升级计划时 **`target_version` 必填**：前端禁用提交并点名缺版本的组件，
    服务端同样 400 —— 空版本派生不出制品，计划会永远停在「已下发」。
  - gwlinkd 对存量的空版本计划回执 `failed` + 落游标（不再静默、不再每 30s 重取）。

## [0.1.13-alpha] - 2026-10-18

### 变更（组件版本）

- **VictoriaMetrics `v1.153.0 → v1.154.0`**（常规小版本；中心与网关两个栈同步）。

### 备注

- 中心 / 前端 / 网关镜像不变：`CENTER_TAG v0.17.0-alpha`、`WEB_TAG v0.10.0-alpha`、
  `GATEWAY_IMAGE v0.17.0-alpha`。

## [0.1.12-alpha] - 2026-10-18

### 变更

- **中心 / 前端镜像 tag 跟进**：`CENTER_TAG → v0.17.0-alpha`、`WEB_TAG → v0.10.0-alpha`。本轮：
  - 中心：落库并暴露网关宿主依赖工具版本（`gateways.gops_version` / `gx_version`，幂等补列），
    Prometheus 增 `gateway_gops_info` / `gateway_gx_info`。
  - 前端：网关详情状态卡新增 `gops` / `gx` 两个读数（缺失为「—」）。
- **`GATEWAY_IMAGE` 对齐 `v0.17.0-alpha`**（生成的网关安装命令用）。

### 升级顺序

- 先升 **网关（v0.17.0-alpha）**，再升本栈；gwlinkd 0.14 由中心推送升级。

## [0.1.11-alpha] - 2026-10-18

### 变更

- **中心 / 前端镜像 tag 跟进**：`CENTER_TAG → v0.16.0-alpha`、`WEB_TAG → v0.9.0-alpha`。本轮：
  - 中心：知识库包**管理**（复用 release 通道，组件 `wist-knowledge`，发布时连带镜像 `.sig`）
    与**下发**（计划动作 `push-knowledge-package`，`activate` 缺省不激活）。
  - 前端：「安装包管理 / 录入」新增知识库组件；「发布计划」新增「③ 知识库下发」。
- **`GATEWAY_IMAGE` 对齐 `v0.16.0-alpha`**（生成的网关安装命令用）。

### 升级顺序

- 先升**网关**（`v0.16.0-alpha`）与**宿主侧 gwlinkd**（`0.13.0-alpha`），再升本栈。
  旧 gwlinkd 不认识 `push-knowledge-package`，会把它当 `upgrade` 去跑 gops。

## [0.1.10-alpha] - 2026-10-17

### 变更

- **镜像 tag 跟进**：中心 `v0.15.1-alpha`、前端 `v0.7.0-alpha`；**网关镜像默认值**（中心生成
  「网关安装命令」时写进渲染配置的那条）跟随 `wist-gateway-stack v0.1.40-alpha` 对齐到 `v0.12.0-alpha`。
  本轮带来：中心支持 **`wist-gwlinkd` 作为升级计划目标**（宿主侧自更新，计划里带 `artifact_sha256`），
  并把 gwlinkd 安装布局改为可自更新（真实二进制 `/usr/local/lib/wist-gwlinkd/` + `/usr/local/bin` 符号链接）；
  新增**单台网关手动升级脚本**端点（`POST /api/v1/admin/gateways/{id}/upgrade-script`，生成
  `curl … | bash` 一行命令，按组件 + 版本命名、30 分钟 HMAC 短命签名，**不建计划、不下发任务**）。
  前端网关详情页新增「手动升级」面板；发布页 ① 可选 `wist-gwlinkd`。

### 升级注意

- **中心与前端必须同版升级**：手动升级面板依赖中心新增的
  `/api/v1/admin/gateways/{id}/upgrade-script` 与网关面 `/api/v1/gateway/upgrade-script`；
  页面 `0.7.0` 已同步，中心仍是旧版时面板会报 404。
- **gwlinkd 走升级计划（自更新）要求宿主侧 ≥ `0.12.0-alpha`**：旧版 gwlinkd 不认识该组件，
  先执行一次「只装 gwlinkd」脚本完成本体替换与布局迁移。**不建计划的手动升级不受此限** ——
  脚本直接下载指定版本、校验 sha256 后覆盖二进制并重启服务。

## [0.1.9-alpha] - 2026-10-15

### 变更

- **镜像 tag 跟进**：中心 `v0.13.0-alpha`、前端 `v0.5.0-alpha`；**网关镜像默认值**（中心生成「网关安装命令」
  时写进渲染配置的那条）跟随网关栈对齐到 `v0.10.0-alpha`。
  本轮带来：中心**「录入安装包」支持腾讯云 COS 路径一键填充**（新端点 `POST /api/v1/admin/cos/resolve`）、
  网关安装脚本拆成 `install-all`（全量）与 `install-linkd`（网关已部署时只补装宿主侧 gwlinkd）；
  前端**新增浅色主题**（默认仍深色）、管理令牌入口挪到右上角状态条。

### 升级注意

- **中心与前端必须同版升级**：`wist-center 0.13.0` 改了安装脚本端点与安装材料字段名
  （`/api/v1/gateway/install-script` → `/install-all`、`install_script_command` → `install_all_command`，
  并新增 `install_linkd_command`；错误码 `install_script_unavailable` → `install_all_unavailable`）——
  页面 `0.5.0` 已同步，两者不同版会出现「拿不到安装命令」。旧端点 / 旧错误码不再提供。

## [0.1.8-alpha] - 2026-10-14

### 变更

- **制品推送到 COS 时自带 sha256**：上传的对象带自定义元数据 `x-cos-meta-artifact-sha256`
  （COS 只存 MD5 ETag，GitHub 资产摘要过不来）；可用 `coscli stat`（HEAD）读回。`x-cos-meta-`
  是 COS 对自定义元数据的强制前缀。

## [0.1.7-alpha] - 2026-10-14

### 修复

- **`public_url` 少了端口 → 网关 link-upstream 指错口**。center 生成的 link-upstream / `init_url` /
  `control_center_endpoint` 全部**原样取自 `public_url`、不补端口**（`wist-center` 侧代码）。而本栈 prod 的
  `scripts/init-center-pub.sh` 把它拼成了 `https://<WEB_WGC_DOMAIN>`（**无端口**）→ 网关拿到的是
  `https://<域>/api/v1/gateway/link-upstream`，落到 **443**（web 前端），而非网关应**直连**的 **3100**
  （443 那层 nginx 终止 TLS、不透传客户端证书 → mTLS 认不了人）。现在 `CENTER_PUBLIC_URL` 拼成
  `https://<WEB_WGC_DOMAIN>:<CENTER_PORT>`（端口为 443 时省略），与 dev 侧口径（`dev/lib.sh`）一致。
  > 既有现场：`identity/center/.env` 里的值**非空一律保留**，需手工把 `CENTER_PUBLIC_URL` 改成带端口的
  > 值（或删掉该键再 `gops sys localize`）。

## [0.1.6-alpha] - 2026-10-14

### 修复

- **全新现场装不起来：补上「网关客户端 CA（CA-G）」的备料**。center 启动时若 `identity/center/` 里没有
  `gateway-client-ca.{pem,key.pem}`，会**尝试现生成**并写 `/wist-center/ca/gateway-client-ca.tmp`，而该目录是
  **只读挂载** → `failed to write …: Read-only file system` → center 无限重启（新装现场、以及从旧版本升上来
  但没搬过 CA-G 的现场都会踩）。现在 `scripts/init-center.sh` 缺失时用 openssl 生成 CA-G（EC P-256、自签、
  `basicConstraints=CA:TRUE`）落 `identity/center/`，随 `gops sys localize` 一步备齐；幂等，已存在即跳过
  （换 CA-G = 已入网网关需重入网，非缺失不碰）。
- **`scripts/align-host-perms.sh` 让 CA-G 私钥按 640 处理**：公开 glob `identity/center/*.pem` 也会命中
  `gateway-client-ca.key.pem`，会把它改成 644（容器能读、但**私钥变全局可读**）。现在把 `identity/center/*.key.pem`
  归入私钥组，并让**私钥优先**、不被公开项改回 644。

## [0.1.5-alpha] - 2026-10-14

### 修复

- **宿主权限对齐补上栈根密钥目录 `.wist/`**：`scripts/align-host-perms.sh` 过去只对齐 `configs/`、`identity/`，
  漏了 `.wist/`；而 `.wist/sec-value.yml` 由 `scripts/init-center.sh` 以 `chmod 600` 生成、属主是部署账号，
  center 容器（固定 `999:999`）读不到 `/secrets/sec-value.yml` → `${SEC_CENTER_ADMIN_TOKEN}` /
  `${SEC_CENTER_HMAC_SECRET}` 解析不出来 → 中心拒启（容器无限重启）。现在 `.wist/`（2755）与
  `.wist/sec-value.yml`（640）一并纳入 `gops sys localize` 的自动对齐，一步到位。

### 变更

- **镜像源前缀拆分，可各自指向不同 registry**：`IMAGE_SPC` → `WIST_SPC`（中心后端/前端）、
  `VM_SPC`（VictoriaMetrics）、`PG_SPC`（PostgreSQL）；`sys/docker-compose.yml` 的 `image:` 与
  README 服务表同步改到位，内网/客户环境可逐项覆盖镜像源。
- **新增 `dev/push-images.sh`**：把 compose 里非 `wist*` 的上游镜像（VictoriaMetrics 等）同步到指定
  registry / 命名空间（默认腾讯云 TCR），取镜像源以 `docker compose config --images` 为准。

## [0.1.4-alpha] - 2026-10-13

### 变更

- **发布时可选把制品推送到腾讯云 COS**：打 tag 时新增 `upload-cos` job，把
  `wist-center-stack-<tag>.tar.gz` 上传到 `cos://<桶>/wist-center-stack/<tag>/` 与
  `.../latest/`（未配置 `COS_BUCKET` 时自动跳过，不影响发布）。

## [0.1.3-alpha] - 2026-10-13

### 变更

- **内部依赖包跟进：`GATEWAY_IMAGE` → `ghcr.io/dayu-sec/wist-gateway:v0.9.1-alpha`**
  （生成网关安装命令时写进中心 `[artifacts] gateway_image` 的镜像）。

## [0.1.2-alpha] - 2026-10-13

### Changed

- **`wist-center` 配置分层（三文件 recipe，对齐 `foundation/layered-config-recipe.md`）**：站点事实
  `[server] public_url` 从主配置搬到**现场态**，按「声明 / 值」分开：
  - **声明** `wist-center-pub.toml`（只写 `${VAR}` 引用、**不含值**）—— 由
    `sys/configs/center/wist-center-pub.toml.tpl` 经 `gx.tpl` 渲染到 `identity/center/wist-center-pub.toml`
    （交付物，随版本重渲；值不在这里，所以重渲动不到现场）；
  - **值** `identity/center/.env` —— 由 `scripts/init-center-pub.sh` 按缺补齐（`CENTER_PUBLIC_URL`）、永不重渲。
  加载走共享 crate **`wist-config`**（`LayerSpec` + `load_layered_toml`）：「进程环境 > 同目录 `.env`」插值
  `${VAR}` → 与主配置**无重复叶子**合并；未定义且无默认 → 拒启。`wist-center.toml` 模板与
  `examples/local-dev.toml` 去掉 `public_url`；`init-config` 一并写出声明 + `.env` 骨架；compose 用
  `WIST_CENTER_PUB_CONFIG=/wist-center/ca/wist-center-pub.toml` 指过去。env `WARP_INSIGHT_CENTER_PUBLIC_URL`
  （含 dev 态）仍可覆盖。迁移：旧现场主配置里若仍有 `public_url`，与声明撞键会拒启 → `gops sys localize`
  重渲一次主配置即可。

- **文件组织对齐 `foundation/config-and-state-layout`**：站点身份（CA 证书 / CA 私钥 / 服务器证书 /
  服务器私钥 / CA 序列号）从 `configs/center/ca/` **物理拆出**到栈根 **`identity/center/`**，并在
  `sys-prj.yml` 整体声明为**对外契约**（`contract: - identity`）。`contract` 自足即「不覆盖 + 必收 +
  不进包」，于是身份不再落 `backup`（旧形态是 `backup: configs/center/ca`）—— 契约归档因此可**独立
  复原站点身份**（换机不必换锚 / 换 ID）；`configs/` 里只剩可重渲 / 可重建的渲染物、store、logs。
  同步：compose 增加 `./identity/center → /wist-center/ca`（只读）挂载（模板 `ca_cert_path` 容器路径不变）；
  `scripts/{init-center,gen-center-ca,align-host-perms}.sh` 的落点 / 权限改为 `identity/center`；`.gitignore`
  新增忽略 `/identity/`；README「目录 / 数据目录 / localize 流程 / 挂载文件 / 权限」同步更新。

  > 既有现场迁移（CA 不变 ⇒ 网关无感，只是文件位置搬动）：
  > `mkdir -p identity/center && mv configs/center/ca/* identity/center/ && rmdir configs/center/ca`，
  > 然后 `gops sys localize` —— 它①补权限对齐、②重渲主配置（去掉 `public_url`）、③渲现场态声明
  > `identity/center/wist-center-pub.toml` 并按缺补齐 `identity/center/.env`。**必须重渲**：旧渲染的
  > 主配置仍带 `public_url`，与新的现场态同键会让中心**拒启**（fail-closed，属主唯一）。

- **镜像 tag 跟进**：中心 `v0.12.0-alpha`（去掉 `~/.wist-center/` 默认，修容器 `$HOME` 不可写的启动崩溃；
  含此前的配置分层：站点事实 `public_url` 归现场态，升级需重渲主配置；另有公开 `GET /api/v1/version`）；
  前端 `v0.4.0-alpha`（左下角新增前后端版本块：前端版本 = 发布 tag 注入，
  后端版本读公开 `GET /api/v1/version`）；`GATEWAY_IMAGE` 默认值同步到 `v0.9.0-alpha`（与
  `wist-gateway-stack` 当前钉的网关版本对齐 —— 这是中心生成「网关安装命令」时写进
  `wist-center.toml` 的 `[artifacts] gateway_image` 默认值，现场仍可按实际网关栈镜像覆盖）。
- **前端 `web` 容器自己终止 TLS**：nginx 从容器内 **80 明文** 改为 **443 HTTPS**（宿主仍发布到 `${WEB_PORT}`，默认 18080），
  证书 = 站点身份 `identity/center/control-center-server.{crt,key}`（由站点 CA 签、SAN 覆盖 `WEB_WGC_DOMAIN`）；
  新增 `scripts/ensure-center-server-cert.sh`（幂等：SAN 覆盖就不重签，换域名/加 SAN 只重签**叶**、CA 不动）。
  于是**不再需要**外部反代即可 `https://<WEB_WGC_DOMAIN>:${WEB_PORT}`。
- **`sys-prj.yml` 跟进 gops 2.3.0**：`preserve:` 更名为 `protect:`；`backup:` 由分级 `{restore, rebuild}`
  改为**扁平列表**（旧形态在 2.3 下已无法加载，`gops sys localize` 直接报错）。`artifacts/`
  属可重投的“可重建”，不再入表。路径与语义不变。
- **中心凭据从配置里拆出，走密钥文件**：模板 `sys/configs/center/wist-center.toml.tpl` 的
  `admin_token` / `hmac_secret` 不再走容器环境变量注入，改写 `${SEC_CENTER_ADMIN_TOKEN}` /
  `${SEC_CENTER_HMAC_SECRET}`；值落**栈根 `.wist/sec-value.yml`**（键 `center_admin_token` /
  `center_hmac_secret`，`scripts/init-center.sh` 缺则生成、键级补齐），compose 把 `.wist/` 只读挂进
  center 容器并 `WIST_CENTER_SEC_FILE=/secrets/sec-value.yml`，中心加载时用 orion-sec 解析。
  `.wist/` 已 `.gitignore`。（中心侧见 `wist-center` 的 orion-sec 接入。）
- dev 态同步：`dev/svc.sh` / `dev/lib.sh` 把 `init-config` 生成的**字面** token/secret 迁到
  `<栈根>/.wist/sec-value.yml`，配置改写为 `${SEC_CENTER_*}`，启动时导出 `WIST_CENTER_SEC_FILE`；
  `./dev/svc.sh token` 改从密钥文件读。
- **开发态不再用 `~/.wist-center/`，且与发布态共用 `identity/center/`**：dev 的配置/本地叶证书落
  **栈内** `<栈>/dev/configs/center/`；**站点身份**（CA 信任根 + CA-G）改用发布态的 `identity/center/`
  （dev 用共享 CA 签**自己的**叶证书、CA-G 也是同一把）—— 同一站、同一信任根。旧 `~/.wist-center/` 可删。
- **需 `wist-center >= 0.12.0-alpha`**（配套）：中心去掉 `~/.wist-center/` 默认、CA 路径改以**配置目录**
  为基准（见 wist-center CHANGELOG）。发布态 **CA-G** 落 `identity/center/` 并由容器**只读加载**
  （`load_or_create` 存在即读、不写），修掉「容器 `$HOME` 不可写 → `failed to create
  /home/wist/.wist-center/ca`」的启动崩溃。**旧现场升级**：把已生成的 `gateway-client-ca.{pem,key.pem}`
  先搬进 `identity/center/` —— 缺失会被重新生成，但那会**换 CA**、使已签发的网关客户端证书全部失效
  （只能换 `gateway_id` 重入网）。

### Added

- **中心后端开服务端 TLS + 校网关客户端证书（mTLS）**：compose 给 `center` 服务配
  `WARP_INSIGHT_CENTER_SERVER_CERT_PATH` / `WARP_INSIGHT_CENTER_SERVER_KEY_PATH`（挂在只读的
  `/wist-center/ca` = 站点身份 `identity/center/`）→ 中心在容器 3100 上起 **HTTPS**，客户端证书
  **可选**（首注册网关还没有证书；无证书不等于未鉴权，应用层再判）。网关**直连 3100** 走 mTLS；
  `web` 容器 `/api` 上游随之由 `http://center:3100` 改为 `https://center:3100`（`proxy_ssl_verify off`
  —— 容器内同一份只读挂载身份）。**之前**中心自身不做 TLS，网关的 mTLS 客户端证书**无处可验**。

### Fixed

- **中心服务器叶证书缺扩展 + 有效期过长（Apple 平台校验器直接拒）**：`scripts/ensure-center-server-cert.sh`
  与 `scripts/gen-center-ca.sh` 签叶时**只写 `subjectAltName`**，缺 `extendedKeyUsage=serverAuth` /
  `basicConstraints` / `keyUsage`，且有效期默认 3650 天。macOS 上的网关（rustls/reqwest →
  `rustls_platform_verifier` / Apple Security）会拒：缺 EKU → `Invalid Extended Key Usage for policy`；
  > 398 天 → `CSSMERR_TP_CERT_SUSPENDED`。现补齐三扩展，并把**叶证书**有效期默认收到 **397 天**
  （CA/根不受此限，仍 3650；`dev/lib.sh` 的本地叶证书同步 `825 → 397`）。

## [0.1.2-alpha] - 2026-10-06

### Changed

- **制品镜像独立目录**：版本发布下载/镜像下来的安装包从 `configs/center/artifacts/` 挪到**栈根 `artifacts/`**
  —— 发布态由 compose 挂到容器 `/wist-center/artifacts`（模板里 `[artifacts] dir = "artifacts"` 不变）；
  开发态也落 `<栈根>/artifacts`（不再跟着可随手清掉的 `.run/`）。新变量 `CENTER_ARTIFACT_DIR`（默认 `./artifacts`）。
  `configs/` 于是只剩配置与密钥。
- **备份分级**：`sys-prj.yml` 把 `artifacts` 列入 `ignore` / `preserve`，并在 `backup` 的 **`rebuild`** 档收
  —— 制品是「从来源地址镜像来的、可重新录入」的数据，与不可再生的身份材料（`restore` 档）分开；
  要纳入默认备份就把它挪到 `restore` 档。
- `scripts/{init-center,align-host-perms}.sh`、`.gitignore`、README「数据目录」同步（权限对齐现在也覆盖 `artifacts/`）。
- **修复 schema 不同源**：`sys/db/initdb/01_schema.sql` 落后于 `wist-center/docker/initdb/01_schema.sql`，
  缺 `gateways.public_base_url` 与 `release_records.package_sha256`（版本发布落库直接 `SQL` 错）。已同步两份。
- **dev 起 deps 时幂等套一遍 schema**：`dev/svc.sh start deps` 在 PG 就绪后把 `01_schema.sql`
  重新应用一次（文件全是 `CREATE/ALTER … IF NOT EXISTS`）—— 因为 `docker-entrypoint-initdb.d`
  **只在空 data 卷首次初始化时跑**，之后 schema 新增列到不了已有库。
- **发布态同样补上**：compose 加一个一次性 `db-schema` 服务（`postgres` 镜像跑 `psql -f 01_schema.sql`），
  `center` 依赖它 `service_completed_successfully` —— `gops run start`（`docker compose up -d`）
  每次都会先幂等套一遍 schema，应用失败则中心不起。

## [0.1.1-alpha] - 2026-10-05

### Changed

- **镜像 tag 跟进**：中心 `v0.5.0-alpha`、前端 `v0.1.5-alpha`；网关安装镜像 `v0.1.19-alpha`。
- 同步 `sys/db/initdb/01_schema.sql`：`gateways` 表补网关状态**富化列**（机队 / 存储 / 数据面 /
  主机资源），与 `wist-center` 0.5.0-alpha 同源。

## [0.1.0] - 2026-10-04

### Changed

- **转为 gops 系统项目**，目录结构对齐 `wist-gateway-stack`：
  - 发布态编排移入 `sys/docker-compose.yml`（`sys/sys_model.yml` 标 `kind: docker-compose`），
    起停走 `gops run`；
  - 变量定义 `sys/setting/vars.yml`，现场覆盖 `values/value.yml`，`gops sys localize` 生效；
  - 开发态脚本移入 `dev/`（原 `sysrun/`）。
- `sys/configs/{center,web}` 放渲染模板，`scripts/` 放幂等初始化脚本（localize 阶段执行）。

### Added

- 发布态 `center` / `web` 服务（镜像 `ghcr.io/dayu-sec/wist-center`、
  `ghcr.io/dayu-sec/wist-center-web`），与 `postgres` / `victoria-metrics` 同栈编排。
  `center`/`web` 的镜像此前未就绪，本版起可用于发布态。
