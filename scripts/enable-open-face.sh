#!/usr/bin/env bash
# 把本栈从「已接入 wist-cred、但还没开开放面」收敛到「开放面可用」（幂等）。
#
# 它只做本地准备与验证，**不消耗** cred 接入券、也不需要 cred 管理口令：
#   1. 校验 identity/center/cred 的四件材料；
#   2. 校验证书 SAN 覆盖 cred 连中心用的名字；
#   3. 修 cred.toml 的 [verify] roles（补上 admin / api）；
#   4. 把 CREDENTIALS_ENABLED / CREDENTIALS_BIND_IP / CENTER_OPEN_ADDR /
#      CENTER_OPEN_DOMAIN 写进现场值文件；
#   5. --apply 时跑 gops sys localize + gops run stop + gops run start，并探活开放面。
#
# 用法：
#   ./scripts/enable-open-face.sh \
#     --endpoint https://<center>:3103/api/v1/internal/credentials \
#     [--host <cred 连中心用的名字>] [--bind-ip <center 内网 IP>] \
#     [--open-domain <开放面域名>] [--values <sys_value.yml>] \
#     [--apply] [--no-verify]
#
# 说明：
#   · --endpoint 是 cred 页面里为 wist-center 登记的「收数地址」，也是证书 SAN 的依据；
#   · --host 默认取 endpoint 的 host。接入脚本只认 DNS:<host>，所以必须用域名；
#   · --bind-ip 默认取 endpoint host 解析出的第一个地址；解析到回环就绑 127.0.0.1。
#     跨主机（cred 不在本机）时必须填 cred 能访问到的内网地址；
#   · --open-domain 默认取 .env 的 API_WGC_DOMAIN；再没有就要求显式给；
#   · 不加 --apply 只打印计划，不改任何文件。
#
# 环境变量：
#   GOPS_BIN                  gops 的绝对路径（默认找 PATH / $HOME/bin/gops）
#   CREDENTIALS_DIR           接入材料目录（默认 identity/center/cred）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STACK_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
CRED_DIR="${CREDENTIALS_DIR:-${STACK_ROOT}/identity/center/cred}"
ENV_FILE="${STACK_ROOT}/.env"

ENDPOINT=""
PEER_HOST=""
BIND_IP=""
OPEN_DOMAIN=""
VALUES=""
APPLY=0
VERIFY=1

die() { printf '错误：%s\n' "$*" >&2; exit 1; }
note() { printf '  %s\n' "$*"; }
step() { printf '\n▶ %s\n' "$*"; }

