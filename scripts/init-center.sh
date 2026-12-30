#!/usr/bin/env bash
# 备料控制中心配置的**渲染值** <配置目录>/wist-center.value.json（localize 里 gx.tpl 的输入），
# 并在缺失时生成控制中心 CA（信任根 + 服务器证书）、**网关客户端 CA（CA-G）**。
#
# 用法：
#   scripts/init-center.sh <配置目录> <对外域名>
#     scripts/init-center.sh configs/center center.example.com
#
# 落点（对齐 foundation/config-and-state-layout）：
#   站点身份（CA / 服务器证书 / 私钥）→ 栈根 `identity/center/`（dev/prod 共用、整体作对外契约）；
#     可用 env CENTER_IDENTITY_DIR 覆盖。它**不在**资源树（configs/）里，容器只读挂到 /wist-center/ca。
#   渲染值 wist-center.value.json + store/logs → <配置目录>（configs/center，按语义拆挂到容器 /wist-center）。
#   现场态（站点事实 public_url）分「声明 / 值」：**声明** `identity/center/wist-center-pub.toml`
#     （只写 `${VAR}`）由 tpl 机制渲染（可重渲）；**值**在同目录 `.env`，由
#     scripts/init-center-pub.sh 按缺补齐（升级 / 重渲永不覆盖）。
#   凭据密钥文件（栈根 `.wist/sec-value.yml`）：**运维提供**，本脚本只校验（缺失/为空直接报错）。
#
# 环境（gops 把合并后的系统变量以**环境变量**注入 localize 流程）：
#   WEB_WGC_DOMAIN          对外域名（第 2 参数缺省时用它）；也决定 public_url 与证书 SAN
#   API_WGC_DOMAIN   覆盖派生的 `api.<域名>`（也进证书 SAN）
#   PG_SUPERUSER / PG_SUPERUSER_PASSWORD / PG_DB   中心存储 DSN 的组成（容器网络内服务名 postgres）
#   VICTORIA_METRICS_URL   时序库地址（容器网络内服务名 victoria-metrics）
#   GATEWAY_IMAGE          生成网关安装命令用的镜像（写进 [artifacts] gateway_image）
#   GATEWAY_PRJ_TPL_REPO   网关部署工程模板仓库（写进 [artifacts] gateway_project_repo；安装脚本 clone 它）
#   WP_RULES_REPO_URL / WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL  规则与基建发布仓库；
#                          WP_INFRA_REPO_URL = 自建模式（客户管理），PLATFORM_INFRA_REPO_URL = 平台模式（运营平台管理）
#   GIT_PROXY_PUBLIC_BASE / GIT_PROXY_DOMAIN / GIT_PROXY_HOST_PORT  Git Proxy 网关可达基址
#
# 幂等：CA 已存在即跳过（换公章会让所有已分发出去的信任根失效，须显式轮换）；
#       value.json 内容与当前一致即不碰 mtime；密钥文件**只读不写**。
set -euo pipefail

CONFIG_DIR="${1:-configs/center}"
DOMAIN="${2:-${WEB_WGC_DOMAIN:-}}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STACK_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
. "${SCRIPT_DIR}/lib/wist-pki.sh"

# 站点身份（dev/prod 共用）：控制中心 CA / 服务器证书 / 私钥放栈根 `identity/center/`，
# **不进资源树**（configs/）、整体作对外契约（sys-prj.yml 的 `contract: - identity`）。
# 容器只读挂它到 /wist-center/ca（模板 ca_cert_path 指向 /wist-center/ca/control-center.pem）。
IDENTITY_DIR="${CENTER_IDENTITY_DIR:-${STACK_ROOT}/identity/center}"

# 中心凭据的密钥文件：wist-center 配置里写 `${SEC_CENTER_ADMIN_TOKEN}` / `${SEC_CENTER_HMAC_SECRET}`，
# 启动时由 `WIST_CENTER_SEC_FILE` 指向本文件解析（compose 只读挂 <栈根>/.wist → /secrets）。
SEC_FILE="${STACK_ROOT}/.wist/sec-value.yml"

