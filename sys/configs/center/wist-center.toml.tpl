# wist-center 运行配置**模板**（handlebars，由 localize 渲染）。
# src: 本文件（sys/configs/center/wist-center.toml.tpl）
# dst: configs/center/wist-center.toml（sys/docker-compose.yml 只把这个文件只读挂到容器 /wist-center）
# 渲染值：configs/center/wist-center.value.json（scripts/init-center.sh 生成）
#
# **两份配置**（对齐 foundation/config-and-state-layout §5）：
#   本模板渲染出**主配置**（R，可重渲的交付物）—— 只放「随部署环境渲染」的项；
#   **站点现场事实**（`[server] public_url`）在**现场态**（S），且按「声明 / 值」分开：
#   声明 `identity/center/wist-center-pub.toml` 只写 `${VAR}`（由 **tpl 渲染**，重渲也动不到现场），
#   值在同目录 `.env`（`scripts/init-center-pub.sh` 按缺补齐，**永不重渲**）；compose 用
#   `WIST_CENTER_PUB_CONFIG` 指过去。中心启动时读**两份**并合并：
#   段可重合，**叶子键不许重复**（重复即拒启）—— 所以这里**不写** public_url。
#
# 键与 `wist-center/wist-center.toml`（init-config 模板）保持一致（同样不含 public_url）。
# 两处与容器强相关：
#   - listen_addr 必须是 0.0.0.0:3100（代码默认 127.0.0.1:3100，端口映射不进来）；
#   - admin_token / hmac_secret 写 `${SEC_*}` 占位：由中心加载时从**密钥文件**解析
#     （`WIST_CENTER_SEC_FILE` 指向的 `<栈根>/.wist/sec-value.yml`，键 center_admin_token /
#     center_hmac_secret），明文不落盘、不入库。
[server]
listen_addr = "0.0.0.0:3100"
# 管理面**独立 listener**（容器内 3102，宿主只绑回环，浏览器经 web 反代）：
#   · 只挂 `/api/v1/admin/**` + `/api/v1/version`；
#   · 网关面（上面的 `listen_addr`）只挂 `/api/v1/gateway/**` + `/api/v1/version`；
#   · 两侧路由**互斥** —— 管理面永远不在公网 listener 上，即使 admin token 泄露也打不到。
# 删掉本项 = 回退到旧行为（两者共用 `listen_addr`）。
admin_addr = "0.0.0.0:3102"

# 中心对外地址（public_url）**不在这里**：它是**站点现场事实**（现场态），声明写在栈根
# `identity/center/wist-center-pub.toml`（只写 `${VAR}`、由 **tpl 渲染**，可随版本重渲），
# 值在同目录 `.env`（scripts/init-center-pub.sh 按缺补齐，取 **API_WGC_DOMAIN**，**永不重渲**）；
# compose 用 WIST_CENTER_PUB_CONFIG 指过去。必须落在控制中心服务器证书的 SAN 内。
# 网关 ↔ 中心 wire 协议版本（写入网关 config.toml 的 [protocol] version）。
protocol_version = "1.0"
# 管理面 token：由密钥文件提供（`${SEC_CENTER_ADMIN_TOKEN}` ← .wist/sec-value.yml 的 center_admin_token）。
admin_token = "${SEC_CENTER_ADMIN_TOKEN}"

[store]
# 有值 → PostgreSQL（PgStore）；留空 → 本地 JSON 文件存储（store_path）。
database_url = "{{database_url}}"
# JSON 文件存储路径（database_url 有值时不用）；相对路径按本文件所在目录（容器 /wist-center）解析。
store_path = "{{store_path}}"

[telemetry]
# 有值 → 每次状态上报额外推送指标到 VictoriaMetrics；留空 → 不推送（仅存快照）。
victoriametrics_url = "{{victoriametrics_url}}"

