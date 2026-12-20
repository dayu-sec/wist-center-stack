#!/usr/bin/env bash
# 新生成的站点身份统一为 ECDSA P-384（Control Center CA / 服务器证书）。
#
#   ./dev/tests/p384-identity.test.sh
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STACK_REAL="$(cd "${HERE}/../.." && pwd)"

# 开发态/CI：优先用已构建的 wist-pki CLI；没有则让脚本走 cargo 回落。
_WIST_PKI_REAL="${STACK_REAL}/../../wist/wist-pki"
if [[ -x "${_WIST_PKI_REAL}/target/debug/wist-pki" ]]; then
  export WIST_PKI_BIN="${_WIST_PKI_REAL}/target/debug/wist-pki"
elif [[ -x "${_WIST_PKI_REAL}/target/release/wist-pki" ]]; then
  export WIST_PKI_BIN="${_WIST_PKI_REAL}/target/release/wist-pki"
elif [[ -f "${_WIST_PKI_REAL}/Cargo.toml" ]]; then
  export WIST_PKI_MANIFEST="${_WIST_PKI_REAL}/Cargo.toml"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

cp -R "${STACK_REAL}/scripts" "${TMP}/scripts"
STACK="${TMP}"

pass=0
fail=0
ok() { pass=$((pass + 1)); printf '  ok   %s\n' "$*"; }
no() { fail=$((fail + 1)); printf '  FAIL %s\n' "$*" >&2; }

assert_key_p384() {
  local file="$1"
  if openssl pkey -in "${file}" -text -noout 2>/dev/null | head -n 1 | grep -q '384 bit'; then
    ok "私钥 P-384：${file#"${STACK}/"}"
  else
    no "私钥不是 P-384：${file}"
  fi
}

assert_cert_p384() {
  local file="$1"
  if openssl x509 -in "${file}" -noout -text 2>/dev/null | grep -q 'secp384r1'; then
    ok "证书 P-384：${file#"${STACK}/"}"
  else
    no "证书不是 P-384：${file}"
  fi
}

echo "① gen-center-ca：Control Center CA + 服务器证书"
if (cd "${STACK}" && ./scripts/gen-center-ca.sh identity/center center.example.test >/dev/null 2>&1); then
  ok "gen-center-ca 退出码 0"
else
  no "gen-center-ca 失败"
fi
assert_key_p384 "${STACK}/identity/center/control-center-ca.key"
assert_key_p384 "${STACK}/identity/center/control-center-server.key"
assert_cert_p384 "${STACK}/identity/center/control-center.pem"
assert_cert_p384 "${STACK}/identity/center/control-center-server.crt"

echo "② ensure-center-server-cert：重签叶证书仍用 P-384"
rm -f "${STACK}/identity/center/control-center-server.crt" \
  "${STACK}/identity/center/control-center-server.key" \
  "${STACK}/identity/center/control-center-server.san"
if (cd "${STACK}" && ./scripts/ensure-center-server-cert.sh identity/center center.example.test \
  >/dev/null 2>&1); then
  ok "ensure-center-server-cert 退出码 0"
else
  no "ensure-center-server-cert 失败"
fi
assert_key_p384 "${STACK}/identity/center/control-center-server.key"
assert_cert_p384 "${STACK}/identity/center/control-center-server.crt"

echo
printf '通过 %d，失败 %d\n' "${pass}" "${fail}"
[[ ${fail} -eq 0 ]]