# 密钥读取统一走 gops（路径/权限/格式校验都在那里）；见 scripts/lib/sec.sh。
# shellcheck source=lib/sec.sh
# shellcheck disable=SC1091
. "${SCRIPT_DIR}/lib/sec.sh"

PG_SUPERUSER="${PG_SUPERUSER:-demo}"
PG_SUPERUSER_PASSWORD="${PG_SUPERUSER_PASSWORD:-demo}"
PG_DB="${PG_DB:-insight_demo}"
VICTORIA_METRICS_URL="${VICTORIA_METRICS_URL:-}"
GATEWAY_IMAGE="${GATEWAY_IMAGE:-wist-gateway:latest}"
# 网关部署工程模板仓库：`install-all` 脚本 clone 它来落工程（中心默认值见 wist-center 的 config）。
GATEWAY_PRJ_TPL_REPO="${GATEWAY_PRJ_TPL_REPO:-https://wgc-git.beta.jingang.cloud/gateway-tx.git}"
# 规则 / 配置发布入口：规则仓 + 至少一个 infra 仓才启用（tag 列表 + 发布都要有目标仓库）。
# 自建模式用 WP_INFRA_REPO_URL；平台模式用 PLATFORM_INFRA_REPO_URL（可同时配置）。
# 缺规则仓或两者皆空时保持关闭，避免中心因为 repo 为空起不来；运维补齐后再重新 localize。
WP_RULES_REPO_URL="${WP_RULES_REPO_URL:-}"
WP_INFRA_REPO_URL="${WP_INFRA_REPO_URL:-}"
PLATFORM_INFRA_REPO_URL="${PLATFORM_INFRA_REPO_URL:-}"
GIT_PROXY_PUBLIC_BASE="${GIT_PROXY_PUBLIC_BASE:-}"
GIT_PROXY_DOMAIN="${GIT_PROXY_DOMAIN:-}"
GIT_PROXY_HOST_PORT="${GIT_PROXY_HOST_PORT:-18082}"
# 程序访问凭据（wist-cred 验证方）：来自 vars 的 CREDENTIALS_ENABLED（'true' / 'false'）。
# 兜底默认与 `sys/setting/vars.yml` 保持一致（默认开）——两边不一致会出现「配置渲染成
# enabled=false、变量却是 true」这种静默错位。
CREDENTIALS_ENABLED="${CREDENTIALS_ENABLED:-true}"
CREDENTIALS_REQUIRE_SIGNATURE="${CREDENTIALS_REQUIRE_SIGNATURE:-true}"
# 调查报告读口（证据库经计算区 BFF）：来自 vars 的 EVIDENCE_ENABLED（'true' / 'false'）。
# 关着 = 渲染时整段 `[evidence]` 省略（中心只显示任务状态，不报未解析变量）。
EVIDENCE_ENABLED="${EVIDENCE_ENABLED:-false}"
FIELD_API_URL="${FIELD_API_URL:-}"
EVIDENCE_CA_FILE="${EVIDENCE_CA_FILE:-}"
# 暴露面实测灯塔（`[light]`）：来自 vars 的 LIGHT_*；开关是运行态控制（管理面切换）。
LIGHT_ENVIRONMENT_ID="${LIGHT_ENVIRONMENT_ID:-env-default}"
# Hub 软件源（`[packages.hub]`）：开开关时必须同时有地址与密钥文件里的 hub_source_token。
HUB_SOURCE_ENABLED="${HUB_SOURCE_ENABLED:-false}"
HUB_SOURCE_BASE_URL="${HUB_SOURCE_BASE_URL:-}"
HUB_SOURCE_CA_FILE="${HUB_SOURCE_CA_FILE:-}"
HUB_SOURCE_INSECURE_TLS="${HUB_SOURCE_INSECURE_TLS:-false}"
case "${EVIDENCE_ENABLED}" in
  true|false) ;;
  *)
    echo "错误：EVIDENCE_ENABLED 只能是 'true' 或 'false'（当前：'${EVIDENCE_ENABLED}'）" >&2
    exit 1
    ;;