[security]
# RegistToken 派生密钥（HMAC-SHA256）：由密钥文件提供（`${SEC_CENTER_HMAC_SECRET}` ← .wist/sec-value.yml 的 center_hmac_secret）。
# 轮换该密钥不影响既有凭据：中心只存派生结果，不重算。
hmac_secret = "${SEC_CENTER_HMAC_SECRET}"
# 运行期凭据（RUNTIME_TOKEN）有效期秒数，默认 30 天。
credential_ttl_seconds = 2592000
# 控制中心 CA 证书（分发给网关作 control_center.trust_bundle）。
# 由 scripts/init-center.sh 现场生成；文件不存在 → 不提供信任根。
ca_cert_path = "{{ca_cert_path}}"

[artifacts]
# 版本发布制品落盘目录（未启用对象存储时）；相对路径按本文件所在目录（容器 /wist-center）解析。
dir = "{{artifact_dir}}"
# 生成网关安装命令时使用的镜像名。
gateway_image = "{{gateway_image}}"
# 网关部署工程（ops-prj）**模板仓库**：`install-all` 脚本 clone 它来落工程（替代 `gops prj new`）。
# 现场值来自 vars 的 `GATEWAY_PRJ_TPL_REPO`（可在 ops-prj 的 sys_value.yml 覆盖）。
gateway_project_repo = "{{gateway_prj_tpl_repo}}"
# 云对象存储（S3 兼容，可选）：四项齐全才启用，否则用上面的 dir 落本地。
object_storage_endpoint = ""
object_storage_bucket = ""
object_storage_access_key = ""
object_storage_secret_key = ""

