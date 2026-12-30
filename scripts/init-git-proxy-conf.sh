#!/usr/bin/env bash
# 生成 Git Proxy 的**渲染值** `configs/git-proxy/git-proxy.value.json`
# （localize 里 `gx.tpl` 渲染 `nginx.conf.tpl` 的输入；两份产物都是 600，含 CNB 读凭据）。
#
# 用法：
#   scripts/init-git-proxy-conf.sh [输出目录]      # 默认 configs/git-proxy
#
# 为什么必须落在脚本里，而不是在 operators.gxl 里 printf：
#   与 init-web-conf.sh 同因 —— GXL 字符串不还原 `\"`，而 Debian/Ubuntu 的 /bin/sh 是 dash，
#   `printf` 会把反斜杠原样写进 JSON → 非法 JSON → localize 在 gx.tpl 处中断。
#
# 环境（gops 把合并后的系统变量以**环境变量**注入 localize 流程）：
#   GIT_PROXY_DOMAIN                Git Proxy 对外域名；**留空 = 沿用 API_WGC_DOMAIN**
#   API_WGC_DOMAIN                  网关面域名（上者的默认值）
#   WP_RULES_REPO_URL               上游规则仓库（与 infra 必须同主机）
#   WP_INFRA_REPO_URL               上游配置仓库（自建模式）
#   PLATFORM_INFRA_REPO_URL            上游配置仓库（平台模式，可选；同样进白名单）
#   WP_GIT_BASE_URL                 上游基址；留空 = 从仓库 URL 推导 `scheme://host[:port]`
#   WP_GIT_AUTH_HEADER              鉴权头名（默认 Authorization；Basic 口径）
#   WP_GIT_PUB_USER                 读账号（可被 .wist 的 wp_git_pub_user 覆盖）
#   GIT_PROXY_SHORT_PREFIX          短路径别名要补上的上游目录前缀：留空 = 自动取已配置仓库的
#                                   公共上级目录（`.../<组>/<项目>/wp-*` → `<组>/<项目>`，
#                                   于是 Gateway 侧可以只写 `/wp-infra`）；
#                                   `off` = 不生成别名；也可显式写一个前缀（必须是所有仓库的公共前缀）。
#   GIT_PROXY_REPO_PREFIX           **路径前缀映射**：留空（默认）/ `auto` = 取两个规则仓的
#                                   **公共上级目录**（如 `/dy-sec/jingang-cust/wist`），该前缀下
#                                   任意仓都放行（仍只 info/refs / git-upload-pack / HEAD 三个
#                                   只读端点），且 `/<仓>` 自动补成 `<前缀>/<仓>`。
#                                   部署工程模板、后新增的仓都不用再改代理配置。
#                                   写具体路径 = 用这个前缀；`off` = 只放行两个显式仓库（旧行为）。
#                                   ⚠ 前缀下所有仓都对能连到代理的客户端可读，用
#                                     GIT_PROXY_ALLOW_CIDR / GIT_PROXY_CLIENT_CERT_VERIFY 把门。
#   GIT_PROXY_ALLOW_CIDR            可选来源 IP allowlist（逗号分隔；空 = 不限）
#   GIT_PROXY_CLIENT_CERT_VERIFY   双向证书：off | optional | on（默认 off）
#   密钥 wp_git_pub_token / wp_git_pub_user：来自 `.wist/sec-value.yml`（只读，不生成不补键）
#
# 降级（不阻断 localize，与 init-center.sh「只配一个 repo 就关掉发布」同口径）：
#   · 仓库都没配      → 渲染出「白名单永不命中」的 nginx：进程照常起，但拒绝一切 git 请求；
#   · 只配了部分      → 白名单只收已配置的仓库；
#   · 缺读 token      → 上游鉴权头留注释，私有仓库会返回 401。
#
# 幂等：JSON 内容不变就不碰 mtime。
set -euo pipefail

OUT_DIR="${1:-configs/git-proxy}"
VALUE_JSON="${OUT_DIR}/git-proxy.value.json"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STACK_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SEC_FILE="${STACK_ROOT}/.wist/sec-value.yml"