esac
case "${LIGHT_ENVIRONMENT_ID}" in
  ''|*["'\\"]*|*$'\n'*)
    echo "错误：LIGHT_ENVIRONMENT_ID 必须是非空且不含引号/反斜杠/换行的文本：'${LIGHT_ENVIRONMENT_ID}'" >&2
    exit 1
    ;;
esac
case "${HUB_SOURCE_ENABLED}" in
  true|false) ;;
  *)
    echo "错误：HUB_SOURCE_ENABLED 只能是 'true' 或 'false'（当前：'${HUB_SOURCE_ENABLED}'）" >&2
    exit 1
    ;;
esac
case "${HUB_SOURCE_INSECURE_TLS}" in
  true|false) ;;
  *)
    echo "错误：HUB_SOURCE_INSECURE_TLS 只能是 'true' 或 'false'（当前：'${HUB_SOURCE_INSECURE_TLS}'）" >&2
    exit 1
    ;;
esac
if [[ "${HUB_SOURCE_ENABLED}" == "true" && "${HUB_SOURCE_INSECURE_TLS}" == "true" && -n "${HUB_SOURCE_CA_FILE}" ]]; then
  echo "错误：HUB_SOURCE_CA_FILE 与 HUB_SOURCE_INSECURE_TLS 互斥，只能选一个" >&2
  exit 1
fi
if [[ "${HUB_SOURCE_ENABLED}" == "true" && -z "${HUB_SOURCE_BASE_URL}" ]]; then
  echo "错误：HUB_SOURCE_ENABLED=true 但 HUB_SOURCE_BASE_URL 为空（Hub 开放面基址 / 控制台入口）" >&2
  exit 1
fi
if [[ "${EVIDENCE_ENABLED}" == "true" && -z "${FIELD_API_URL}" ]]; then
  echo "错误：EVIDENCE_ENABLED=true 但 FIELD_API_URL 为空（计算区对外地址）" >&2
  exit 1
fi
for _flag in "${CREDENTIALS_ENABLED}" "${CREDENTIALS_REQUIRE_SIGNATURE}"; do
  case "${_flag}" in
    true | false) ;;
    *)
      echo "错误：CREDENTIALS_ENABLED / CREDENTIALS_REQUIRE_SIGNATURE 只能是 'true' 或 'false'（当前：'${_flag}'）" >&2
      exit 1
      ;;
  esac
done
WP_RULES_REPO_ENABLED="false"
WP_INFRA_REPO_ENABLED="false"
PLATFORM_INFRA_REPO_ENABLED="false"
[[ -n "${WP_RULES_REPO_URL}" ]] && WP_RULES_REPO_ENABLED="true"
[[ -n "${WP_INFRA_REPO_URL}" ]] && WP_INFRA_REPO_ENABLED="true"
[[ -n "${PLATFORM_INFRA_REPO_URL}" ]] && PLATFORM_INFRA_REPO_ENABLED="true"
WPARSE_RELEASE_ENABLED="false"
if [[ "${WP_RULES_REPO_ENABLED}" == "true" && ( "${WP_INFRA_REPO_ENABLED}" == "true" || "${PLATFORM_INFRA_REPO_ENABLED}" == "true" ) ]]; then
  WPARSE_RELEASE_ENABLED="true"
elif [[ "${WP_RULES_REPO_ENABLED}" == "true" || "${WP_INFRA_REPO_ENABLED}" == "true" || "${PLATFORM_INFRA_REPO_ENABLED}" == "true" ]]; then
  echo "  ⚠ Git 仓库配置不完整（需要 WP_RULES_REPO_URL + 至少一个 infra 仓 WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL），wparse_release 保持关闭" >&2
