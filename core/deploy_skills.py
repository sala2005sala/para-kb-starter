#!/usr/bin/env python3
"""deploy_skills: 把库内 Skill 部署到本机唯一的加载池。

分工（一源多目标）：
- 本库 `03_Resources/Skills/` 是唯一真身，只在 self-built/ 与 third-party/ 里改
- 加载池是纯副本，只由本脚本写入，不许手改——手改下次就被覆盖
- 需要推 GitHub 的只有 self-built/，那是另一个脚本的事，与本脚本无关

用法:
    python3 deploy_skills.py --list         # 看库内有什么
    python3 deploy_skills.py --dry-run      # 看会写什么，不动文件
    python3 deploy_skills.py                # 全量部署
    python3 deploy_skills.py --only 名称    # 只部署一个，可重复
    python3 deploy_skills.py --target DIR   # 换一个池，默认 ~/.agents/skills

约定：目录名以 `_` 或 `.` 开头的跳过（放示例、备份都安全）。
退出码: 0 成功 / 1 有失败
"""
import argparse
import os
import shutil
import signal
import sys
import tempfile

SRC_ROOT = os.path.dirname(os.path.abspath(__file__))
SOURCE_DIRS = ("self-built", "third-party")
DEFAULT_TARGET = os.path.expanduser("~/.agents/skills")

# 产品自带、由产品自己升级的，不复制、不覆盖。按需在此加名称。
EXTERNAL = set()

IGNORE = shutil.ignore_patterns(
    ".git", ".DS_Store", "__pycache__", ".venv", ".idea", ".obsidian",
    "node_modules", "._*",
)

# 运行依赖：库内不放（体积大、可重装），部署时保留池里已有的
PRESERVE_DIRS = {"node_modules"}
PRESERVE_FILES = {"package-lock.json"}


def collect():
    """返回 [(类型, 名称, 源路径)]，按 自建 → 下载、名称排序。"""
    items = []
    for kind in SOURCE_DIRS:
        base = os.path.join(SRC_ROOT, kind)
        if not os.path.isdir(base):
            continue
        for name in sorted(os.listdir(base)):
            full = os.path.join(base, name)
            if not os.path.isdir(full) or name.startswith(("_", ".")):
                continue
            items.append((kind, name, full))
    return items


def size_mb(path):
    total = 0
    for cur, _dirs, names in os.walk(path):
        for n in names:
            try:
                total += os.path.getsize(os.path.join(cur, n))
            except OSError:
                pass
    return total / 1024 / 1024


def keep_runtime_deps(dst, hold_root):
    """把池里任意层级的运行依赖挪到 dst 之外，返回相对路径列表。

    依赖可能不在 skill 根目录（如 scripts/node_modules），所以遍历整棵树；
    必须挪到 dst 之外，否则随后的 rmtree(dst) 会把临时副本一起删掉。
    """
    held = []
    if not os.path.isdir(dst):
        return held
    for cur, dirs, names in os.walk(dst):
        for d in list(dirs):
            if d in PRESERVE_DIRS:
                src = os.path.join(cur, d)
                rel = os.path.relpath(src, dst)
                tmp = os.path.join(hold_root, rel)
                os.makedirs(os.path.dirname(tmp), exist_ok=True)
                shutil.move(src, tmp)
                dirs.remove(d)
                held.append(rel)
        for n in names:
            if n in PRESERVE_FILES:
                src = os.path.join(cur, n)
                rel = os.path.relpath(src, dst)
                tmp = os.path.join(hold_root, rel)
                os.makedirs(os.path.dirname(tmp), exist_ok=True)
                shutil.move(src, tmp)
                held.append(rel)
    return held


def restore_from_hold(dst, hold_root, held):
    for rel in held:
        src = os.path.join(hold_root, rel)
        back = os.path.join(dst, rel)
        os.makedirs(os.path.dirname(back), exist_ok=True)
        if os.path.exists(back):
            shutil.rmtree(back) if os.path.isdir(back) else os.unlink(back)
        shutil.move(src, back)