usage() {
  cat <<'USAGE'
用法:
  ./scripts/enable-open-face.sh --endpoint <cred 收数地址> [选项]

必填:
  --endpoint <url>      cred 页面里为 wist-center 登记的收数地址，例如
                        https://center.internal:3103/api/v1/internal/credentials

选项:
  --host <name>         证书 SAN（默认取 endpoint 的 host；必须是 DNS 名）
  --bind-ip <ip>        3103 的宿主绑定地址（默认取 endpoint host 解析出的地址）
  --open-domain <name>  开放面域名（默认取 .env 的 API_WGC_DOMAIN）
  --values <file>       现场值文件（默认自动找 values/sys_value.yml 或 ../values/*/sys_value.yml）
  --apply               写值并执行 localize + stop + start（不加只打印计划）
  --no-verify           --apply 后跳过开放面探活（测试用）
  -h, --help            显示本帮助
USAGE
}

env_value() {
  local key="$1" fallback="$2" value=""
  if [[ -f "${ENV_FILE}" ]]; then
    value="$(awk -v k="${key}" 'index($0, k "=") == 1 { sub(/^[^=]*=/, ""); print; exit }' "${ENV_FILE}")"
  fi
  printf '%s' "${value:-${fallback}}"
}

resolve_ip() {
  local host="$1" ip=""
  if command -v getent >/dev/null 2>&1; then
    ip="$(getent hosts "${host}" 2>/dev/null | awk 'NR == 1 { print $1 }')"
  elif command -v dig >/dev/null 2>&1; then
    ip="$(dig +short A "${host}" 2>/dev/null | awk 'NR == 1 { print }')"
  fi
  printf '%s' "${ip}"
}

gops_bin() {
  if [[ -n "${GOPS_BIN:-}" && -x "${GOPS_BIN}" ]]; then
    printf '%s' "${GOPS_BIN}"
    return 0
  fi
  if command -v gops >/dev/null 2>&1; then
    command -v gops
    return 0
  fi
  if [[ -x "${HOME}/bin/gops" ]]; then
    printf '%s' "${HOME}/bin/gops"
    return 0
  fi
  return 1
}

upsert_value() {
  local file="$1" key="$2" value="$3" tmp
  tmp="$(mktemp)"
  awk -v k="${key}" -v v="${value}" '
    $0 ~ "^[[:space:]]*" k "[[:space:]]*:" { if (!done) { print k ": " v; done = 1 }; next }
    { print }
    END { if (!done) print k ": " v }
  ' "${file}" >"${tmp}"
  # 用 cat 覆盖而不是 mv：保留现场值文件原来的属主 / 模式。
  cat "${tmp}" >"${file}"
  rm -f "${tmp}"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --endpoint)
      [[ $# -ge 2 ]] || die "--endpoint 需要一个值"
      ENDPOINT="$2"
      shift 2
      ;;
    --host)
      [[ $# -ge 2 ]] || die "--host 需要一个值"
      PEER_HOST="$2"
      shift 2
      ;;
    --bind-ip)
      [[ $# -ge 2 ]] || die "--bind-ip 需要一个值"
      BIND_IP="$2"
      shift 2
      ;;
    --open-domain)
      [[ $# -ge 2 ]] || die "--open-domain 需要一个值"
      OPEN_DOMAIN="$2"
      shift 2
      ;;
    --values)
      [[ $# -ge 2 ]] || die "--values 需要一个值"
      VALUES="$2"
      shift 2
      ;;
    --apply)
      APPLY=1
      shift
      ;;
    --no-verify)
      VERIFY=0
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      die "未知参数：$1（-h 看用法）"
      ;;
  esac
done

[[ -n "${ENDPOINT}" ]] || die "--endpoint 必填（cred 页面里为 wist-center 登记的收数地址）"

if [[ -z "${PEER_HOST}" ]]; then
  authority="${ENDPOINT#*://}"
  authority="${authority%%/*}"
  PEER_HOST="${authority%%:*}"
fi
[[ -n "${PEER_HOST}" ]] || die "无法从 --endpoint 推出 --host，请显式给"

case "${ENDPOINT}" in
  */api/v1/internal/credentials) ;;
  *)
    note "警告：endpoint 末尾不是 /api/v1/internal/credentials（cred ≥0.4.12 会自动补；旧版可能 404）"
    ;;
esac

OPEN_HOST_PORT="$(env_value CENTER_OPEN_HOST_PORT 3104)"
CRED_HOST_PORT="$(env_value CREDENTIALS_HOST_PORT 3103)"
if [[ -z "${OPEN_DOMAIN}" ]]; then
  OPEN_DOMAIN="$(env_value API_WGC_DOMAIN '')"
fi

if [[ -z "${BIND_IP}" ]]; then
  case "${PEER_HOST}" in
    localhost | 127.*)
      BIND_IP="127.0.0.1"
      ;;
    *)
      BIND_IP="$(resolve_ip "${PEER_HOST}")"
      ;;
  esac
  [[ -n "${BIND_IP}" ]] || die "解析不出 ${PEER_HOST} 的地址；请用 --bind-ip 指定中心的内网 IP"
fi

if [[ -z "${VALUES}" ]]; then
  if [[ -f "${STACK_ROOT}/values/sys_value.yml" ]]; then
    VALUES="${STACK_ROOT}/values/sys_value.yml"
  else
    candidates=("${STACK_ROOT}"/../values/*/sys_value.yml)
    if [[ ${#candidates[@]} -eq 1 && -f "${candidates[0]}" ]]; then
      VALUES="${candidates[0]}"
    fi
  fi
fi

step "检查接入材料"
for name in server.crt server.key client-ca.pem cred.toml; do
  [[ -f "${CRED_DIR}/${name}" ]] || die "缺 ${CRED_DIR}/${name}（先按 README 跑 wist-cred 接入命令）"
  note "${name} ✓"
done
if [[ -f "${CRED_DIR}/issuer-signing.pub" ]]; then
  note "issuer-signing.pub ✓"
else
  note "WARN: 缺 issuer-signing.pub（cred 没配签名钥）；CREDENTIALS_REQUIRE_SIGNATURE=true 时 localize 会失败"
fi

step "校验证书 SAN"
san="$(openssl x509 -in "${CRED_DIR}/server.crt" -noout -ext subjectAltName 2>/dev/null || true)"
case "${san}" in
  *"DNS:${PEER_HOST}"*)
    note "SAN 覆盖 ${PEER_HOST} ✓"
    ;;
  *)
    die "证书 SAN 不含 DNS:${PEER_HOST}（实际：${san:-<空>}）；接入时 --host 必须与 cred 连中心的域名一致"
    ;;
esac

step "检查 cred.toml 的 roles"
roles_line="$(awk '
  /^[[:space:]]*#/ { next }
  /^[[:space:]]*roles[[:space:]]*=/ {
    line = $0
    sub(/^[^=]*=[[:space:]]*/, "", line)
    sub(/[[:space:]]*#.*$/, "", line)
    print line
    exit
  }