else
  # 产品默认值就是空（模板不绑定客户仓库），所以这里是**正常形态**而不是漏配 ——
  # 但仍要说一句：否则「发布页没有 ④/⑤/⑥」会被当成中心坏了。
  echo "  · 未配置 Git 仓库（WP_RULES_REPO_URL / WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL）：wparse_release 关闭（发布页无 ④/⑤/⑥）" >&2
fi
# 这些 URL 会原样写进 value.json；含引号 / 反斜杠 / 换行会破坏 JSON，提前拒掉。
case "${WP_RULES_REPO_URL}${WP_INFRA_REPO_URL}${PLATFORM_INFRA_REPO_URL}${GATEWAY_PRJ_TPL_REPO}${HUB_SOURCE_BASE_URL}${HUB_SOURCE_CA_FILE}" in
  *'"'* | *'\'* | *$'\n'* | *$'\r'*)
    echo "错误：WP_RULES_REPO_URL / WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL / GATEWAY_PRJ_TPL_REPO / HUB_SOURCE_BASE_URL / HUB_SOURCE_CA_FILE 含 JSON 非法字符（引号 / 反斜杠 / 换行）" >&2
    exit 1
    ;;
esac
# 已启用时必须能解析 `${SEC_WP_GIT_PUB_TOKEN}`：缺失会让中心启动时才报“未解析变量”，
# 在这里提前说清楚（不打印 token 值）。
if [[ "${WPARSE_RELEASE_ENABLED}" == "true" ]]; then
  WP_GIT_PUB_TOKEN_CHECK="$(sec_get_optional "${STACK_ROOT}" wp_git_pub_token)"
  if [[ -z "${WP_GIT_PUB_TOKEN_CHECK}" ]]; then
    echo "错误：wparse_release 已启用，但 .wist/sec-value.yml 缺少 wp_git_pub_token（CNB 需 repo-release:r）" >&2
    exit 1
  fi
fi
# 已启用 Hub 软件源时必须能解析 `${SEC_HUB_SOURCE_TOKEN}`：缺失会让中心启动时才报未解析变量。
if [[ "${HUB_SOURCE_ENABLED}" == "true" ]]; then
  HUB_SOURCE_TOKEN_CHECK="$(sec_get_optional "${STACK_ROOT}" hub_source_token)"
  if [[ -z "${HUB_SOURCE_TOKEN_CHECK}" ]]; then
    echo "错误：HUB_SOURCE_ENABLED=true，但 .wist/sec-value.yml 缺少 hub_source_token（Hub 调用令牌 wcr_…）" >&2
    exit 1
  fi
fi

note() { echo "  $*"; }

# 凭据 listener 能起来的前提：cred 的一次性接入命令已经把三件材料落到 identity/center/cred/。
# 这里只校验，不生成 —— 私钥与服务器证书只能由 cred 按 CSR 签出。
if [[ "${CREDENTIALS_ENABLED}" == "true" ]]; then
  missing_cred=""
  for name in server.crt server.key client-ca.pem; do
    [[ -f "${IDENTITY_DIR}/cred/${name}" ]] || missing_cred="${missing_cred} ${name}"
  done
  # 签名公钥只在开启验签时必需（升级窗口可先关）。
  if [[ "${CREDENTIALS_REQUIRE_SIGNATURE}" == "true" ]]; then
    [[ -f "${IDENTITY_DIR}/cred/issuer-signing.pub" ]] \
      || missing_cred="${missing_cred} issuer-signing.pub"
  fi
  if [[ -n "${missing_cred}" ]]; then
    cat >&2 <<EOF
