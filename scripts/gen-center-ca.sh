#!/usr/bin/env bash
# 生成 WistCenter 控制面 CA 与服务器证书（P-384；密钥/证书生成固化在 `wist-pki`）。
#
# 用法：scripts/gen-center-ca.sh [输出目录] [服务端主机名] [附加 SAN]
# 环境：CA_CN / DAYS / SERVER_DAYS / FORCE=1（显式轮换 CA，会换掉信任根）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "${SCRIPT_DIR}/lib/wist-pki.sh"

OUT_DIR="${1:-identity/center}"
SERVER_CN="${2:-center.warpinsight.example}"
EXTRA_SANS="${3:-}"
CA_CN="${CA_CN:-WarpInsight Control Center CA}"
DAYS="${DAYS:-3650}"
SERVER_DAYS="${SERVER_DAYS:-397}"

mkdir -p "${OUT_DIR}"
DISPLAY_DIR="$(cd "${OUT_DIR}" && pwd)"

if [[ "${FORCE:-0}" == "1" ]]; then
  rm -f "${OUT_DIR}/control-center-ca.key" "${OUT_DIR}/control-center.pem"
fi

wist_pki ca ensure --cert "${OUT_DIR}/control-center.pem" --key "${OUT_DIR}/control-center-ca.key" \
  --cn "${CA_CN}" --days "${DAYS}" --if-exists error

san="${SERVER_CN}"
if [[ -n "${EXTRA_SANS}" ]]; then san="${san},${EXTRA_SANS}"; fi
wist_pki leaf ensure --cert "${OUT_DIR}/control-center-server.crt" \
  --key "${OUT_DIR}/control-center-server.key" \
  --cn "${SERVER_CN}" --san "${san}" --days "${SERVER_DAYS}" --eku serverAuth \
  --ca-cert "${OUT_DIR}/control-center.pem" --ca-key "${OUT_DIR}/control-center-ca.key" \
  --refresh san

echo
echo "生成完成："
echo "  信任根（分发给所有 Gateway，作为 control_center.trust_bundle）: ${DISPLAY_DIR}/control-center.pem"
echo "  中心 TLS 服务器证书 / 私钥: ${DISPLAY_DIR}/control-center-server.{crt,key}"