' "${CRED_DIR}/cred.toml")"
roles_ok=0
if [[ "${roles_line}" == *'"admin"'* && "${roles_line}" == *'"api"'* ]]; then
  roles_ok=1
  note "roles 已含 admin / api ✓"
else
  note "需要补 roles = [\"admin\", \"api\"]（当前：${roles_line:-<未写>}）"
fi

step "计划"
note "cert dir    : ${CRED_DIR}"
note "endpoint    : ${ENDPOINT}"
note "host / SAN  : ${PEER_HOST}"
note "bind ip     : ${BIND_IP}"
note "open domain : ${OPEN_DOMAIN:-<未配置>}"
note "values      : ${VALUES:-<未找到>}"
note "open port   : ${OPEN_HOST_PORT}"
note "cred port   : ${CRED_HOST_PORT}"
[[ -n "${OPEN_DOMAIN}" ]] || die "开放面域名未知：用 --open-domain 指定，或在现场 .env 里先 localize 出 API_WGC_DOMAIN"
[[ -n "${VALUES}" && -f "${VALUES}" ]] || die "找不到现场 values 文件：用 --values 指定（例如 ../values/wist-center-stack/sys_value.yml）"

if [[ ${APPLY} -ne 1 ]]; then
  printf '\n（未加 --apply：只做检查与计划，未改任何文件）\n'
  exit 0
fi

mkdir -p "${STACK_ROOT}/.run"

if [[ ${roles_ok} -ne 1 ]]; then
  step "补 cred.toml 的 roles"
  cp -p "${CRED_DIR}/cred.toml" "${STACK_ROOT}/.run/cred.toml.bak.$(date +%Y%m%d-%H%M%S).$$"
  tmp="$(mktemp "${CRED_DIR}/.cred.toml.XXXXXX")"
  awk -v line='roles = ["admin", "api"]' '
    /^[[:space:]]*#?[[:space:]]*roles[[:space:]]*=/ { if (!done) { print line; done = 1 }; next }
    { print }
    END { if (!done) print line }
  ' "${CRED_DIR}/cred.toml" >"${tmp}"
  chmod 0640 "${tmp}"
  mv "${tmp}" "${CRED_DIR}/cred.toml"
  note "roles 已更新"
fi

step "写入现场值"
mkdir -p "${HOME}/.backups"
backup="${HOME}/.backups/$(basename "${VALUES}").bak.$(date +%Y%m%d-%H%M%S).$$"
cp -p "${VALUES}" "${backup}"
note "已备份 ${backup}"
upsert_value "${VALUES}" "CREDENTIALS_ENABLED" "'true'"
upsert_value "${VALUES}" "CREDENTIALS_BIND_IP" "${BIND_IP}"
upsert_value "${VALUES}" "CENTER_OPEN_ADDR" "'0.0.0.0:${OPEN_HOST_PORT}'"
upsert_value "${VALUES}" "CENTER_OPEN_DOMAIN" "${OPEN_DOMAIN}"
note "已写入 CREDENTIALS_ENABLED / CREDENTIALS_BIND_IP / CENTER_OPEN_ADDR / CENTER_OPEN_DOMAIN"

GOPS="$(gops_bin)" || die "找不到 gops（用 GOPS_BIN 指定）"

step "应用配置"
(
  cd "${STACK_ROOT}"
  "${GOPS}" sys localize
)
(
  cd "${STACK_ROOT}"
  "${GOPS}" run stop
) || note "stop 跳过（栈可能未运行）"
(
  cd "${STACK_ROOT}"
  "${GOPS}" run start
)

if [[ ${VERIFY} -eq 1 ]]; then
  step "探活开放面"
  code="$(curl -sk -m 10 -o /dev/null -w '%{http_code}' "https://127.0.0.1:${OPEN_HOST_PORT}/api/v1/open/openapi.json" || true)"
  [[ "${code}" == "200" ]] || die "开放面探活失败：HTTP ${code}（看 configs/center/logs/wist-center.log）"
  note "GET /api/v1/open/openapi.json → 200 ✓"
fi

step "完成"
note "下一步：在 cred 页面为 wist-center 签发一个 roles 含 api 的凭据，"
note "把 wcr_… 填进控制台「接口可用性 → 执行自检」。"