错误：CREDENTIALS_ENABLED=true，但 ${IDENTITY_DIR}/cred/ 缺少：${missing_cred# }

请先在 wist-cred 页面为认证系统「wist-center」生成一条接入命令，在中心主机上执行（--dir 指向本目录）：
  curl -fsSLk '<接入命令>' | bash -s -- --insecure \\
    --dir '${IDENTITY_DIR}/cred' \\
    --host '<cred 推送时使用的名字>' \\
    --roles 'admin,api'

--host 会写进证书 SAN，必须与 cred 推送时使用的名字一致；
收数地址不在命令行里，在 cred 的「认证系统」里登记：
  https://<cred 能访问到的中心地址>:3103/api/v1/internal/credentials（端口与 CREDENTIALS_HOST_PORT 对齐）

完成后重新 gops sys localize。
EOF
    exit 1
  fi
  note "凭据 listener 材料就绪：${IDENTITY_DIR}/cred/"
  if [[ ! -f "${IDENTITY_DIR}/cred/issuer-root.pub" ]]; then
    note "⚠ ${IDENTITY_DIR}/cred/issuer-root.pub 缺失：cred 打开 include_issuer_keys_in_bundle 后，带 keyset 的 bundle 会被拒"
    note "  → 重新跑 cred 接入命令，或从 cred 导出 issuer-root.pub 后重跑 localize"
  fi
fi

if [[ -z "${DOMAIN}" ]]; then
  echo "用法: $0 <配置目录> <对外域名>  （或设 WEB_WGC_DOMAIN）" >&2
  exit 2
fi

case "${DOMAIN}" in
  *[!A-Za-z0-9.-]* | .* | *.)
    echo "域名不合法：'${DOMAIN}'（只允许 [A-Za-z0-9.-]，且不以点开头/结尾）" >&2
    exit 1
    ;;
esac

mkdir -p "${IDENTITY_DIR}" "${CONFIG_DIR}/state" "${CONFIG_DIR}/logs" "${STACK_ROOT}/artifacts"

# 服务器证书 SAN 要同时覆盖：管理面/UI 域名与**公网网关面域名**。
# 后者留空 = 派生 `api.<WEB_WGC_DOMAIN>`，可用 API_WGC_DOMAIN 覆盖。
API_WGC_DOMAIN="${API_WGC_DOMAIN:-api.${DOMAIN}}"
EXTRA_SANS="${API_WGC_DOMAIN}"

# Git Proxy 的独立域名（可选）：网关拉规则的地址与它共享同一张叶证书，所以必须也进 SAN。
# 留空 = 沿用 API_WGC_DOMAIN（过渡态地址带端口）。
if [[ -n "${GIT_PROXY_DOMAIN}" ]]; then
  case "${GIT_PROXY_DOMAIN}" in
    *[!A-Za-z0-9.-]* | .* | *.)
      echo "GIT_PROXY_DOMAIN 不合法：'${GIT_PROXY_DOMAIN}'（只允许 [A-Za-z0-9.-]，且不以点开头/结尾）" >&2
      exit 1
      ;;
  esac
  # 去重：与 DOMAIN / API_WGC_DOMAIN 相同时没有追加的必要。
  if [[ "${GIT_PROXY_DOMAIN}" != "${DOMAIN}" && "${GIT_PROXY_DOMAIN}" != "${API_WGC_DOMAIN}" ]]; then
    EXTRA_SANS="${EXTRA_SANS},${GIT_PROXY_DOMAIN}"
  fi
fi

# Git Proxy 的网关可达基址：中心生成 install-all 脚本时用它拼 WPARSE_PROJECT_*_REPO
# （Gateway 主机视角；wparse 从这里拉规则/配置）。显式 GIT_PROXY_PUBLIC_BASE 优先，
# 否则按 GIT_PROXY_DOMAIN（缺省 API_WGC_DOMAIN）+ GIT_PROXY_HOST_PORT 推导；443 不带端口。
case "${GIT_PROXY_HOST_PORT}" in
  '' | *[!0-9]*)
    echo "GIT_PROXY_HOST_PORT 不合法：'${GIT_PROXY_HOST_PORT}'（应为端口号）" >&2
    exit 1
    ;;
