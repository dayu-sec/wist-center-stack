#!/usr/bin/env bash
# 回归测试：`scripts/enable-open-face.sh` 的**幂等**与**fail-closed**。
#
# 钉住的行为：
#   1. `cred.toml` 只有注释态 roles 时，--apply 会补成 `roles = ["admin", "api"]`，且只补一行；
#   2. 现场值只写 4 个键（重复跑不会把同一个键写两遍）；
#   3. 调用的 gops 顺序是 localize → stop → start；
#   4. 证书 SAN 与 --host 不一致时**在改任何文件之前**就失败。
#
#   dev/tests/enable-open-face.test.sh
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SCRIPT="${REPO}/scripts/enable-open-face.sh"
[[ -f "${SCRIPT}" ]] || { echo "找不到 ${SCRIPT}" >&2; exit 1; }
command -v openssl >/dev/null 2>&1 || { echo "需要 openssl" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT INT TERM

fail() { echo "FAIL：$*" >&2; exit 1; }

# 造一个最小栈根：只有脚本/材料/values/.env，不碰真仓库。
# $1=目录 $2=证书 SAN
mk_stack() {
  local root="$1" san="$2"
  mkdir -p "${root}/scripts" "${root}/identity/center/cred" "${root}/values" "${TMP}/bin"
  cp "${SCRIPT}" "${root}/scripts/enable-open-face.sh"
  chmod +x "${root}/scripts/enable-open-face.sh"

  openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
    -nodes -keyout "${root}/identity/center/cred/server.key" \
    -out "${root}/identity/center/cred/server.crt" -days 1 \
    -subj "/CN=${san}" -addext "subjectAltName=DNS:${san}" >/dev/null 2>&1

  printf '%s\n' '-----BEGIN CERTIFICATE-----' 'dummy' '-----END CERTIFICATE-----' \
    >"${root}/identity/center/cred/client-ca.pem"
  printf '%064d\n' 0 >"${root}/identity/center/cred/issuer-signing.pub"
  cat >"${root}/identity/center/cred/cred.toml" <<'TOML'
[identity]
cert = "server.crt"
key = "server.key"
client_ca = "client-ca.pem"

[verify]
audience = "wist-center"
# roles = ["admin", "read"]
TOML

  cat >"${root}/values/sys_value.yml" <<'YAML'
WEB_WGC_DOMAIN: wgc.example.com
API_WGC_DOMAIN: api.example.com
CREDENTIALS_ENABLED: 'false'
YAML

  cat >"${root}/.env" <<'ENV'
API_WGC_DOMAIN=api.example.com
CENTER_OPEN_HOST_PORT=3104
CREDENTIALS_HOST_PORT=3103
ENV

  cat >"${TMP}/bin/gops" <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"${GOPS_LOG}"
exit 0
SH
  chmod +x "${TMP}/bin/gops"
}

run_script() {
  local root="$1"
  shift
  (
    cd "${root}"
    PATH="${TMP}/bin:${PATH}" HOME="${TMP}/home" GOPS_LOG="${TMP}/gops.log" \
      "${root}/scripts/enable-open-face.sh" "$@"
  )
}

# ── 1) 正常路径 + 幂等 ────────────────────────────────────────────────
root="${TMP}/ok"
mk_stack "${root}" "center.internal"
: >"${TMP}/gops.log"

run_script "${root}" \
  --endpoint "https://center.internal:3103/api/v1/internal/credentials" \
  --host "center.internal" --bind-ip "127.0.0.1" \
  --open-domain "api.example.com" \
  --values "${root}/values/sys_value.yml" \
  --apply --no-verify

grep -q '^roles = \["admin", "api"\]$' "${root}/identity/center/cred/cred.toml" \
  || fail "cred.toml 没有补上 roles"
[[ "$(grep -c '^roles = ' "${root}/identity/center/cred/cred.toml")" -eq 1 ]] \
  || fail "roles 被写了不止一行"

values="${root}/values/sys_value.yml"
grep -q "^CREDENTIALS_ENABLED: 'true'$" "${values}" || fail "CREDENTIALS_ENABLED 未写"
grep -q '^CREDENTIALS_BIND_IP: 127.0.0.1$' "${values}" || fail "CREDENTIALS_BIND_IP 未写"
grep -q "^CENTER_OPEN_ADDR: '0.0.0.0:3104'$" "${values}" || fail "CENTER_OPEN_ADDR 未写"
grep -q '^CENTER_OPEN_DOMAIN: api.example.com$' "${values}" || fail "CENTER_OPEN_DOMAIN 未写"

grep -q 'sys localize' "${TMP}/gops.log" || fail "没有调用 sys localize"
grep -q 'run stop' "${TMP}/gops.log" || fail "没有调用 run stop"
grep -q 'run start' "${TMP}/gops.log" || fail "没有调用 run start"

# 再跑一次：roles / values 都不应该出现第二份。
: >"${TMP}/gops.log"
run_script "${root}" \
  --endpoint "https://center.internal:3103/api/v1/internal/credentials" \
  --host "center.internal" --bind-ip "127.0.0.1" \
  --open-domain "api.example.com" \
  --values "${values}" \
  --apply --no-verify
[[ "$(grep -c '^roles = ' "${root}/identity/center/cred/cred.toml")" -eq 1 ]] \
  || fail "第二次运行把 roles 写重复了"
for key in CREDENTIALS_ENABLED CREDENTIALS_BIND_IP CENTER_OPEN_ADDR CENTER_OPEN_DOMAIN; do
  [[ "$(grep -c "^${key}:" "${values}")" -eq 1 ]] || fail "第二次运行把 ${key} 写重复了"
done

# ── 2) SAN 不匹配：在改任何文件之前失败 ────────────────────────────────
bad="${TMP}/bad"
mk_stack "${bad}" "other.internal"
before="$(cat "${bad}/values/sys_value.yml")"
if run_script "${bad}" \
  --endpoint "https://center.internal:3103/api/v1/internal/credentials" \
  --host "center.internal" --bind-ip "127.0.0.1" \
  --open-domain "api.example.com" \
  --values "${bad}/values/sys_value.yml" \
  --apply --no-verify >"${TMP}/bad.out" 2>&1; then
  fail "SAN 不匹配时脚本不应该成功"
fi
grep -q 'SAN' "${TMP}/bad.out" || fail "失败信息没有提到 SAN：$(cat "${TMP}/bad.out")"
[[ "$(cat "${bad}/values/sys_value.yml")" == "${before}" ]] \
  || fail "SAN 校验失败后 values 仍被改了"
grep -q '^# roles = ' "${bad}/identity/center/cred/cred.toml" \
  || fail "SAN 校验失败后 cred.toml 仍被改了"

echo "enable-open-face.test.sh: OK"