# 密钥读取统一走 gops（路径/权限/格式校验都在那里）；见 scripts/lib/sec.sh。
# shellcheck source=lib/sec.sh
# shellcheck disable=SC1091
. "${SCRIPT_DIR}/lib/sec.sh"

note() { echo "  $*"; }
warn() { echo "  ⚠ $*" >&2; }

# ── 入参（环境）──
GIT_PROXY_DOMAIN="${GIT_PROXY_DOMAIN:-}"
API_WGC_DOMAIN="${API_WGC_DOMAIN:-}"
SERVER_NAME="${GIT_PROXY_DOMAIN:-${API_WGC_DOMAIN}}"
WP_GIT_BASE_URL="${WP_GIT_BASE_URL:-}"
WP_GIT_AUTH_HEADER="${WP_GIT_AUTH_HEADER:-Authorization}"
WP_GIT_PUB_USER="${WP_GIT_PUB_USER:-}"
GIT_PROXY_SHORT_PREFIX="${GIT_PROXY_SHORT_PREFIX:-}"
GIT_PROXY_REPO_PREFIX="${GIT_PROXY_REPO_PREFIX:-}"
GIT_PROXY_ALLOW_CIDR="${GIT_PROXY_ALLOW_CIDR:-}"
GIT_PROXY_CLIENT_CERT_VERIFY="${GIT_PROXY_CLIENT_CERT_VERIFY:-off}"

if [[ -z "${SERVER_NAME}" ]]; then
  echo "错误：GIT_PROXY_DOMAIN 与 API_WGC_DOMAIN 都为空，无法确定 Git Proxy 的 server_name" >&2
  exit 2
fi

# ── 双 IP 守卫 ──
# 两个 IP 就是既有变量：`CENTER_API_BIND_IP`（主私网 IP）与 `GIT_PROXY_BIND_IP`（第二/辅助私网 IP）。
# 同一 IP:端口只能有一个监听者：两个服务用**相同端口**、且绑定地址重叠（相同，或任一为 0.0.0.0）时，
# `docker compose up` 会在外部连通性阶段报 EADDRINUSE —— 那时看起来像 docker 毛病，离根因很远。
# 这里在 localize 阶段（up 之前）就拦住，并直接给出两种出路。
GIT_PROXY_BIND_IP="${GIT_PROXY_BIND_IP:-0.0.0.0}"
GIT_PROXY_HOST_PORT="${GIT_PROXY_HOST_PORT:-18082}"
CENTER_API_BIND_IP="${CENTER_API_BIND_IP:-0.0.0.0}"
CENTER_API_HOST_PORT="${CENTER_API_HOST_PORT:-3100}"
if [[ "${GIT_PROXY_HOST_PORT}" == "${CENTER_API_HOST_PORT}" ]] && {
  [[ "${GIT_PROXY_BIND_IP}" == "${CENTER_API_BIND_IP}" ]] ||
    [[ "${GIT_PROXY_BIND_IP}" == "0.0.0.0" ]] ||
    [[ "${CENTER_API_BIND_IP}" == "0.0.0.0" ]]
}; then
  cat >&2 <<EOF
错误：Git Proxy 与 Center 的绑定地址冲突（都是 ${GIT_PROXY_HOST_PORT} 端口）。
  GIT_PROXY_BIND_IP=${GIT_PROXY_BIND_IP}  GIT_PROXY_HOST_PORT=${GIT_PROXY_HOST_PORT}
  CENTER_API_BIND_IP=${CENTER_API_BIND_IP}        CENTER_API_HOST_PORT=${CENTER_API_HOST_PORT}
一个 IP 的一个端口只能有一个监听者。二选一：
  · 双 IP（推荐）：给本机加第二个私网 IP，GIT_PROXY_BIND_IP=<第二私网IP>、CENTER_API_BIND_IP=<主私网IP>
    （云上公网 IP 是 NAT：要绑**私网** IP，不能绑 EIP）；或
  · 继续用独立端口：GIT_PROXY_HOST_PORT 保留 18082（网关侧地址就带端口）。
EOF
  exit 1
fi