esac
if [[ -n "${GIT_PROXY_PUBLIC_BASE}" ]]; then
  GIT_PROXY_BASE="${GIT_PROXY_PUBLIC_BASE%/}"
else
  _git_proxy_host="${GIT_PROXY_DOMAIN:-${API_WGC_DOMAIN}}"
  if [[ "${GIT_PROXY_HOST_PORT}" == "443" ]]; then
    GIT_PROXY_BASE="https://${_git_proxy_host}"
  else
    GIT_PROXY_BASE="https://${_git_proxy_host}:${GIT_PROXY_HOST_PORT}"
  fi
fi
case "${GIT_PROXY_BASE}" in
  http://* | https://*) ;;
  *)
    echo "GIT_PROXY_PUBLIC_BASE / GIT_PROXY_BASE 必须以 http:// 或 https:// 开头：'${GIT_PROXY_BASE}'" >&2
    exit 1
    ;;
esac
case "${GIT_PROXY_BASE}" in
  *'"'* | *'\'* | *$'\n'* | *$'\r'*)
    echo "GIT_PROXY_PUBLIC_BASE 含 JSON 非法字符（引号 / 反斜杠 / 换行）" >&2
    exit 1
    ;;
esac

# ── 1) 控制中心 CA（信任根 + 服务器证书）：缺失才生成，落站点身份目录 ──
# control-center.pem 是分发给所有网关的信任根（control_center.trust_bundle）；
# 换它 = 换公章，已分发的信任根全部失效 → 非缺失一律不碰，轮换要显式 FORCE=1。
if [[ -f "${IDENTITY_DIR}/control-center.pem" ]]; then
  note "CA 已存在（${IDENTITY_DIR}/control-center.pem），跳过生成"
else
  note "生成控制中心 CA / 服务器证书（SAN: ${DOMAIN}）→ ${IDENTITY_DIR}"
  "${SCRIPT_DIR}/gen-center-ca.sh" "${IDENTITY_DIR}" "${DOMAIN}" "${EXTRA_SANS}"
fi

# ── 1b) 服务器证书（叶）：SAN 必须覆盖对外域名（+ localhost/127.0.0.1）──
#   前端反代（web 容器，见 sys/docker-compose.yml）用它终止 HTTPS；网关校 init_url 主机名也用它。
#   **CA 不变** —— 换域名 / 加 SAN 只重签这张叶；幂等（已覆盖就不重签）。
"${SCRIPT_DIR}/ensure-center-server-cert.sh" "${IDENTITY_DIR}" "${DOMAIN}" "${EXTRA_SANS}"

# ── 1c) 网关客户端 CA（CA-G）：缺失才生成 ──
#   中心用它给「注册入网」的网关签发**客户端证书**（mTLS）。路径不另配：中心默认取同目录的
#   `gateway-client-ca.{pem,key.pem}`（= 站点身份 `identity/center/`，容器**只读**挂到 /wist-center/ca）。
#   **必须宿主侧备料**：该目录是**只读挂载**，缺 CA-G 时中心会尝试现生成，直接以
#   `failed to write /wist-center/ca/gateway-client-ca.tmp: Read-only file system` 崩溃重启
#   （全新现场、以及从旧版本升上来但没搬过 CA-G 的现场，都会踩）。
#   幂等：已存在即跳过 —— 换 CA-G = 已入网网关的客户端证书全部失效（须重入网），非缺失一律不碰。
#   密钥用 EC P-384 / PKCS#8（与中心自身生成的一致）；证书自签、basicConstraints=CA:TRUE。
GW_CLIENT_CA_KEY="${IDENTITY_DIR}/gateway-client-ca.key.pem"
GW_CLIENT_CA_CRT="${IDENTITY_DIR}/gateway-client-ca.pem"
wist_pki ca ensure --cert "${GW_CLIENT_CA_CRT}" --key "${GW_CLIENT_CA_KEY}" \
  --cn "WarpInsight Gateway Client CA" --days "${GW_CLIENT_CA_DAYS:-3650}"

