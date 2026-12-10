#!/usr/bin/env bash
# 准备中心的**现场态值**（`identity/center/.env`）。
#
# 现场态**声明**（`identity/center/wist-center-pub.toml`）**不在这里** —— 它只写 `${VAR}` 引用、
# 不含现场值，由 `sys/workflows/operators.gxl` 用 **tpl** 机制渲染
# （`sys/configs/center/wist-center-pub.toml.tpl` → `identity/center/wist-center-pub.toml`），
# 与其它交付物同一套渲染；重渲动不到现场（值不在这里）。
#
# 本脚本只做一件事：把 `CENTER_PUBLIC_URL`（= `https://<API_WGC_DOMAIN>:<CENTER_API_HOST_PORT>`，
# 端口为 443 时省略）按缺（**键不存在或值为空**）写进 `.env`，**非空一律保留**（现场改过 / 迁移搬来的）。
#
# 为什么值与声明分开（docker-compose 口径）：声明里只出现 `${VAR}`，真值在 `.env` ——
#   声明可随版本覆盖（重渲），`.env` 是现场唯一写者。中心加载时用「进程环境 > 同目录 `.env`」
#   插值；变量名必须与声明 tpl 里的 `${VAR}` 一一对应。
#
# 落点为什么在 `identity/`：它随 `sys-prj.yml: contract` 自动获得「不进包 / 不重渲 / 必进备份」。
#
# 用法：
#   scripts/init-center-pub.sh [现场态目录]     # 默认 identity/center（可用 CENTER_IDENTITY_DIR 覆盖）
#
# 读合并后的系统变量（gops 以环境变量注入本子进程；见 sys/setting/vars.yml）：
#   WEB_WGC_DOMAIN   管理面 / Web 域名
#   API_WGC_DOMAIN 网关面域名（留空 = api.<WEB_WGC_DOMAIN>）；public_url 用它
#   CENTER_API_HOST_PORT     中心后端**宿主**端口（默认 3100）→ `CENTER_PUBLIC_URL = https://<域>:<CENTER_API_HOST_PORT>`
#   端口必须带上：网关按 public_url **直连**中心后端（mTLS；见 docker-compose「网关直连 3100」）；
#   443 那个口是 web 前端（终止 TLS、不透传客户端证书）。端口为 443 时省略。
#
# 开放面同样按域名生成（不需要现场手写 URL）：
#   CENTER_OPEN_ADDR      容器内监听地址；空 = 不开面（listen 不启，但**可以**先声明对外地址）
#   CENTER_OPEN_DOMAIN    开放面域名；**填了就生成对外地址**（不开面也有 —— 发文档/控制台示例要用）；
#                         留空 = 没声明；只有开了面才沿用网关面域名
#   CENTER_OPEN_HOST_PORT 宿主端口（默认 3104）→ `CENTER_OPEN_PUBLIC_URL = https://<域>:<端口>`
#   CENTER_OPEN_PUBLIC_URL  显式覆盖；非空时以它为准（NAT / 负载均衡）
#
# 幂等：内容没变就不碰文件（不改 mtime）⇒ **可以每次 localize 都跑**。
set -euo pipefail

DIR="${1:-${CENTER_IDENTITY_DIR:-identity/center}}"
ENV_FILE="${DIR}/.env"

# public_url 指向**网关面域名**（网关按它直连中心 3100），不是 Web 域名。
# 留空 = 派生 `api.<WEB_WGC_DOMAIN>`（与 init-center.sh 的 SAN 派生规则一致）。
PUBLIC_API_URL_DOMAIN="${API_WGC_DOMAIN:-api.${WEB_WGC_DOMAIN:-}}"

# 开放面：域名留空且没开面 = 不生成对外地址；
# 显式给了 `CENTER_OPEN_DOMAIN` = 生成地址（开不开面都生成，见下面的派生逻辑）。
OPEN_DOMAIN="${CENTER_OPEN_DOMAIN:-${PUBLIC_API_URL_DOMAIN}}"

command -v python3 >/dev/null 2>&1 || { echo "缺少 python3，无法生成现场态值" >&2; exit 1; }
mkdir -p "${DIR}"

# 值：`CENTER_PUBLIC_URL` 按缺补齐（键不存在或值为空才写，非空一律保留）；
#     `CENTER_OPEN_PUBLIC_URL` 是**纯派生值**，每次按变量重算覆盖：
#     声明了 `CENTER_OPEN_DOMAIN` / `CENTER_OPEN_PUBLIC_URL` 就写入（开不开面都写），否则清空。
python3 - "${ENV_FILE}" "${PUBLIC_API_URL_DOMAIN}" "${CENTER_API_HOST_PORT:-3100}" \
  "${CENTER_OPEN_ADDR:-}" "${OPEN_DOMAIN}" "${CENTER_OPEN_HOST_PORT:-3104}" \
  "${CENTER_OPEN_PUBLIC_URL:-}" "${CENTER_OPEN_DOMAIN:-}" <<'PY'