# 安装包来源：录入页按**版本号**拼 GitHub Release 地址 / COS 路径，再做 URL 探活。
# GitHub 与 COS 可同时配；只配一个时另一个仍可手工粘贴地址。只写位置，不写凭据。
#
# `github_proxy`（每组件可选）：GitHub 制品的镜像 / 加速通道。配了它，解析出来的
# `artifact_url` 就是 `<通道>/<https://github.com/...>`（与 COS 同理：**记录进去的就是镜像地址**，
# 网关安装 / 升级的脚本只管照 URL 下载）。不配 = 直连 github.com。
#
# `[packages.hub]`（可选）：配置后「安装包录入」的最新型号探测**优先**查 Hub 开放面 API
# （`{base_url}/open/v1/components/{component}/downloads`），失败回退 GitHub / COS。
# `base_url` 填 Hub 开放面基址（如 `https://hub.jingang.cloud:2048`，不是控制台页面地址）；
# 也接受控制台入口（`https://<hub>:8443/api`），此时按管理面解析（token 需 admin 角色）。
# `token` 是 wist-cred 签发的 `wcr_…`（开放面需 download 角色 + resources.components），
# 来自密钥文件 `.wist/sec-value.yml` 的 `hub_source_token`。
# `HUB_SOURCE_ENABLED=false`（缺省）时不渲染本段；中心保留 GitHub / COS 探测。
[packages]
{{#if hub_source_enabled}}
[packages.hub]
base_url = "{{hub_source_base_url}}"
{{#if hub_source_ca_file}}ca_file = "{{hub_source_ca_file}}"
{{/if}}{{#if hub_source_insecure_tls}}insecure_skip_tls_verify = true
{{/if}}token = "${SEC_HUB_SOURCE_TOKEN}"
{{/if}}

[[packages.sources]]
component = "wist-agentd"
github_repo = "dayu-sec/wist-agentd"
github_proxy = "https://githubproxy.cc"
cos_bucket = "github-1347593047"
cos_prefix = "wist-agentd"
cos_region = "ap-hongkong"

[[packages.sources]]
component = "wist-gateway-stack"
github_repo = "dayu-sec/wist-gateway-stack"
github_proxy = "https://githubproxy.cc"
cos_bucket = "github-1347593047"
cos_prefix = "wist-gateway-stack"
cos_region = "ap-hongkong"

[[packages.sources]]
component = "wist-light-stack"
github_repo = "dayu-sec/wist-light-stack"
github_proxy = "https://githubproxy.cc"
cos_bucket = "github-1347593047"
cos_prefix = "wist-light-stack"
cos_region = "ap-hongkong"

[[packages.sources]]
component = "wist-gwlinkd"
github_repo = "dayu-sec/wist-gwlinkd"
github_proxy = "https://githubproxy.cc"
cos_bucket = "github-1347593047"
cos_prefix = "wist-gwlinkd"
cos_region = "ap-hongkong"

[[packages.sources]]
component = "galaxy-ops"
github_repo = "galaxio-labs/galaxy-ops"
github_proxy = "https://githubproxy.cc"

[[packages.sources]]
component = "galaxy-flow"
github_repo = "galaxio-labs/galaxy-flow"
github_proxy = "https://githubproxy.cc"

[[packages.sources]]
component = "wist-knowledge"
github_repo = "dayu-sec/wist-knowledge"
github_proxy = "https://githubproxy.cc"
cos_bucket = "github-1347593047"
cos_prefix = "wist-knowledge"
cos_region = "ap-hongkong"

# 规则 / 配置发布入口（wparse-rules / wparse-infra / wparse-infra-platform）。
# tag 列表只读；发布复用 [wparse_proxy] 的命令队列（gwlinkd relay 原样执行）。
# repo URL 来自 vars 的 WP_RULES_REPO_URL / WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL；
# 规则仓 + 至少一个 infra 仓才 `enabled = true`，否则不渲染 repo 段，也不要求 SEC token。
# infra 分两种部署模式：自建模式（客户管理，mode=self）用 WP_INFRA_REPO_URL，
# 平台模式（运营平台管理，mode=platform）用 PLATFORM_INFRA_REPO_URL；两者可同时配置。
[wparse_release]
{{#if wparse_release_enabled}}
enabled = true
{{else}}
enabled = false
{{/if}}
tag_cache_seconds = 60
allow_manual_tag = false
max_targets = 20
# Git Proxy 的网关可达基址：由 vars 的 GIT_PROXY_PUBLIC_BASE / GIT_PROXY_DOMAIN +
# GIT_PROXY_HOST_PORT 渲染；安装脚本据此生成 Gateway 侧 project_remote 仓库地址。
git_proxy_base = "{{git_proxy_base}}"

{{#if wparse_release_enabled}}
{{#if wp_rules_repo_enabled}}
[[wparse_release.repos]]
name = "wparse-rules"
group = "models"
provider = "cnb"
repo = "{{wp_rules_repo}}"
# 复用 Git 读 token；CNB 访问令牌需 repo-release:r（缺该 scope 时 tag 列表会 401/403）。
token = "${SEC_WP_GIT_PUB_TOKEN}"
tags_limit = 100
{{/if}}

{{#if wp_infra_repo_enabled}}
[[wparse_release.repos]]
name = "wparse-infra"
group = "infra"
mode = "self"
provider = "cnb"
repo = "{{wp_infra_repo}}"
token = "${SEC_WP_GIT_PUB_TOKEN}"
tags_limit = 100
{{/if}}

{{#if platform_infra_repo_enabled}}
[[wparse_release.repos]]
name = "wparse-infra-platform"
group = "infra"
mode = "platform"
provider = "cnb"
repo = "{{platform_infra_repo}}"
token = "${SEC_WP_GIT_PUB_TOKEN}"
tags_limit = 100
{{/if}}
{{/if}}

[enrollment]
# 启动时写入 store（仅缺失时写入）的网关种子凭据，每项 `gateway_id:token`。
gateway_credentials = []

# 规则发布兼容入口（设备面）：独立 HTTPS listener + 命令队列。
# TLS 复用上面的 server cert/key（WARP_INSIGHT_CENTER_SERVER_{CERT,KEY}_PATH）；
# 设备 Token 是 Center 签发的 proxy token（管理面
# `POST /api/v1/admin/gateways/{gateway_id}/wparse-proxy-token`），不是网关 mTLS 证书。
# 需要 `[store].database_url`；FileStore 模式下自动禁用。
[wparse_proxy]
enabled = true
listen_addr = "0.0.0.0:3101"

# ── 程序访问凭据（wist-cred 验证方）──────────────────────────────────────────
#
# 开启后中心多起一个**内网 mTLS listener**（容器内 3103），接收 cred 推来的凭据摘要，
# 并让管理面的 `Authorization: Bearer <token>` 先按摘要表验（roles: admin → 管理面，read → 只读）。
#
# 材料由 cred 的一次性接入命令落到 `identity/center/cred/`（整个 identity/center 只读挂到
# /wist-center/ca）：
#   server.crt     本 listener 的服务器证书，必须由 **CA-S** 签（cred 的唯一信任锚）；
#   server.key     对应私钥（本机生成，永不上送）；
#   client-ca.pem  CA-I 的公开证书（验 cred 的客户端证书）。
# 注意：这张服务器证书与网关面使用的 control-center-server.{crt,key} **不是同一张**。
[credentials]
{{#if credentials_enabled}}enabled = true
{{else}}enabled = false
{{/if}}
listen_addr = "0.0.0.0:3103"
store_path = "state/credentials.json"
# 接入文件：由 `wist-cred` 接入脚本产出（`--dir ./identity/center/cred`）。
#   [identity] cert / key / client_ca      → 本 listener 的 mTLS 材料（CA-S 签的服务器证书 + CA-I 信任锚）
#   [verify]   audience / allowed_issuers / issuer_public_key_file / roles
# 文件里的相对路径按**它所在目录**解；整个 `identity/center` 只读挂在 `/wist-center/ca`。
# 文件里的值覆盖本段同名字段（文件是机器写的，才是真的）。
file = "/wist-center/ca/cred/cred.toml"
# 管理面准入门槛（跑题）：谁能进管理面是 center 自己的决定，不从文件来。
admin_roles = ["admin"]
# 灰度窗口：cred 还没配签名钥时设 false；文件里写了 `require_signature` 时以文件为准。
{{#if credentials_require_signature}}require_signature = true
{{else}}require_signature = false
{{/if}}
{{#if credentials_enabled}}
# 向 cred 暴露的信任证书：cred 主动来拉取的证书公钥（控制中心 CA）。
# 文件由 scripts/init-center.sh 维护（identity/center 只读挂到 /wist-center/ca）。
# hosts 留空时由 cred 回落为该认证系统登记的 host。
[[credentials.trust_anchors]]
file = "/wist-center/ca/control-center.pem"
{{/if}}

# 调查报告读口：证据库经**计算区 BFF**（`wist-field-api`）。
#
# 为什么不直连证据服务：它的读监听（`/internal/evidence/*`）只在计算区 compose 网络内，
# 对外面本来就是 BFF（浏览器也到不了内部口）。中心只认这一个入口。
# 鉴权是 wist-cred 操作员令牌 `wcr_…`（来自 `.wist/sec-value.yml` 的 evidence_read_token）。
# `EVIDENCE_ENABLED=false`（缺省）时整段省略 —— 中心只显示任务状态，不报未解析变量。
{{#if evidence_enabled}}
[evidence]
endpoint = "{{field_api_url}}"
read_token = "${SEC_EVIDENCE_READ_TOKEN}"
{{#if evidence_ca_file}}ca_file = "{{evidence_ca_file}}"
{{/if}}timeout_seconds = 10
{{/if}}
# 暴露面实测灯塔（`[light]`）：`exposure` 调查时中心把测试许可写入各灯塔队列。
# 开关是运行态控制（控制台「探测授权」页 / `PUT /api/v1/admin/light/settings`），默认开启。
[light]
# 测试许可里的环境 id（与 agent 证书 URI SAN 的 env 段一致）。
environment_id = "{{light_environment_id}}"
# 单任务最多目标端口数（灯塔本地 probe.max_targets_per_task 同样是安全上限，取小）。
max_targets = 256
# 本进程自己的运行日志（env_logger，走 log facade）。
# 落文件（相对本配置目录解析 → 已挂载的 /wist-center/logs/，自动建父目录），写满自轮转。
# 注意：给了 `file` 就**不再**写 stderr（`docker logs` 看不到中心自身日志；打开失败会回落 stderr）。
# `RUST_LOG` 环境变量仍优先于 `level`。
[log]
level  = "info"   # 或 "wist_center=debug,hyper=warn"
format = "text"   # 或 "json"（结构化行，便于日志采集）
file            = "logs/wist-center.log"
max_bytes       = 67108864   # 单文件上限（字节，写满轮转成 .1/.2/…；缺省 64 MiB）
keep_files      = 4          # 保留分卷数（0 = 不留历史；缺省 4）
max_seconds     = 604800     # 分卷保留时长（秒，0 = 不按时间清；缺省 7 天）
