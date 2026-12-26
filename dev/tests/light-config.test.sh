#!/usr/bin/env bash
# 中心灯塔配置（`[light]`）的栈侧回归：vars/merged/tpl 一致 + init-center 参数校验。
#
#   dev/tests/light-config.test.sh
#
# 钉住的行为：
#   1. `sys/setting/vars.yml` 里的 LIGHT_* 已同步到 `sys/merged_vars.yml`；
#   2. 模板只在 `light_enabled` 时渲染 `[light]`，且带 `internet_gateways`；
#   3. `init-center.sh` 非法参数在早段明确拒绝（不进入证书生成 / 密钥校验）。
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

pass=0
fail=0
ok() { pass=$((pass + 1)); printf '  ok   %s\n' "$*"; }
no() { fail=$((fail + 1)); printf '  FAIL %s\n' "$*" >&2; }

echo "① vars.yml 的 LIGHT_* 已并入 merged_vars.yml 且值一致"
awk '
  /^[[:space:]]*- name: / { key = $3; next }
  /^[[:space:]]+value:/ {
    line = $0
    sub(/^[[:space:]]+value:[[:space:]]*/, "", line)
    gsub(/^["'"'"']/, "", line)
    gsub(/["'"'"']$/, "", line)
    if (key != "") print key "=" line
    key = ""
  }
' "${REPO}/sys/setting/vars.yml" | grep -E '^LIGHT_' | sort >"${TMP}/vars.txt"
awk '
  /^- name: / { key = $3; next }
  /^  value:/ {
    line = $0
    sub(/^  value:[[:space:]]*/, "", line)
    gsub(/^["'"'"']/, "", line)
    gsub(/["'"'"']$/, "", line)
    if (key != "") print key "=" line
    key = ""
  }
' "${REPO}/sys/merged_vars.yml" | grep -E '^LIGHT_' | sort >"${TMP}/merged.txt"
if diff -q "${TMP}/vars.txt" "${TMP}/merged.txt" >/dev/null; then
  ok "LIGHT_* 变量一致（$(wc -l <"${TMP}/vars.txt" | tr -d ' ') 个）"
else
  no "vars.yml 与 merged_vars.yml 不一致："
  diff "${TMP}/vars.txt" "${TMP}/merged.txt" | sed 's/^/       /' >&2
fi
grep -q '^LIGHT_INTERNET_GATEWAYS=' "${TMP}/vars.txt" || no "vars.yml 缺 LIGHT_INTERNET_GATEWAYS"
ok "含 LIGHT_INTERNET_GATEWAYS"

echo "② 模板：light_enabled 条件块 + internet_gateways"
tpl="${REPO}/sys/configs/center/wist-center.toml.tpl"
grep -q '{{#if light_enabled}}' "${tpl}" || no "模板缺 light_enabled 条件块"
grep -q 'internet_gateways = "{{light_internet_gateways}}"' "${tpl}" \
  || no "模板缺 internet_gateways 渲染行"
grep -q 'max_targets = {{light_max_targets}}' "${tpl}" || no "模板缺 max_targets"
ok "模板形状正确"

echo "③ init-center 早段参数校验"
mk_stack() {
  local root="$1"
  mkdir -p "${root}/scripts/lib" "${root}/sys"
  cp "${REPO}/scripts/init-center.sh" "${root}/scripts/init-center.sh"
  cp "${REPO}/scripts/lib/"*.sh "${root}/scripts/lib/"
  chmod +x "${root}/scripts/init-center.sh"
}
run_init() { # run_init <root> VAR=VAL...
  local root="$1"
  shift
  (
    cd "${root}" || exit 1
    export WEB_WGC_DOMAIN="center.example.com"
    for kv in "$@"; do
      export "${kv%%=*}=${kv#*=}"
    done
    CENTER_IDENTITY_DIR="${root}/identity/center" \
      "${root}/scripts/init-center.sh" "${root}/configs/center" center.example.com
  ) >"${TMP}/init.log" 2>&1
}

for bad in \
  "LIGHT_ENABLED=maybe" \
  "LIGHT_TASK_TTL_SECONDS=0" \
  "LIGHT_TASK_TTL_SECONDS=901" \
  "LIGHT_MAX_TARGETS=0" \
  "LIGHT_MAX_TARGETS=65" \
  "LIGHT_ENVIRONMENT_ID=" \
  "LIGHT_INTERNET_GATEWAYS=gw-a,bad\"id"; do
  root="${TMP}/bad-$RANDOM-$RANDOM"
  mk_stack "${root}"
  if run_init "${root}" "${bad}"; then
    no "${bad} 应该被拒绝"
  else
    ok "${bad} 被拒绝"
  fi
done

printf '\n通过 %d，失败 %d\n' "${pass}" "${fail}"
[[ ${fail} -eq 0 ]]