# 注：**现场态（站点事实 `public_url`）不在本脚本里** —— **声明** `${IDENTITY_DIR}/wist-center-pub.toml`
#   （只写 `${VAR}`、可重渲）由 tpl 渲染；**值** `${IDENTITY_DIR}/.env` 由 scripts/init-center-pub.sh
#   按缺补齐（升级 / 重渲永不覆盖；compose 用 WIST_CENTER_PUB_CONFIG 指过去）。

# ── 2) 中心凭据：**只校验**，不生成 / 不补键（密钥是运维输入）──
#   配置里只写 `${SEC_CENTER_ADMIN_TOKEN}` / `${SEC_CENTER_HMAC_SECRET}`，中心启动时用
#   `WIST_CENTER_SEC_FILE` 从密钥文件解析（键 center_admin_token / center_hmac_secret
#   → orion-sec 规范成 SEC_CENTER_ADMIN_TOKEN / SEC_CENTER_HMAC_SECRET）。
#   center_db_password 供 center_app 使用（db-init 与中心 DSN 共用）。
required_center_secrets_hint() {
  cat >&2 <<'EOF'
请在 <栈根>/.wist/sec-value.yml（0640：属主=部署账号、属组=999）里提供：
  center_admin_token: "..."
  center_hmac_secret: "..."
  center_db_password: "..."
EOF
}

[[ -f "${SEC_FILE}" ]] || {
  echo "错误：缺少密钥文件 ${SEC_FILE}" >&2
  required_center_secrets_hint
  exit 1
}

# 前两个仅用于校验：运行时由容器自己从密钥文件解析。
CENTER_ADMIN_TOKEN="$(sec_get_optional "${STACK_ROOT}" center_admin_token)"
CENTER_HMAC_SECRET="$(sec_get_optional "${STACK_ROOT}" center_hmac_secret)"
CENTER_DB_PASSWORD="$(sec_get_optional "${STACK_ROOT}" center_db_password)"

