#!/usr/bin/env bash
# `wist-pki` CLI 解析：预编译件（bin/<triple>）→ PATH → 开发态 cargo；脚本只做薄壳。
# shellcheck shell=bash

_WIST_STACK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

wist_pki() {
  local bin="${WIST_PKI_BIN:-}"
  local triple candidate
  if [[ -z "${bin}" ]]; then
    case "$(uname -s)-$(uname -m)" in
      Linux-aarch64 | Linux-arm64) triple="aarch64-unknown-linux-musl" ;;
      Linux-x86_64 | Linux-amd64) triple="x86_64-unknown-linux-musl" ;;
      Darwin-arm64) triple="aarch64-apple-darwin" ;;
      *) triple="" ;;
    esac
    if [[ -n "${triple}" ]]; then
      candidate="${_WIST_STACK_ROOT}/bin/${triple}/wist-pki"
      [[ -x "${candidate}" ]] && bin="${candidate}"
    fi
  fi
  if [[ -z "${bin}" ]] && command -v wist-pki >/dev/null 2>&1; then
    bin="$(command -v wist-pki)"
  fi
  if [[ -n "${bin}" ]]; then
    "${bin}" "$@"
    return $?
  fi
  local manifest="${WIST_PKI_MANIFEST:-}"
  if [[ -z "${manifest}" ]]; then
    local p
    for p in \
      "${_WIST_STACK_ROOT}/../../wist/wist-pki/Cargo.toml" \
      "${_WIST_STACK_ROOT}/../wist/wist-pki/Cargo.toml" \
      "${_WIST_STACK_ROOT}/wist/wist-pki/Cargo.toml"; do
      if [[ -f "${p}" ]]; then
        manifest="${p}"
        break
      fi
    done
  fi
  if [[ -n "${manifest}" && -f "${manifest}" ]] && command -v cargo >/dev/null 2>&1; then
    cargo run --quiet --offline --manifest-path "${manifest}" -- "$@"
    return $?
  fi
  echo "错误：找不到 wist-pki CLI（设置 WIST_PKI_BIN，或放置 bin/<triple>/wist-pki）" >&2
  return 1
}