def main():
    ap = argparse.ArgumentParser(description="把库内 Skill 部署到本机加载池")
    ap.add_argument("--target", default=DEFAULT_TARGET, help="加载池目录，默认 ~/.agents/skills")
    ap.add_argument("--dry-run", action="store_true", help="只看要做什么，不写文件")
    ap.add_argument("--list", action="store_true", help="只列清单，不部署")
    ap.add_argument("--only", action="append", default=[], metavar="NAME",
                    help="只处理指定名称，可重复")
    args = ap.parse_args()
    try:  # 管道被 head 截断时安静退出
        signal.signal(signal.SIGPIPE, signal.SIG_DFL)
    except (AttributeError, ValueError):
        pass

    target = os.path.abspath(os.path.expanduser(args.target))
    all_items = collect()
    items = all_items

    if args.only:
        wanted = set(args.only)
        missing = wanted - {n for _k, n, _p in all_items}
        if missing:
            sys.exit("[错误] 库内没有: %s" % ", ".join(sorted(missing)))
        items = [it for it in items if it[1] in wanted]

    if args.list:
        print("库内 Skill：%d 个（源：%s）" % (len(items), SRC_ROOT))
        for kind, name, full in items:
            mark = "  [外部，不复制]" if name in EXTERNAL else ""
            print("  %-12s %-28s %5.1f MB%s" % (kind, name, size_mb(full), mark))
        return 0

    if not items:
        print("库内没有可部署的 Skill：%s/{self-built,third-party}/ 都是空的"
              % SRC_ROOT)
        print("把你的 Skill 放进 self-built/<名称>/，或把下载的放进 third-party/<名称>/。")
        return 0

    created = False
    if not os.path.isdir(target):
        os.makedirs(target, exist_ok=True)
        created = True

    print("%s 部署 %d 个 Skill → %s%s"
          % ("[DRY-RUN]" if args.dry_run else "[DEPLOY]", len(items), target,
             "（池不存在，已新建）" if created and not args.dry_run else ""))

    done, skipped, failed = [], [], []
    for kind, name, full in items:
        dst = os.path.join(target, name)
        if name in EXTERNAL:
            skipped.append(name)
            print("  [SKIP] %-28s 产品自带，保持原样" % name)
            continue
        if args.dry_run:
            state = "覆盖" if os.path.exists(dst) else "新增"
            print("  [DRY]  %-28s %-12s → %s" % (name, kind, state))
            done.append(name)
            continue

        hold_root = None
        try:
            if os.path.islink(dst) or os.path.isfile(dst):
                os.unlink(dst)
                held = []
            else:
                hold_root = tempfile.mkdtemp(prefix=".deploy-hold-", dir=target)
                held = keep_runtime_deps(dst, hold_root)
                if os.path.isdir(dst):
                    shutil.rmtree(dst)
            shutil.copytree(full, dst, ignore=IGNORE, symlinks=True)
            if held:
                restore_from_hold(dst, hold_root, held)
            done.append(name)
            print("  [OK]   %-28s %-12s%s" % (name, kind, "（保留运行依赖）" if held else ""))
        except Exception as e:  # noqa: BLE001
            failed.append(name)
            print("  [FAIL] %-28s %s" % (name, e))
        finally:
            if hold_root and os.path.isdir(hold_root):
                shutil.rmtree(hold_root, ignore_errors=True)

    managed = {n for _k, n, _p in all_items} | EXTERNAL
    orphans = sorted(
        d for d in os.listdir(target)
        if os.path.isdir(os.path.join(target, d))
        and d not in managed and not d.startswith(".")
    )
    if orphans:
        print("池内不在库中的目录（未处理，自行确认）：%s" % ", ".join(orphans))

    print("%s 完成：%d 个部署，%d 个跳过"
          % ("[DRY-RUN]" if args.dry_run else "[DEPLOY]", len(done), len(skipped)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