missing_secrets=()
[[ -n "${CENTER_ADMIN_TOKEN}" ]] || missing_secrets+=("center_admin_token")
[[ -n "${CENTER_HMAC_SECRET}" ]] || missing_secrets+=("center_hmac_secret")
[[ -n "${CENTER_DB_PASSWORD}" ]] || missing_secrets+=("center_db_password")
if [[ ${#missing_secrets[@]} -gt 0 ]]; then
  echo "错误：${SEC_FILE} 缺少（或为空）：${missing_secrets[*]}" >&2
  required_center_secrets_hint
  exit 1
fi

# 纯数字密码容易被配置加载层（try_parsing）误判类型；统一要求含字母。
case "${CENTER_DB_PASSWORD}" in
  *[!0-9]*) ;;
  *)
    echo "错误：center_db_password 是纯数字；请改成含字母的值（.wist/sec-value.yml）" >&2
    exit 1
    ;;
esac

# db-schema / 中心连接使用的 app 账号（db-init 创建并收紧权限）。
CENTER_ENV="${CONFIG_DIR}/center.env"
tmp_env="$(mktemp "${CONFIG_DIR}/.center.env.XXXXXX")"
cat >"${tmp_env}" <<EOF
PGUSER=center_app
PGPASSWORD=${CENTER_DB_PASSWORD}
PGDATABASE=${PG_DB}
EOF
chmod 600 "${tmp_env}"
if [[ -f "${CENTER_ENV}" ]] && cmp -s "${tmp_env}" "${CENTER_ENV}"; then
  rm -f "${tmp_env}"
  # 内容没变也要收紧权限：旧版本写的是 644，不修就会让含口令的文件一直 world 可读。
  chmod 600 "${CENTER_ENV}"
  note "center.env 无变化：${CENTER_ENV}"
else
  mv -f "${tmp_env}" "${CENTER_ENV}"
  note "已写 center.env（600）：${CENTER_ENV}"
fi

# ── 3) 渲染值 value.json（gx.tpl 的输入）──
# 必须落在脚本里，不能在 operators.gxl 里 printf：GXL 字符串不做转义还原，且 /bin/sh 可能是 dash
# （与 init-web-conf.sh 同一原因）。值本身都经过上面的域名校验 / 由环境变量给定，不含特殊字符。
VALUE_JSON="${CONFIG_DIR}/wist-center.value.json"
tmp="$(mktemp "${CONFIG_DIR}/.wist-center.value.XXXXXX")"
cat >"${tmp}" <<EOF
{
  "database_url": "postgres://center_app:${CENTER_DB_PASSWORD}@postgres:5432/${PG_DB}",
  "store_path": "state/warp-insight-center-store.json",
  "victoriametrics_url": "${VICTORIA_METRICS_URL}",
  "ca_cert_path": "/wist-center/ca/control-center.pem",
  "artifact_dir": "artifacts",
  "gateway_image": "${GATEWAY_IMAGE}",
  "gateway_prj_tpl_repo": "${GATEWAY_PRJ_TPL_REPO}",
  "wparse_release_enabled": ${WPARSE_RELEASE_ENABLED},
  "wp_rules_repo_enabled": ${WP_RULES_REPO_ENABLED},
  "wp_infra_repo_enabled": ${WP_INFRA_REPO_ENABLED},
  "platform_infra_repo_enabled": ${PLATFORM_INFRA_REPO_ENABLED},
  "git_proxy_base": "${GIT_PROXY_BASE}",
  "wp_rules_repo": "${WP_RULES_REPO_URL}",
  "wp_infra_repo": "${WP_INFRA_REPO_URL}",
  "platform_infra_repo": "${PLATFORM_INFRA_REPO_URL}",
  "credentials_enabled": ${CREDENTIALS_ENABLED},
  "credentials_require_signature": ${CREDENTIALS_REQUIRE_SIGNATURE},
  "evidence_enabled": ${EVIDENCE_ENABLED},
  "field_api_url": "${FIELD_API_URL}",
  "evidence_ca_file": "${EVIDENCE_CA_FILE}",
  "light_environment_id": "${LIGHT_ENVIRONMENT_ID}",
  "hub_source_enabled": ${HUB_SOURCE_ENABLED},
  "hub_source_base_url": "${HUB_SOURCE_BASE_URL}",
  "hub_source_ca_file": "${HUB_SOURCE_CA_FILE}",
  "hub_source_insecure_tls": ${HUB_SOURCE_INSECURE_TLS}
}
EOF
# value.json 里有 DB 应用账号的口令（database_url），不能对其他用户可读：
# 它只在 localize 期间被 gx.tpl 读取，收紧到 600 不影响任何容器挂载。
chmod 600 "${tmp}"

if [[ -f "${VALUE_JSON}" ]] && cmp -s "${tmp}" "${VALUE_JSON}"; then
  rm -f "${tmp}"
  # 同上：旧版本写的是 644；幂等分支也要把权限修回来。
  chmod 600 "${VALUE_JSON}"
  note "渲染值与当前一致，跳过：${VALUE_JSON}"
else
  mv -f "${tmp}" "${VALUE_JSON}"
  note "已写渲染值：${VALUE_JSON}（由 localize 渲染 wist-center.toml）"
fi

note "控制中心备料完成：配置 ${CONFIG_DIR} + 身份 ${IDENTITY_DIR}（CA、渲染值就绪；localize 随后渲染 wist-center.toml）"
note "中心凭据密钥文件：${SEC_FILE}（键 center_admin_token / center_hmac_secret）"
