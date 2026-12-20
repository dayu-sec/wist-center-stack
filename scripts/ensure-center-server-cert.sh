#!/usr/bin/env bash
# 确保「控制中心服务器证书」存在且 SAN 覆盖对外域名（+ 附加 SAN + localhost/127.0.0.1）。
# 用已有站点 CA 重签叶证书（不换 CA；幂等；新生成/重签统一 P-384）。
#
# 用法：scripts/ensure-center-server-cert.sh [身份目录] [对外域名] [附加 SAN（逗号分隔）]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "${SCRIPT_DIR}/lib/wist-pki.sh"

DIR="${1:-identity/center}"
DOMAIN="${2:-}"
EXTRA="${3:-}"
DAYS="${DAYS:-397}"
if [[ -z "${DOMAIN}" ]]; then
  echo "用法: $0 <身份目录> <对外域名> [附加 SAN]" >&2
  exit 2
fi
CA_CRT="${DIR}/control-center.pem"
CA_KEY="${DIR}/control-center-ca.key"
if [[ ! -f "${CA_CRT}" || ! -f "${CA_KEY}" ]]; then
  echo "缺站点 CA：${CA_CRT} / ${CA_KEY}（先跑 scripts/gen-center-ca.sh）" >&2
  exit 1
fi

san="${DOMAIN}"
if [[ -n "${EXTRA}" ]]; then san="${san},${EXTRA}"; fi
san="${san},localhost,127.0.0.1"

wist_pki leaf ensure --cert "${DIR}/control-center-server.crt" \
  --key "${DIR}/control-center-server.key" \
  --cn "${DOMAIN}" --san "${san}" --days "${DAYS}" --eku serverAuth \
  --ca-cert "${CA_CRT}" --ca-key "${CA_KEY}" --refresh san \
  --san-stamp "${DIR}/control-center-server.san"