# 密钥：缺失只降级（该头留注释、私有仓库会 401），不阻断渲染 ——
# 与 init-center.sh 的 fail-fast 不同：中心缺 token 起不来，Git Proxy 缺 token 仍是一台能跑的 nginx，
# 而且只配了一个 repo / 没配 repo 的现场本来就不会用到它。
GIT_PUB_TOKEN=""
GIT_PUB_USER_FROM_SEC=""
if [[ -f "${SEC_FILE}" ]]; then
  GIT_PUB_TOKEN="$(sec_get_optional "${STACK_ROOT}" wp_git_pub_token || true)"
  GIT_PUB_USER_FROM_SEC="$(sec_get_optional "${STACK_ROOT}" wp_git_pub_user || true)"
fi
[[ -n "${GIT_PUB_USER_FROM_SEC}" ]] && WP_GIT_PUB_USER="${GIT_PUB_USER_FROM_SEC}"
if [[ -z "${GIT_PUB_TOKEN}" ]]; then
  warn "未读到 wp_git_pub_token（.wist/sec-value.yml），渲染出的 nginx 不带上游鉴权头 —— 私有仓库会返回 401"
fi

mkdir -p "${OUT_DIR}"

tmp="$(mktemp "${OUT_DIR}/.git-proxy.value.XXXXXX")"
python3 - "${tmp}" "${SERVER_NAME}" "${WP_GIT_BASE_URL}" "${WP_GIT_AUTH_HEADER}" \
  "${WP_GIT_PUB_USER}" "${GIT_PUB_TOKEN}" \
  "${WP_RULES_REPO_URL:-}" "${WP_INFRA_REPO_URL:-}" "${PLATFORM_INFRA_REPO_URL:-}" \
  "${GIT_PROXY_SHORT_PREFIX}" \
  "${GIT_PROXY_ALLOW_CIDR}" "${GIT_PROXY_CLIENT_CERT_VERIFY}" \
  "${GIT_PROXY_REPO_PREFIX}" \
  "${GATEWAY_PRJ_TPL_REPO:-}" "${GIT_PROXY_HOST_PORT}" <<'PY'
import base64
import json
import re
import sys
from urllib.parse import urlparse

(
    path,
    server_name,
    git_base,
    header_name,
    git_user,
    git_token,
    models_url,
    infra_url,
    platform_infra_url,
    short_prefix,
    allow_cidr,
    client_cert_mode,
    repo_prefix,
    tpl_repo,
    proxy_port,
) = sys.argv[1:16]

# 从未命中的占位路径：所有仓库都没配时用它，保证 nginx 语法合法且拒绝一切请求。
DISABLED_PATH = "/__git_proxy_disabled__"
# 短路径别名未启用时用另一条永不命中的占位（与上者同口径）。
DISABLED_ALIAS_REGEX = re.escape(DISABLED_PATH)
DISABLED_ALIAS_REWRITE = "^/(.*)$ " + DISABLED_PATH + "/$1 last;"
# 路径类渲染值只允许这些字符：它们会进 nginx 的 rewrite / 注释，不能带空白、引号或 `;`。
PATH_SAFE = re.compile(r"^/[A-Za-z0-9._~/-]*$")


def repo_paths(parsed):
    """同一个仓库的两种路径：带 .git 与不带 .git。

    Git 客户端按配置的 URL 原样请求；发布侧与网关侧可能写任一种，白名单必须都收。
    """
    base = parsed.path.rstrip("/")
    if base.endswith(".git"):
        base = base[:-4]
    return [base + ".git", base]


def common_dir_prefix(paths):
    """多个仓库路径的**公共上级目录**（不会含仓库名本身）。

    仓库不同名，所以公共段到这里就会停；只有一个仓库时无「公共目录」可言。
    """
    if len(paths) < 2:
        return ""
    segments = [p.strip("/").split("/") for p in paths]
    common = []
    for parts in zip(*segments):
        if len(set(parts)) != 1:
            break
        common.append(parts[0])
    return "/" + "/".join(common) if common else ""


configured = []
for label, url in (
    ("WP_RULES_REPO_URL", models_url),
    ("WP_INFRA_REPO_URL", infra_url),
    ("PLATFORM_INFRA_REPO_URL", platform_infra_url),
):
    if not url:
        continue
    parsed = urlparse(url)
    if not parsed.hostname:
        raise SystemExit(f"{label} 不合法：{url!r}")
    configured.append((label, parsed))

