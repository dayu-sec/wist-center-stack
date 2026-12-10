#!/usr/bin/env bash
# 部署指纹（stamp）：`localize` 末尾**写**、`start` 之前**校验**。
#
# 为什么需要它：现有检查器回答的是「文件之间是否自洽」，**不回答**「跟我检查的那一版比，
# 现场有没有被改过」。典型事故：
#   · localize 完，人手动改 `.env` 的端口 / 域名就 `gops run start` —— 容器起来了，配置是手改的那版；
#   · 重新跑了 wist-cred 接入命令（`identity/center/cred/` 变了），忘了重启 → 中心还在用旧材料；
#   · 渲染产物被回滚 / 覆盖，但没人重渲。
#
# 指纹 = 下面这张文件表的**逐文件 sha256**（缺失按 `-` 计）。`.env` 里有一行
# `WIST_DEPLOY_STAMP=<stamp>`：**算 hash 时排除这一行**（否则自己改自己，永远对不上）。
#
# 用法：
#   scripts/deploy-stamp.sh write   # localize 末尾写（.run/deploy.json + .env 的 STAMP 行）
#   scripts/deploy-stamp.sh check   # 校验（不一致 → 退出码 2，并列出**哪几个文件变了**）
#   scripts/deploy-stamp.sh show    # 打印当前指纹与记录
#
# 栈根默认取脚本的上一级目录；`WIST_DEPLOY_ROOT` 可以覆盖（stackcheck 体检 / 测试用）。
set -euo pipefail

ROOT="${WIST_DEPLOY_ROOT:-}"
if [ -z "${ROOT}" ]; then
  ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
else
  ROOT="$(cd "${ROOT}" && pwd)"
fi

command -v python3 >/dev/null 2>&1 || {
  echo "缺少 python3（部署指纹与 init-center-pub.sh 同一口径）" >&2
  exit 2
}

exec python3 - "${1:-}" "${ROOT}" <<'PY'
import datetime
import hashlib
import json
import os
import sys

MODE, ROOT = sys.argv[1], sys.argv[2]
STAMP_FILE = os.path.join(ROOT, ".run", "deploy.json")
ENV_FILE = os.path.join(ROOT, ".env")
STAMP_KEY = "WIST_DEPLOY_STAMP"

# 参与指纹的文件（相对栈根）。选的都是**容器实际消费**的东西：
# 值（merged_vars）、运行期 env、渲染产物、现场态声明与值、cred 接入材料。
# 名单写在仓库里（不靠扫描）：扫描会把日志 / store 算进来，一有写入就永远不一致。
FILES = [
    "sys/merged_vars.yml",
    ".env",
    "configs/center/wist-center.toml",
    "configs/center/wist-center.value.json",
    "configs/git-proxy/nginx.conf",
    "configs/web/nginx.conf",
    "identity/center/wist-center-pub.toml",
    "identity/center/.env",
    "identity/center/cred/cred.toml",
    "identity/center/cred/server.crt",
]


def digest(rel):
    path = os.path.join(ROOT, rel)
    if not os.path.isfile(path):
        return "-"
    try:
        with open(path, "rb") as handle:
            data = handle.read()
    except OSError:
        # 文件在但读不了（dev 机器上常见：某一步用 root 跑过）。记一个**显式状态值**，
        # 不静默跳过：状态变了（变可读 / 变缺失）能看出来，而一个 OSError 不该把整个
        # localize 拖死。
        return "!unreadable"
    if rel == ".env":
        # 排除自己那一行，否则写一次就变一次。
        prefix = (STAMP_KEY + "=").encode()
        data = b"".join(
            line for line in data.splitlines(keepends=True) if not line.startswith(prefix)
        )
    return hashlib.sha256(data).hexdigest()


def current():
    files = {rel: digest(rel) for rel in FILES}
    stamp = hashlib.sha256(
        "".join(f"{rel}\t{value}\n" for rel, value in files.items()).encode()
    ).hexdigest()
    return stamp, files