import os, sys, tempfile

target, domain, port, open_addr, open_domain, open_port, open_url_override, open_domain_explicit = (
    sys.argv[1:9]
)


def http_url(host, host_port):
    if not host:
        return ""
    if not host_port or host_port == "443":
        return f"https://{host}"
    return f"https://{host}:{host_port}"


url = http_url(domain, port)
# 开放面：显式覆盖优先；**显式声明了域名**就生成（与开不开面无关）；
# 都没给时沿用旧行为 —— 开面才用网关面域名派生。
# 为什么解耦：地址是给「页面示例 / 给第三方的文档」看的，面什么时候开是另一件事；
# 原先两者同生同死，导致面还没开时控制台只能显示占位符。
if open_url_override:
    open_url = open_url_override
elif open_domain_explicit:
    open_url = http_url(open_domain, open_port)
else:
    open_url = http_url(open_domain, open_port) if open_addr else ""

HEADER = "\n".join(
    [
        "# wist-center 现场态**值** —— 与同目录 wist-center-pub.toml 里的 ${VAR} 一一对应。",
        "# 由 scripts/init-center-pub.sh 生成：CENTER_PUBLIC_URL 按缺写入（非空一律保留），",
        "# CENTER_OPEN_PUBLIC_URL 每次按 CENTER_OPEN_* 变量重算（未声明域名则清空）。",
    ]
)
FILL = [("CENTER_PUBLIC_URL", url)]
SYNC = [("CENTER_OPEN_PUBLIC_URL", open_url)]


def unquote(value):
    if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
        return value[1:-1]
    return value


def parse(text):
    """现有 `KEY=VALUE` → {键: 值}（注释/空行跳过；去可选引号）。"""
    found = {}
    for raw in text.splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, _, value = line.partition("=")
        found[key.strip()] = unquote(value.strip())
    return found


def index_of(lines, key):
    for idx, raw in enumerate(lines):
        head, sep, _ = raw.partition("=")
        if sep and head.strip() == key:
            return idx
    return None


if os.path.exists(target):
    original = open(target, encoding="utf-8").read()
    existing = parse(original)
    lines = original.splitlines()
    # ① 先把头注释换成当前脚本的说法（老文件里的旧描述不要留着误导人）；
    #    必须在改值**之前**做，否则归一化会把 FILL / SYNC 的结果覆盖掉。
    if lines and lines[0].startswith("# wist-center 现场态"):
        idx = 0
        while idx < len(lines) and lines[idx].startswith("#"):
            idx += 1
        while idx < len(lines) and lines[idx].strip() == "":
            idx += 1
        lines = HEADER.splitlines() + [""] + lines[idx:]
    changed = False
    # ② 按缺补齐：键不存在或值为空才写，非空一律保留（现场手改过的值优先）。
    for key, value in FILL:
        idx = index_of(lines, key)
        if idx is None:
            if value == "":
                continue  # 没有域名时不写空串 → 让声明里的 :-默认值生效
            lines.append(f"{key}={value}")
            changed = True
        elif existing.get(key) == "" and value != "":
            lines[idx] = f"{key}={value}"
            changed = True
    # ③ 派生值始终同步：空也要写下来 —— 关面后如果留着旧地址，
    #    中心会因「有 open_public_url 但没 open_addr」拒启。
    for key, value in SYNC:
        idx = index_of(lines, key)
        if idx is None:
            lines.append(f"{key}={value}")
            changed = True
        elif unquote(lines[idx].partition("=")[2].strip()) != value:
            lines[idx] = f"{key}={value}"
            changed = True
    text = "\n".join(lines) + "\n"
    if not changed or text == original:
        print(f"  现场态值与当前一致，跳过：{target}")
        sys.exit(0)
    message = f"  已重算现场态值：{target}"
else:
    written = [f"{key}={value}" for key, value in FILL if value] + [
        f"{key}={value}" for key, value in SYNC
    ]
    text = HEADER + "\n\n" + "\n".join(written) + ("\n" if written else "")
    message = f"  已生成现场态值：{target}"

directory = os.path.dirname(os.path.abspath(target))
os.makedirs(directory, exist_ok=True)
fd, tmp = tempfile.mkstemp(dir=directory, prefix=".center-env-", suffix=".env")
with os.fdopen(fd, "w", encoding="utf-8") as handle:
    handle.write(text)
os.chmod(tmp, 0o644)
os.replace(tmp, target)
print(message)
PY