all_paths = []
alias_paths = []
effective_prefix = ""

if not configured:
    # 没配仓库：保留一台「拒一切」的 nginx（不阻断 localize —— 中心单独部署是合法形态，
    # 且产品默认值本来就是空）。这里必须说一句，否则现场只会看到网关拉不到规则。
    print(
        "  ⚠ 未配置 WP_RULES_REPO_URL / WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL："
        "Git Proxy 白名单为空，将拒绝一切 git 请求（网关 project_remote 拉不到规则）",
        file=sys.stderr,
    )
    # 上游写成回环回退地址：nginx 在**加载时**就会解析 upstream 主机名，
    # 用不可解析的域名会让 `nginx -t` 直接 emerg；这些 location 永不命中，所以不会真的连上去。
    repo_regex = re.escape(DISABLED_PATH)
    models_path = infra_path = ""
    git_host = "127.0.0.1"
    git_authority = "127.0.0.1:1"
    short_regex = DISABLED_ALIAS_REGEX
    short_rewrite = DISABLED_ALIAS_REWRITE
    short_note = "短路径别名未启用（未配置仓库）"
else:
    # 基址留空时从第一个仓库 URL 推导（与旧 init-station.sh 同口径）。
    base = urlparse(git_base) if git_base else configured[0][1]
    if not base.hostname:
        raise SystemExit(f"WP_GIT_BASE_URL 不合法：{git_base!r}")
    host_names = {p.hostname for _, p in configured} | {base.hostname}
    if len(host_names) > 1:
        raise SystemExit("已配置仓库与 WP_GIT_BASE_URL 必须同主机（Git Proxy 只反代一个上游）")
    git_host = base.hostname
    git_authority = git_host if not base.port else f"{git_host}:{base.port}"

    all_paths = []
    for _, parsed in configured:
        all_paths.extend(repo_paths(parsed))
    repo_regex = "(?:" + "|".join(re.escape(p) for p in all_paths) + ")"
    models_path = next(
        (repo_paths(p)[0] for label, p in configured if label == "WP_RULES_REPO_URL"), ""
    )
    infra_path = next(
        (
            repo_paths(p)[0]
            for label, p in configured
            if label in ("WP_INFRA_REPO_URL", "PLATFORM_INFRA_REPO_URL")
        ),
        "",
    )

    # ── 短路径别名：客户端可以只写 `/wp-infra`，代理把上游公共上级目录补回去。──
    # 只对**已配置的仓库**生成；命中后 `rewrite ... last` 回到上面的全路径白名单，
    # 所以鉴权 / 端点限制 / 限流 / 上游凭据只有一份 —— 别名不是第二条通路（仍不是通用反代）。
    short_regex = DISABLED_ALIAS_REGEX
    short_rewrite = DISABLED_ALIAS_REWRITE
    short_note = "短路径别名未启用"
    base_paths = [repo_paths(p)[1] for _, p in configured]  # 不带 .git 的仓库路径
    raw_prefix = short_prefix.strip()
    if raw_prefix.lower() in ("off", "none", "disable"):
        short_note = "短路径别名已关闭（GIT_PROXY_SHORT_PREFIX=off）"
    else:
        prefix = raw_prefix or common_dir_prefix(base_paths)
        if prefix and not prefix.startswith("/"):
            prefix = "/" + prefix
        prefix = prefix.rstrip("/")
        if not prefix:
            if len(configured) == 1:
                short_note = (
                    "短路径别名未启用（只配了一个仓库；设 GIT_PROXY_SHORT_PREFIX 可显式开启）"
                )
            else:
                short_note = (
                    "短路径别名未启用（已配置仓库没有公共上级目录；可设 GIT_PROXY_SHORT_PREFIX）"
                )
        elif not PATH_SAFE.fullmatch(prefix):
            print(
                f"  ⚠ GIT_PROXY_SHORT_PREFIX 含不安全字符，短路径别名已关闭：{prefix!r}",
                file=sys.stderr,
            )
            short_note = "短路径别名已关闭（前缀含不安全字符）"
        elif not all(p.startswith(prefix + "/") for p in base_paths):
            print(
                f"  ⚠ GIT_PROXY_SHORT_PREFIX={prefix!r} 不是所有仓库的公共前缀，短路径别名已关闭",
                file=sys.stderr,
            )
            short_note = "短路径别名已关闭（前缀不是所有已配置仓库的公共前缀）"
        else:
            aliases = [p[len(prefix):] for p in base_paths]
            if (
                any(not PATH_SAFE.fullmatch(a) or a == "/" for a in aliases)
                or len(set(aliases)) != len(aliases)
            ):
                print(
                    "  ⚠ 短路径别名会重复或为空，已关闭（仓库同名 / 路径互相包含？）",
                    file=sys.stderr,
                )
                short_note = "短路径别名已关闭（别名重复或为空）"
            else:
                alias_paths = []
                for alias in aliases:
                    alias_paths.extend([alias + ".git", alias])
                short_regex = "(?:" + "|".join(re.escape(p) for p in alias_paths) + ")"
                short_rewrite = "^/(.*)$ " + prefix + "/$1 last;"
                short_note = (
                    "短路径别名（补上前缀 " + prefix + "）：" + "、".join(aliases)
                )
                print("  · " + short_note)