def write_env_stamp(stamp):
    if not os.path.isfile(ENV_FILE):
        return
    with open(ENV_FILE, "r", encoding="utf-8") as handle:
        lines = [
            line
            for line in handle.read().splitlines()
            if not line.startswith(STAMP_KEY + "=")
        ]
    lines.append(f"{STAMP_KEY}={stamp}")
    # 原地截断写（`cat > file` 同样保留 inode / 权限）。
    with open(ENV_FILE, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")


def now_iso():
    return (
        datetime.datetime.now(datetime.timezone.utc)
        .replace(microsecond=0)
        .isoformat()
        .replace("+00:00", "Z")
    )


def write():
    stamp, files = current()
    os.makedirs(os.path.dirname(STAMP_FILE), exist_ok=True)

    # `changed_at`：内容**真正变过**的时间点（供 `stamp.applied` 判「改了配置没重启」）。
    # 首次写（没有上一份）不判 —— 否则「刚引入指纹的现场」会立刻报一条无从消除的告警。
    previous = None
    if os.path.isfile(STAMP_FILE):
        try:
            with open(STAMP_FILE, encoding="utf-8") as handle:
                previous = json.load(handle)
        except (OSError, ValueError):
            previous = None
    if previous is None:
        changed_at = None
    elif previous.get("stamp") == stamp:
        changed_at = previous.get("changed_at")
    else:
        changed_at = now_iso()

    payload = {
        "schema": 1,
        "stamp": stamp,
        "at": now_iso(),
        "changed_at": changed_at,
        "files": files,
    }
    with open(STAMP_FILE, "w", encoding="utf-8") as handle:
        json.dump(payload, handle, ensure_ascii=False, indent=2)
        handle.write("\n")
    write_env_stamp(stamp)
    unreadable = sorted(rel for rel, value in files.items() if value == "!unreadable")
    if unreadable:
        print(
            "警告：" + "、".join(unreadable) + " 读不到（属主/权限），指纹里记为 !unreadable",
            file=sys.stderr,
        )
    print(f"部署指纹已写入 {os.path.relpath(STAMP_FILE, ROOT)}")
    print(f"  {STAMP_KEY}={stamp}")


def check():
    if not os.path.isfile(STAMP_FILE):
        print(
            "✗ 没有部署指纹（.run/deploy.json 不存在）\n\n"
            "  说明这台机器还没跑过新版 localize，或者 .run/ 被清理过。\n"
            "  先跑：gops sys localize（末尾会写指纹）",
            file=sys.stderr,
        )
        return 2

    with open(STAMP_FILE, encoding="utf-8") as handle:
        recorded = json.load(handle)
    stamp, files = current()
    if recorded.get("stamp") == stamp:
        print(f"部署指纹一致（{stamp}）")
        return 0

    changed = []
    for rel, now in files.items():
        was = recorded.get("files", {}).get(rel)
        if was is None:
            changed.append(f"{rel}（记录里没有）")
        elif was != now:
            changed.append(f"{rel}（{'缺失' if now == '-' else '内容变了'}）")

    print("✗ 部署指纹不一致：localize 之后现场被改过", file=sys.stderr)
    for item in changed:
        print(f"    · {item}", file=sys.stderr)
    print(
        "\n  要么撤销改动，要么重跑 `gops sys localize`（它会重新渲染并重写指纹）。",
        file=sys.stderr,
    )
    return 2


if MODE == "write":
    write()
    sys.exit(0)
if MODE == "check":
    sys.exit(check())
if MODE == "show":
    if os.path.isfile(STAMP_FILE):
        print(open(STAMP_FILE, encoding="utf-8").read().rstrip())
    else:
        print("（没有指纹）")
    stamp, _ = current()
    print(f"\n当前：{stamp}")
    sys.exit(0)

print("用法: deploy-stamp.sh write|check|show", file=sys.stderr)
sys.exit(2)
PY