if configured:
    labels = {label for label, _ in configured}
    if "WP_RULES_REPO_URL" not in labels:
        print(
            "  ⚠ 未配置 WP_RULES_REPO_URL：白名单没有规则仓，Gateway 拉不到 models",
            file=sys.stderr,
        )
    if not ({"WP_INFRA_REPO_URL", "PLATFORM_INFRA_REPO_URL"} & labels):
        print(
            "  ⚠ 未配置 WP_INFRA_REPO_URL / PLATFORM_INFRA_REPO_URL：白名单没有 infra 仓，"
            "Gateway 拉不到配置",
            file=sys.stderr,
        )

# ── 路径前缀映射（GIT_PROXY_REPO_PREFIX）──
# 配了它：前缀下**任意仓**都放行（仍只 info/refs / git-upload-pack / HEAD 三个只读端点），
# `/<仓>` 自动补成 `<前缀>/<仓>`。规则仓 / 基建仓 / 部署工程模板同在一个组时最省事，
# 新增仓不用再动代理配置。代价：该前缀下**所有**仓都对「能连到代理的客户端」可读 ——
# 仍由 GIT_PROXY_ALLOW_CIDR 与 GIT_PROXY_CLIENT_CERT_VERIFY 把门。
raw_repo_prefix = repo_prefix.strip()
keyword = raw_repo_prefix.lower()
# 默认（留空 / auto）= 用已配置仓库的**公共上级目录**（与短别名同一口径）。
# 为什么不写死一个客户路径：产品默认连 WP_RULES_REPO_URL 都是空的，把 `/dy-sec/...` 烘进默认值
# 等于把一个客户的组结构写成产品行为。为什么不能默认关：模板仓、新增仓都得现场再配一次，
# 而升级本身不会打开它（2026-11-05 现场就是这样：升级成功但 git clone 仍 404）。
# 要恢复到「只放行显式仓库」：GIT_PROXY_REPO_PREFIX=off。
auto_mode = keyword in ("", "auto")
auto_prefix = common_dir_prefix([repo_paths(p)[1] for _, p in configured]) if configured else ""
if keyword in ("off", "none", "disable"):
    prefix_mode = False
elif auto_mode:
    prefix_mode = bool(auto_prefix)
    raw_repo_prefix = auto_prefix
else:
    prefix_mode = True
if prefix_mode and not configured:
    print(
        "  ⚠ GIT_PROXY_REPO_PREFIX 需要至少配一个仓库（用于推导上游主机），已忽略",
        file=sys.stderr,
    )
    prefix_mode = False
if prefix_mode:
    pref = raw_repo_prefix if raw_repo_prefix.startswith("/") else "/" + raw_repo_prefix
    pref = pref.rstrip("/")
    if pref == "" or not PATH_SAFE.fullmatch(pref) or pref == "/":
        print(
            f"  ⚠ GIT_PROXY_REPO_PREFIX 不合法，已关闭前缀映射：{raw_repo_prefix!r}",
            file=sys.stderr,
        )
    else:
        # 前缀下的仓与目录一律允许（不含空白/引号/分号）；端点限制仍在模板的 location 上。
        effective_prefix = pref
        repo_regex = re.escape(pref) + "/[A-Za-z0-9._~/-]+"
        short_regex = "/[A-Za-z0-9._~/-]+"
        short_rewrite = "^/(.*)$ " + pref + "/$1 last;"
        short_note = (
            ("前缀映射（默认：已配置规则/基建仓的公共上级目录）" if auto_mode else "前缀映射")
            + "：/<仓> → "
            + pref
            + "/<仓> —— 该前缀下所有仓可读，要收窄设 GIT_PROXY_REPO_PREFIX=off"
        )
        print("  · " + short_note)
        outside = [
            repo_paths(parsed)[1]
            for _, parsed in configured
            if not repo_paths(parsed)[1].startswith(pref + "/")
        ]
        if outside:
            print(
                "  ⚠ 这些仓库不在前缀下，将不再可读：" + "、".join(outside),
                file=sys.stderr,
            )

# ── 上游鉴权头 ──
if not re.fullmatch(r"[A-Za-z0-9-]{1,64}", header_name):
    raise SystemExit(f"WP_GIT_AUTH_HEADER 不合法：{header_name!r}")

auth_lines = ["            # 读 token 未配置：私有仓库会返回 401"]
if git_token and configured:
    if header_name.lower() == "authorization":
        value = "Basic " + base64.b64encode(f"{git_user}:{git_token}".encode()).decode()
    else:
        value = git_token
    if any(ch in value for ch in ('"', "\\", "\n", "\r")):
        raise SystemExit("Git 读 token 含非法字符（引号/反斜杠/换行）")
    auth_lines = [f'            proxy_set_header {header_name} "{value}";']
auth_line = "\n".join(auth_lines)

# ── 来源 IP allowlist ──
allow_lines = []
for item in allow_cidr.split(","):
    cidr = item.strip()
    if not cidr:
        continue
    if not re.fullmatch(r"[0-9A-Fa-f:./]+", cidr):
        raise SystemExit(f"GIT_PROXY_ALLOW_CIDR 项不合法：{cidr!r}")
    allow_lines.append(f"        allow {cidr};")
if allow_lines:
    allow_lines.append("        deny all;")
allow_block = "\n".join(allow_lines) or (
    "        # GIT_PROXY_ALLOW_CIDR 为空：不限制来源 IP"
    "（客户端认证见 GIT_PROXY_CLIENT_CERT_VERIFY）"
)

# ── 双向证书（mTLS）──
mode = client_cert_mode.strip().lower() or "off"
if mode not in ("off", "optional", "on"):
    raise SystemExit(
        f"GIT_PROXY_CLIENT_CERT_VERIFY 只接受 off | optional | on，收到：{client_cert_mode!r}"
    )
if mode == "off":
    client_ca_block = "\n".join([
        "        # off：只验服务端证书（与旧行为一致）。灰度先设 optional 观测一轮日志里的",
        "        # `verify=SUCCESS` 覆盖率，再切 on（客户端必须持 CA-G 签发的证书）。",
    ])
else:
    client_ca_block = "\n".join([
        f"        # mode={mode}：客户端必须持 CA-G（identity/center/gateway-client-ca.pem）签发的证书；",
        "        # 与中心网关面 :3100 是**同一套** per-gateway 身份（URI SAN = gateway_id）。",
        "        ssl_client_certificate /certs/gateway-client-ca.pem;",
        f"        ssl_verify_client {mode};",
        "        ssl_verify_depth 2;",
    ])

# ── 自检：中心下发的模板仓地址，本代理到底能不能提供 ──
# 中心把它渲染进 `install-all` 脚本，网关机据此 `git clone`；指到本代理却不在白名单里
# 就是必挂（404），而且现场要等到装网关时才看得见 —— 这里在 localize 阶段直接失败。
raw_tpl = tpl_repo.strip()
if raw_tpl:
    parsed_tpl = urlparse(raw_tpl)
    tpl_port = (
        parsed_tpl.port
        if parsed_tpl.port is not None
        else (443 if parsed_tpl.scheme == "https" else 80)
    )
    if parsed_tpl.hostname == server_name and str(tpl_port) == str(proxy_port):
        tpl_path = (parsed_tpl.path or "/").rstrip("/") or "/"
        forms = {tpl_path}
        if tpl_path.endswith(".git"):
            forms.add(tpl_path[: -len(".git")])
        else:
            forms.add(tpl_path + ".git")
        if effective_prefix:
            # 前缀模式下两种写法都合法：完整路径（已带前缀）或短路径（别名会补前缀）。
            # 不能一律算覆盖：`/wist/gateway-tx.git` 配上 `…/wist` 前缀会拼成 `…/wist/wist/…`，
            # 这正是 2026-11-05 现场那个 404（多了层 `wist/`）—— 用「首段 == 前缀末段」识别。
            if any(
                form == effective_prefix or form.startswith(effective_prefix + "/")
                for form in forms
            ):
                print("  · 模板仓走本代理（完整路径）：" + raw_tpl)
            else:
                first_seg = tpl_path.lstrip("/").split("/", 1)[0]
                if first_seg.endswith(".git"):
                    first_seg = first_seg[: -len(".git")]
                prefix_tail = effective_prefix.rsplit("/", 1)[-1]
                if first_seg == prefix_tail:
                    raise SystemExit(
                        "错误：GATEWAY_PRJ_TPL_REPO 看起来多写了一层前缀 —— "
                        "代理会再补一次，拼出不存在的仓：\n"
                        f"  GATEWAY_PRJ_TPL_REPO = {raw_tpl}\n"
                        f"  前缀（GIT_PROXY_REPO_PREFIX）= {effective_prefix}\n"
                        f"  实际会拉：{effective_prefix + tpl_path}\n"
                        "改成短路径即可，例如 https://<wp-git>/gateway-tx.git"
                    )
                print(
                    "  · 模板仓走本代理（短路径）："
                    + raw_tpl
                    + " → "
                    + effective_prefix
                    + tpl_path
                )
        else:
            covered = bool(forms & set(all_paths)) or bool(forms & set(alias_paths))
            if not covered:
                covered_hint = "、".join(sorted(set(all_paths) | set(alias_paths)))
                raise SystemExit(
                    "错误：中心下发的模板仓地址指向本 Git Proxy，但白名单不覆盖它 —— "
                    "网关机 `git clone` 必然 404：\n"
                    f"  GATEWAY_PRJ_TPL_REPO = {raw_tpl}\n"
                    f"  Git Proxy 只提供：{covered_hint}\n"
                    "两种改法：\n"
                    "  · 给 GIT_PROXY_REPO_PREFIX 开前缀映射（默认自动 = 已配置规则/基建仓的公共上级目录）；\n"
                    "  · 或把 GATEWAY_PRJ_TPL_REPO 改成白名单里的完整路径。"
                )
            print("  · 模板仓走本代理（白名单内）：" + raw_tpl)

values = {
    "git_proxy_server_name": server_name,
    "git_host": git_host,
    "git_authority": git_authority,
    "git_auth_header_line": auth_line,
    "git_proxy_allow": allow_block,
    "git_proxy_repo_regex": repo_regex,
    "git_proxy_models_path": models_path,
    "git_proxy_infra_path": infra_path,
    "git_proxy_short_regex": short_regex,
    "git_proxy_short_rewrite": short_rewrite,
    "git_proxy_short_note": short_note,
    "git_proxy_client_ca": client_ca_block,
    "git_proxy_client_mode": mode,
}
with open(path, "w", encoding="utf-8") as handle:
    json.dump(values, handle, ensure_ascii=False, indent=2)
    handle.write("\n")
PY

# 含上游读凭据，不能对其他用户可读。
chmod 600 "${tmp}"

if [[ -f "${VALUE_JSON}" ]] && cmp -s "${tmp}" "${VALUE_JSON}"; then
  rm -f "${tmp}"
  note "渲染值与当前一致（server_name=${SERVER_NAME}，client_verify=${GIT_PROXY_CLIENT_CERT_VERIFY}），跳过：${VALUE_JSON}"
else
  mv -f "${tmp}" "${VALUE_JSON}"
  note "已写渲染值：${VALUE_JSON}（server_name=${SERVER_NAME}，client_verify=${GIT_PROXY_CLIENT_CERT_VERIFY}）"
fi
