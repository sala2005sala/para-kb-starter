#!/usr/bin/env bash
# 01_初始化脚本.sh —— 建一套 PARA + 契约 + SDD + 画像的知识库骨架
#
# 用法：
#   bash 01_初始化脚本.sh <目标目录> ["库名"]
# 示例：
#   bash 01_初始化脚本.sh ~/我的知识库 "我的知识库"
#
# 原则：只建结构，不替你写规则。所有带【待填】的地方必须由使用者本人来填——
#       这套骨架里不含任何人的偏好、行业信息或经验条文。
#
# 一条命令产出：
#   四层目录（含空目录）、每层门牌、主入口 AGENTS.md、
#   六份其他 Agent 入口（均只指向 AGENTS.md）、四份契约占位、
#   一个文件齐全的示例项目、两个命令脚本（建项目 / 审计）。

set -euo pipefail

KB="${1:-}"
NAME="${2:-个人知识库}"

if [ -z "$KB" ]; then
  echo "用法：bash 01_初始化脚本.sh <目标目录> [\"库名\"]"
  echo "示例：bash 01_初始化脚本.sh ~/我的知识库 \"张三的知识库\""
  exit 1
fi

if [ -d "$KB" ] && [ -n "$(ls -A "$KB" 2>/dev/null)" ]; then
  echo "中止：目标目录已存在且非空 → $KB"
  echo "换一个路径，或先自行清空。"
  exit 1
fi

mkdir -p "$KB"
KB="$(cd "$KB" && pwd)"

# ---------- 目录骨架（空目录也建出来） ----------
mkdir -p "$KB/01_Projects/Project_Template"
mkdir -p "$KB/01_Projects/20260101_示例项目/_模板"
mkdir -p "$KB/01_Projects/20260101_示例项目/20260101_示例产出/assets"
mkdir -p "$KB/01_Projects/20260101_示例项目/20260101_示例产出/_tmp"
# 空目录在 git 里存不住，各放一个 .gitkeep 占位
: > "$KB/01_Projects/20260101_示例项目/20260101_示例产出/assets/.gitkeep"
: > "$KB/01_Projects/20260101_示例项目/20260101_示例产出/_tmp/.gitkeep"
mkdir -p "$KB/02_Areas"
mkdir -p "$KB/03_Resources/Articles_收集的外部文章"
mkdir -p "$KB/03_Resources/Skills/self-built"
mkdir -p "$KB/03_Resources/Skills/third-party"
mkdir -p "$KB/03_Resources/Skills/_示例/hello-skill"
# 两个 Skill 容器留空，各放 .gitkeep 占位，git 克隆回来不会丢
: > "$KB/03_Resources/Skills/self-built/.gitkeep"
: > "$KB/03_Resources/Skills/third-party/.gitkeep"
mkdir -p "$KB/04_Archives"

# ---------- 根目录说明 ----------
cat > "$KB/_README.md" <<EOF
# _README ${NAME}

【这是什么】
个人知识库，按 PARA 四层分类，用契约规则约束。目标是让任何 AI 进来都能高效找东西、存东西、守规矩。

【放什么】
- \`01_Projects/\`：进行中项目，每个项目带 SDD 三件套；\`Project_Template/\` 里有建项目与审计两个脚本
- \`02_Areas/\`：契约四件（架构 / 全局规则 / 参考索引 / 变更日志）
- \`03_Resources/\`：外部素材、Skill 真身仓（\`Skills/\` 下分自建与下载）
- \`04_Archives/\`：已完结项目
- \`AGENTS.md\`：AI 入口路由（其他 Agent 入口文件都指向它）

【不放什么】
- 文章、笔记、项目文件本身 → 放对应 PARA 文件夹，根目录只留结构
- 临时文件、草稿 → 对应项目内的 \`_tmp/\`
- 新增顶层文件夹 → 先改架构契约的目录地图并确认，不自行扩张根目录
EOF

# ---------- 主入口：AGENTS.md ----------
cat > "$KB/AGENTS.md" <<'EOF'
# AGENTS.md —— AI 入口

> 本文件只指路，不复述任何规则。结构真身在架构契约，规则真身在全局规则。
> 任何 AI 进这个库，先读这里，再按下面顺序走。

## 读库顺序（按序，不要扫全库）

1. 本文件
2. `02_Areas/KBDD_00_知识库架构总契约.md`：结构、目录地图、优先级
3. `02_Areas/KBDD_01_GlobalBaseRule_个人永久全局规则.md`：使用者基线 + 全部行为规则
4. 目标目录的 `_README.md`：这一层放什么（只读目标那层，不要全读）
5. 目标项目的 `00_SDD_项目主规范.md`：项目自己的规则，优先级最高
6. 需要时再查 `02_Areas/KBDD_02_Reference_Index_参考索引目录.md`

走完这 5–6 步就该知道「放哪、怎么写、什么不能做」。还缺就问人，不要猜。

## 装备：Skill 与外部依赖

- **Skill 真身仓**：`03_Resources/Skills/`——`self-built/` 自己写的（要推 GitHub）、`third-party/` 下载的（只本地备份）、`_示例/` 照抄的骨架
- **加载池**：`~/.agents/skills/`。AI 实际读的是这里，池内是副本，不许手改
- **部署命令**：`python3 03_Resources/Skills/deploy_skills.py`（`--list` 看清单，`--dry-run` 先看）
- **这台机器装过什么**：`02_Areas/KBDD_02` 第 3 节

项目文档引用 Skill 只写名称，运行路径统一用池子，**不写库内绝对路径**——写死一次，改目录就全断。

## 落盘决策（新建任何文件前跑一遍）

1. 有明确终点、要交付 → `01_Projects/<日期_项目名>/`
2. 长期有效、跨项目 → `02_Areas/`（仅契约四件）
3. 只是备查 → `03_Resources/`
4. 已结束只留痕 → `04_Archives/`（须有 `ARCHIVED.md`）

四个都不符合 → 停下来问，禁止自建目录。

## 三条红线

- 不编造：数据、来源、人名、案例，没有就不写，不确定标【待核实】
- 不擅改契约：架构结构与全局规则，无明确指令不动
- 不绕过 README：落盘前必须读目标目录的 `_README.md`

## 优先级

项目 SDD > 项目补丁 > 全局规则 > 参考索引。冲突时按此裁决，不得倒置。

## 交付硬规

- 每份 md 交付带 YAML `tags`：类型标签 + 状态标签，缺 tags 视为未完成
- 引用库内已有文档用 `[[文件名]]`，不造占位链接
- 改规则后同步：项目级 → 项目 ChangeLog；全局级 → 全局规则正文 + 变更日志留痕

## 常用命令

```bash
# 新建项目（复制示例项目骨架，改名并补齐三件套）
bash 01_Projects/Project_Template/new_project.sh "项目名"

# 结构审计（三件套 / 门牌 / 空壳 / 命名）
bash 01_Projects/Project_Template/audit.sh
```
EOF

# ---------- 其他 Agent 入口：只指向 AGENTS.md ----------
gen_entry () {
  local f="$1" note="$2"
  cat > "$KB/$f" <<EOF
# 入口｜$(basename "$f")

$note

规则不在本文件里写第二遍——两处写同一套规则，早晚会不一致。

请先读根目录的 \`AGENTS.md\`，按其中的读库顺序执行：
1. \`AGENTS.md\`（读库顺序、落盘决策、红线、常用命令）
2. \`02_Areas/KBDD_00_知识库架构总契约.md\`
3. \`02_Areas/KBDD_01_GlobalBaseRule_个人永久全局规则.md\`
4. 目标目录的 \`_README.md\`
5. 目标项目的 \`00_SDD_项目主规范.md\`

结构、规则、优先级全部以 \`02_Areas/\` 下的四份契约为准。
EOF
}

gen_entry "CLAUDE.md"                    "Claude Code 入口。"
gen_entry "GEMINI.md"                    "Gemini CLI 入口。"
gen_entry ".cursorrules"                 "Cursor 入口（旧版规则文件位置）。"
gen_entry ".windsurfrules"               "Windsurf 入口。"
mkdir -p "$KB/.trae/rules"
gen_entry ".trae/rules/project_rules.md" "Trae 项目规则入口。"
mkdir -p "$KB/.cursor/rules"
cat > "$KB/.cursor/rules/kb.mdc" <<'EOF'
---
description: 知识库结构与规则入口
globs:
alwaysApply: true
---

规则不在本文件里写第二遍。请先读根目录的 `AGENTS.md`，按其中的读库顺序执行；
结构、规则、优先级全部以 `02_Areas/` 下的四份契约为准。
EOF

# ---------- 01_Projects ----------
cat > "$KB/01_Projects/_README.md" <<'EOF'
# _README 01_Projects

【这是什么】
进行中项目区。一个项目一个文件夹，各自带 SDD 三件套；项目结束后整包移入 `04_Archives/`。

【放什么】
- `<日期_项目名>/`，内含 `_README.md`、`00_SDD_项目主规范.md`、`01_Task_任务清单.md`、`02_ChangeLog_项目变更日志.md`
- 项目内的 `_模板/`（可复用件）、`<日期_名称>/`（单篇产出，含 `assets/`、`_tmp/`）
- `Project_Template/`：建项目与审计两个脚本
- `20260101_示例项目/`：文件齐全的示例，同时是建项目的母版，不要删

【不放什么】
- 全局规则、契约 → `02_Areas/`
- 外部文章、通用素材 → `03_Resources/`
- 已完结项目 → `04_Archives/`
- 直接摆在 `01_Projects/` 根下的散落文件 → 必须包在项目文件夹里
EOF

cat > "$KB/01_Projects/Project_Template/_README.md" <<'EOF'
# _README Project_Template

【这是什么】
工具区。建项目、查结构各一个脚本，不存项目内容。

【放什么】
- `new_project.sh`：复制示例项目，改名为 `<日期_项目名>`，三件套一次到位
- `audit.sh`：跑四类检查（三件套 / 门牌 / 空壳 / 命名）

【不放什么】
- 真实项目 → `01_Projects/<日期_项目名>/`
- 项目模板文件本体 → 模板就是 `01_Projects/20260101_示例项目/`，不在这里再存一份
EOF

cat > "$KB/01_Projects/Project_Template/new_project.sh" <<'EOB'
#!/usr/bin/env bash
# new_project.sh —— 新建项目：复制示例项目骨架并改名
#
# 用法：bash 01_Projects/Project_Template/new_project.sh "项目名" [YYYYMMDD]
# 示例：bash 01_Projects/Project_Template/new_project.sh "读书笔记整理"

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
NAME="${1:-}"
DATE="${2:-$(date +%Y%m%d)}"
TPL="$ROOT/01_Projects/20260101_示例项目"

if [ -z "$NAME" ]; then
  echo "用法：bash 01_Projects/Project_Template/new_project.sh \"项目名\" [YYYYMMDD]"
  exit 1
fi

if [ ! -d "$TPL" ]; then
  echo "中止：找不到模板 → $TPL"
  echo "模板就是示例项目文件夹。删了的话，从同类型项目复制一份改名为 20260101_示例项目，或重跑初始化脚本取回。"
  exit 1
fi

if ! command -v perl >/dev/null 2>&1; then
  echo "中止：需要 perl 才能替换项目名，当前环境找不到 perl"
  echo "macOS 与常见 Linux 自带 perl；没有的话先装，或手工建目录后自行改名。"
  exit 1
fi

case "$NAME" in
  */*) echo "中止：项目名里不能有斜杠 → $NAME"; exit 1 ;;
esac

DST="$ROOT/01_Projects/${DATE}_${NAME}"
if [ -e "$DST" ]; then
  echo "中止：目标已存在 → $DST"
  exit 1
fi

cp -R "$TPL" "$DST"
mv "$DST/20260101_示例产出" "$DST/${DATE}_${NAME}_产出"

# 把示例占位换成真名与真日期（先转义 & 与 \，避免 perl 把它们当替换语法）
ESC_NAME="$(printf '%s' "$NAME" | sed 's/[&\\]/\\&/g')"
find "$DST" -type f -name '*.md' -exec perl -pi -e "s/示例项目/${ESC_NAME}/g; s/示例产出/${ESC_NAME}_产出/g; s/20260101/${DATE}/g" {} +

echo "已建好：01_Projects/${DATE}_${NAME}/"
echo
echo "接下来："
echo "  1. 填 00_SDD_项目主规范.md —— 先写 §0 验收标准，一句话"
echo "  2. 填 01_Task_任务清单.md —— 拆 2–3 条任务，状态填「待办」"
echo "  3. 02_ChangeLog_项目变更日志.md 首条已生成，不用改"
echo "  4. 开工前读一遍本项目的 _README.md 和 SDD"
EOB
chmod +x "$KB/01_Projects/Project_Template/new_project.sh"

cat > "$KB/01_Projects/Project_Template/audit.sh" <<'EOB'
#!/usr/bin/env bash
# audit.sh —— 结构审计：三件套 / 门牌 / 空壳 / 命名
#
# 用法：bash 01_Projects/Project_Template/audit.sh
# 退出码：0 全过 / 1 有缺口

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

FAIL=0

echo "== 1 三件套（每个项目要有 SDD） =="
for d in 01_Projects/*/; do
  case "$d" in
    01_Projects/Project_Template/) continue ;;
  esac
  if [ -f "${d}00_SDD_项目主规范.md" ]; then
    echo "  ✓ ${d}"
  else
    echo "  ⚠ 缺 SDD：${d}"
    FAIL=1
  fi
done

echo "== 2 门牌（每个目录要有 _README.md） =="
for d in 01_Projects/*/ 02_Areas/ 03_Resources/ 04_Archives/ 03_Resources/*/; do
  [ -d "$d" ] || continue
  [ -f "${d}_README.md" ] || echo "  ⚠ 缺门牌：${d}"
done
echo "  （以上无输出即齐全）"

echo "== 3 空壳（契约与素材区不应有 0 字节文件） =="
EMPTY="$(find 02_Areas 03_Resources -type f -size 0 ! -name '.gitkeep' 2>/dev/null)"
if [ -n "$EMPTY" ]; then
  echo "$EMPTY" | sed 's/^/  ⚠ /'
  FAIL=1
else
  echo "  ✓ 无空壳"
fi

echo "== 4 命名（项目目录应为 日期_项目名） =="
BAD="$(ls 01_Projects | grep -vE '^([0-9]{8}_.+|Project_Template|_README\.md)$' || true)"
if [ -n "$BAD" ]; then
  echo "$BAD" | sed 's/^/  ⚠ 命名不合规：/'
  FAIL=1
else
  echo "  ✓ 命名合规"
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "结论：全过"
else
  echo "结论：有缺口，按上面的 ⚠ 逐条补"
fi
exit "$FAIL"
EOB
chmod +x "$KB/01_Projects/Project_Template/audit.sh"

# ---------- 示例项目 ----------
SP="$KB/01_Projects/20260101_示例项目"

cat > "$SP/_README.md" <<'EOF'
# _README 20260101_示例项目

【这是什么】
示例项目。演示一个项目文件夹里该有哪些文件、各放什么。它同时是建项目的母版（`new_project.sh` 复制它来建新项目），不要删。

【放什么】
- `00_SDD_项目主规范.md`：项目最高规则（验收标准 / 目标 / 输出物 / 交付格式 / 校验标准）
- `01_Task_任务清单.md`：进度与状态
- `02_ChangeLog_项目变更日志.md`：项目内变更历史
- `_模板/`：本项目可复用的件
- `20260101_示例产出/`：单篇产出的目录，内含 `assets/` 与 `_tmp/`

【不放什么】
- 全局规则 → `02_Areas/`
- 参考素材原文 → `03_Resources/`
- 已完结的项目 → `04_Archives/`
- 项目内的中间文件散在根目录 → 只进 `_tmp/`
EOF

cat > "$SP/00_SDD_项目主规范.md" <<'EOF'
---
tags:
  - 项目/示例项目
  - 状态/草稿
---

# SDD 项目主规范｜示例项目

> 本文是本项目的最高规则，冲突时以本文为准；本文未定义的继承全局规则。
> 全局规则见 [[KBDD_01_GlobalBaseRule_个人永久全局规则]]，结构见 [[KBDD_00_知识库架构总契约]]。
> 新建项目时整份复制，把带【待填】的地方换成真内容。

## 0 验收标准（一句话）

【待填：什么情况下算这个项目做完了。写不出一句话，说明项目还没想清】

## 1 目标

【待填：做这个项目是为了解决什么，交付给谁】

## 2 输出物

| 名称 | 形式 | 交付位置 |
|---|---|---|
| 【待填】 | 文档 / 网页 / 表格 / 图片 | 本项目下的哪个目录 |

## 3 交付格式

【待填：文件类型、命名规则、要不要 tags、要不要附说明】

## 4 风格约束

【待填：只写这个项目特有的。全局规则里已经有的，这里不重复】

## 5 校验标准

- [ ] 【待填：交付前要过哪几项检查】
- [ ] 结构审计通过（`bash 01_Projects/Project_Template/audit.sh`）

## 6 与全局规则的关系

本文未定义的事项继承全局规则；两者冲突时，以本文为准并在 ChangeLog 记一条。
EOF

cat > "$SP/01_Task_任务清单.md" <<'EOF'
---
tags:
  - 项目/示例项目
  - 状态/草稿
---

# Task 任务清单｜示例项目

> 只记状态，不写步骤。步骤在 SDD。
> 状态词固定：待办 / 进行中 / 待确认 / 待发布 / 暂缓 / 已完成

| 编号 | 事项 | 状态 | 备注 |
|---|---|---|---|
| T1 | 【待填：第一件事】 | 待办 | |
| T2 | 【待填】 | 待办 | |

## 触发式任务（发生即做）

- 交付前 → 跑一遍 SDD §5 校验标准
- 项目结束 → 补 `ARCHIVED.md`，整包移入 `04_Archives/`
EOF

cat > "$SP/02_ChangeLog_项目变更日志.md" <<'EOF'
---
tags:
  - 项目/示例项目
  - 状态/草稿
---

# ChangeLog 项目变更日志｜示例项目

| 日期 | 变更 | 原因 |
|---|---|---|
| 20260101 | 项目建立：SDD / Task / ChangeLog 三件套就位 | 开工 |
EOF

cat > "$SP/_模板/_README.md" <<'EOF'
# _README _模板

【这是什么】
本项目内部的可复用件：模板、脚本、被反复引用的片段。

【放什么】
- 本项目专用的模板文件、生成脚本

【不放什么】
- 公共模板 → 以示例项目为底板，不在这里堆
- 中间产物 → `_tmp/`
EOF

cat > "$SP/20260101_示例产出/_README.md" <<'EOF'
# _README 20260101_示例产出

【这是什么】
单篇产出的目录。一篇交付一个文件夹，正文与附件放一起。

【放什么】
- 正文文件（md / html / docx 等）
- `assets/`：这篇用到的图片、附件
- `_tmp/`：中间产物、草稿、下载的临时文件

【不放什么】
- 别的篇目的内容 → 各建一个目录
- 可复用的模板 → 项目内 `_模板/`
EOF

# ---------- 02_Areas ----------
cat > "$KB/02_Areas/_README.md" <<'EOF'
# _README 02_Areas

【这是什么】
长期领域区，放全库通用的契约。只有四份文档，是「法律」，不是素材库。

【放什么】
- `KBDD_00_知识库架构总契约.md`：定义结构与体系怎么运转，不写业务规则
- `KBDD_01_GlobalBaseRule_个人永久全局规则.md`：所有项目自动继承的基线规则
- `KBDD_02_Reference_Index_参考索引目录.md`：`03_Resources/` 的备查索引，无强制力
- `KBDD_03_KB_ChangeLog_知识库变更日志.md`：全局规则每次改动的留痕

【不放什么】
- 项目文件、项目 SDD → `01_Projects/`
- 参考素材原文 → `03_Resources/`
- 已归档内容 → `04_Archives/`
- 新增编号（如 KBDD_04）：规则改动一律改全局规则正文，编号体系保持四件
EOF

cat > "$KB/02_Areas/KBDD_00_知识库架构总契约.md" <<'EOF'
---
tags:
  - 领域/全局规则
  - 状态/生效中
---
# KBDD_00_知识库架构总契约

> 知识库的宪法。定义知识库是什么、怎么分类、怎么运转。
> 具体执行规则见 [[KBDD_01_GlobalBaseRule_个人永久全局规则]]，变更记录见 [[KBDD_03_KB_ChangeLog_知识库变更日志]]

## 1 定位

个人知识库，用 PARA 分类法组织，用契约体系约束。目标是让 AI 能在里面高效地找东西、存东西、遵守规则。

## 2 PARA 分类

| 目录 | 放什么 | 判断标准 |
|---|---|---|
| 01_Projects | 进行中的项目，含 SDD 三件套 | 有明确目标、完成后归档 |
| 02_Areas | 长期维护的契约与领域知识 | 没有截止时间，长期有效 |
| 03_Resources | 参考资料、素材、工具说明 | 备查用，不直接产出 |
| 04_Archives | 已完结的项目和过时资料 | 只读不写 |

## 2.5 目录地图

```
根
├── 01_Projects/
│   ├── <日期_项目名>/           项目：三件套 + _模板/ + <日期_名称>/
│   ├── Project_Template/        建项目与审计脚本
│   └── 20260101_示例项目/        文件齐全的示例，也是建项目母版
├── 02_Areas/                   契约四件
├── 03_Resources/               素材与自建 Skill
├── 04_Archives/<项目>/          整包 + ARCHIVED.md
├── AGENTS.md                   AI 入口路由
├── CLAUDE.md / GEMINI.md       其他 Agent 入口，均指向 AGENTS.md
├── .cursorrules / .windsurfrules / .trae/ / .cursor/
└── _README.md                  根目录说明
```

**常规 ≠ 强制**：这是骨架不是清单。项目类型不同会有额外目录（合集类的 `文章/`、`图片素材/`），只要 SDD 三件齐全，多出来的都合法。
**新增顶层目录**：先改本节并确认，不在项目里顺手扩张。

## 3 文档体系

| 编号 | 名称 | 定位 | 类比 |
|---|---|---|---|
| KBDD_00 | 架构总契约 | 定义结构与运转 | 宪法 |
| KBDD_01 | 个人永久全局规则 | 所有项目默认遵守的具体规则 | 法律 |
| KBDD_02 | 参考索引 | 备查资料，不强制执行 | 工具书 |
| KBDD_03 | 变更日志 | 全局规则的改动历史 | 立法档案 |

**优先级**：项目 SDD > 项目补丁 > 全局规则 > 参考索引

## 4 标准文档类型

| 文档 | 位置 | 必备标签 | 用途 |
|---|---|---|---|
| SDD 项目主规范 | 项目根 | `项目/xxx` `状态/草稿或定稿` | 项目最高规则 |
| Task 任务清单 | 项目根 | 同上 | 任务拆解与进度 |
| ChangeLog 变更日志 | 项目根 | 同上 | 项目内变更历史 |
| _README 目录路由 | 每个目录 | 免除 | 定义允许/禁止存放 |
| AGENTS.md 入口路由 | 根目录 | 免除 | 读库顺序、落盘四问 |
| ARCHIVED 归档标记 | 归档项目 | `项目/xxx` `状态/已归档` | 归档元数据 |

**项目三件套**：SDD + Task + ChangeLog，缺一不可。

## 5 标签体系

- 所有 md 交付文档必须有 YAML front-matter `tags`
- 标签是描述性的，不是分类用的（分类靠 PARA 目录）
- 每个文档 2–5 个标签，含类型标签 + 状态标签
- 状态标签必填：`状态/草稿` / `状态/定稿` / `状态/已归档`

## 6 双向链接

- 引用库内已有文档用 `[[文件名]]`
- 链接的是文档，不是关键词
- 不生成不存在的占位链接

## 7 _README 路由机制

- 每个目录必须有 `_README.md`
- AI 新增文件前，必须先读目标目录及其父目录的 `_README`
- README 规则与 SDD、全局规则叠加生效，不可绕过
- 没有 README 的目录，按 PARA 定义判断，事后补建

## 8 多 Agent 入口

`AGENTS.md` 是唯一的路由正本。其余入口文件（`CLAUDE.md`、`GEMINI.md`、`.cursorrules`、`.windsurfrules`、`.trae/rules/`、`.cursor/rules/`）只写一句「读 AGENTS.md」，不复述规则。

新增一个 Agent 入口时，同样只做指向，不复制规则正文。
EOF

cat > "$KB/02_Areas/KBDD_01_GlobalBaseRule_个人永久全局规则.md" <<'EOF'
---
tags:
  - 领域/全局规则
  - 状态/生效中
---
# KBDD_01_GlobalBaseRule 个人永久全局规则

> 全局默认生效，所有新项目自动继承。优先级低于项目 SDD。
> 架构见 [[KBDD_00_知识库架构总契约]]，变更记录见 [[KBDD_03_KB_ChangeLog_知识库变更日志]]

> 本文件由使用者口述、AI 现场填写。骨架里没有预置任何个人偏好，
> 每一条【待填】都是一个问句，答案只能来自使用者本人。

## 1 使用者基线

> 只放「谁在用这个库」。敏感信息（健康、家庭、纠纷、财务明细）不写这里，需要时当面告知。

- 身份与行业：【待填：做什么、服务谁】
- 常驻场景与语言：【待填：在哪、什么语言、跨不跨时区】
- 交付偏好：【待填：结论前置还是铺陈？要不要表格？讨厌什么腔调？】
- 设计偏好：【待填：要什么风格、明确避开什么】
- 明确不做：【待填：哪些事绝对不接】

## 2 创作与工作习惯

- 写作逻辑：【待填】
- 表达偏好：【待填】
- 负面清单：【待填：最讨厌的写法。负面清单比正面清单有用】
- 工作方式：【待填：先给方案还是直接干？拿不准时问不问？】

## 3 通用输出规范

【待填：结论放哪、长文怎么拆、对比用什么形式、不确定信息怎么标】

## 4 文档规范

### 4.1 命名
`日期_项目名_文档类型`，示例 `20260101_示例项目_SDD规范.md`

### 4.2 _README
描述性，不写规则；固定三段（这是什么 / 放什么 / 不放什么），15 行以内。

### 4.3 YAML tags 强制
所有 md 交付文档必须有 tags 头部，含类型标签 + 状态标签。`_README.md` 免除。

### 4.4 双向链接
引用库内已有文档用 `[[文件名]]`，不造占位链接。

### 4.5 项目内目录组织
- 一篇产出物一个目录
- 可复用件集中放项目内 `_模板/`
- 临时文件只进 `_tmp/`

## 5 检索与事实核查

- 优先官方文档与权威公开资料，引用数据标来源
- 关键事实（年代、人物、尺寸、地点、数据）至少两个独立来源，单源标【待核实】
- 不编造案例、数据、人名

## 6 永久红线

1. 不编造
2. 不欺骗：不确定的标【待核实】，不把猜测当事实
3. 优先级：先守项目 SDD，SDD 未定义才用本规则
4. 不绕过 README
5. 不输出空洞内容

【待填：再加你自己的红线】

## 7 规则迭代

| 修改类型 | 写到哪 | 汇报 |
|---|---|---|
| 项目级 | 项目 SDD + 项目 ChangeLog | 已写入 SDD 第 X 节 |
| 可能通用 | 先写项目 SDD，标【待沉淀】 | 这条要不要升全局？ |
| 全局级 | 全局规则正文 + 变更日志留痕 | 已写入全局规则第 X 节 |

硬规则：**改前必读**（先读原文再动手）、**就地改不另开平行结构**、**改一处核四处**（表头 = 表体 = 配置 = 总量表）。

【按需继续补节，不要一次写满】
EOF

cat > "$KB/02_Areas/KBDD_02_Reference_Index_参考索引目录.md" <<'EOF'
---
tags:
  - 领域/参考索引
  - 状态/生效中
---
# KBDD_02_Reference_Index 参考索引目录

> 备查索引，无强制约束力。只登记「在哪、能干什么」，不复制实体。

## 1 素材索引（03_Resources）

| 条目 | 内容 | 状态 |
|---|---|---|
| 【待填】 | | 在用 |

## 2 Skill 索引

| 名称 | 用途 | 位置 |
|---|---|---|
| 【待填】 | | |

## 3 外部依赖登记

> 记的是「这台机器上我自己装过什么」。换机器、换 AI 时，读它就知道原来有什么、照「装法」装回去、照「自查」验还在不在。
> 只记已经装了的，没装的不写、空着。

**收什么：只有这五类**

| 类 | 装进去的是什么 |
|---|---|
| CLI | 一个可执行文件，敲命令用 |
| MCP | 一段客户端配置，让 AI 多出几个工具 |
| API | 协议 + endpoint + 模型名 + 钥匙，接别家的模型 |
| UGI | 系统权限，用来操作别的软件的界面 |
| 扩展 | 装进别人软件里的插件 |

**不收什么**：系统自带（`git`、`jq`、`curl`）｜平台自带（内置插件、沙盒运行时里的东西）｜运行环境（Homebrew、`uv`、`npm`）｜系统配置（代理、PATH、定时任务）｜字体与素材｜数据与语料。
一句话判断：**换机器后它会不会自己回来？会 → 不记；不会 → 记。**

| 名称 | 类 | 干什么 | 装法 | 自查 |
|---|---|---|---|---|
| `ffmpeg`【示例】 | CLI | 视频转码、抽帧、压缩 | `brew install ffmpeg` | `ffmpeg -version` |
| 主力模型【示例】 | API | 接别家的模型 | 客户端里填 endpoint 和模型名，协议按 OpenAI 兼容 | 发一次最小请求，看是否 200 |
| `cliclick`【示例】 | UGI | 坐标点击，对付没有无障碍树的老软件 | `brew install cliclick` | `cliclick -V` |

上面三行是**示例**，看懂就删掉换成自己真装过的。哪个类目没有就整类空着，类目不删。

**规矩**：装了才写；写不出「自查」命令说明还没真装上；钥匙只登记「要哪一类、去哪申请」，值不进库。

## 4 维护规则

- 更新时机：`03_Resources` 增删、Skill 变化、外部依赖增删、季度审计
- 不登记：进行中项目内部文件、系统内置能力明细
EOF

cat > "$KB/02_Areas/KBDD_03_KB_ChangeLog_知识库变更日志.md" <<'EOF'
---
tags:
  - 领域/全局规则
  - 状态/生效中
---
# KBDD_03_KB_ChangeLog 知识库变更日志

> 记录 [[KBDD_01_GlobalBaseRule_个人永久全局规则]] 的所有变更。只改正文不记日志，视为未改。

## 变更格式

| 维度 | 内容 |
|---|---|
| 变更类型 | 新增规则 / 修改 / 废止 |
| 变更位置 | 全局规则 §X「节名」 |
| 变更内容 | |
| 变更原因 | 触发场景是什么事 |
| 影响范围 | 哪些项目、哪些场景 |
| 五项检查 | 搜索重复 / 定位 / 矛盾 / 位置 / 沉淀后复查 |
EOF

# ---------- 03_Resources ----------
cat > "$KB/03_Resources/_README.md" <<'EOF'
# _README 03_Resources

【这是什么】
只读备查区。查完就关，不驱动决策，不具备约束力。

【放什么】
- `Articles_收集的外部文章/`：外部文章全文或剪藏
- `Skills/`：Skill 真身仓——`self-built/` 自己写的（推 GitHub）、`third-party/` 下载的（只本地备份），用 `deploy_skills.py` 同步到本机加载池
- 旧文存档

【不放什么】
- 规则、契约、标准 → `02_Areas/`
- 进行中项目的产物 → `01_Projects/`
- 原样复制的项目文件 → 只引用不复制
EOF

cat > "$KB/03_Resources/Articles_收集的外部文章/_README.md" <<'EOF'
# _README Articles_收集的外部文章

【这是什么】
外部文章全文与剪藏，只读备查。原样保留，不改写、不摘编。

【放什么】
- 原文全文、网页剪藏、PDF 转出的 md
- 文件名尽量保留原标题，年份与作者写进文件或标签

【不放什么】
- 自己写的东西 → 项目里
- 摘抄笔记 → 引用原文位置即可，不单独存一份
EOF

cat > "$KB/03_Resources/Skills/_README.md" <<'EOF'
# _README Skills

【这是什么】
Skill 真身仓。一个 Skill 一个文件夹，改只在这里改；系统里那份是副本，由脚本覆盖。

【放什么】
- `self-built/`：自己写的，要推 GitHub 的放这里
- `third-party/`：下载来用的，只本地备份，不推（推了就是拿别人的仓库当你自己的公开库）
- `_示例/`：照抄用的骨架，不参与部署

【不放什么】
- 产品自带、随版本升级的能力 → 不复制进来，要用直接调
- 只读一次就丢的资料 → `03_Resources/` 别处

【怎么用】
- 新建：`cp -R _示例/hello-skill self-built/你的名字`，改 `SKILL.md` 的 name/description 与正文
- 看清单：`python3 deploy_skills.py --list`
- 同步到加载池：`python3 deploy_skills.py`（默认 `~/.agents/skills`，AI 从这里加载）

【纪律】
- 池子里那份不许手改，下次部署就被覆盖
- 项目文档引用 Skill 只写名称，路径统一用池子，不写这里的绝对路径
EOF

# 部署脚本：从本 skill 的 core/ 复制过去，新库里就能直接用
HERE="$(cd "$(dirname "$0")" && pwd)"
cp "$HERE/deploy_skills.py" "$KB/03_Resources/Skills/deploy_skills.py"
chmod +x "$KB/03_Resources/Skills/deploy_skills.py" 2>/dev/null || true

cat > "$KB/03_Resources/Skills/_示例/README.md" <<'EOF'
# _示例

不是给人用的 Skill，是给人抄的骨架。目录名以 `_` 开头，部署脚本会跳过，不会进加载池。

新建自己的 Skill：

```bash
cd 03_Resources/Skills
cp -R _示例/hello-skill self-built/你的名字
```

然后把 `SKILL.md` 里的 `name` 改成目录名、`description` 改成一句话说清"什么时候该用它"、正文换成你真正的流程。`VERSION` 第一行写版本号，改一次升一次。
EOF

cat > "$KB/03_Resources/Skills/_示例/hello-skill/SKILL.md" <<'EOF'
---
tags:
  - 类型/技能入口
  - 状态/草稿
name: hello-skill
description: 一句话说清干什么、什么时候该用、什么时候不该用。这段是 AI 决定要不要加载的唯一依据，别写宣传语。
---

# hello-skill

（换成你自己的技能名。以下四段是骨架，照这个顺序写就够用。）

## 什么时候用

- 触发场景一：用户说……、要做……
- 触发场景二：……

不适用：……

## 怎么做

1. 第一步：读什么、判断什么
2. 第二步：动手做什么，命令是什么
3. 第三步：怎么验证结果对不对

## 硬规矩

- 不许做什么（这一步最容易出事的地方）
- 数据/事实从哪来，没有就说不确定

## 交付

- 交付什么、放在哪、怎么算完成
EOF

printf 'v0.1.0\n' > "$KB/03_Resources/Skills/_示例/hello-skill/VERSION"

# ---------- 04_Archives ----------
cat > "$KB/04_Archives/_README.md" <<'EOF'
# _README 04_Archives

【这是什么】
归档区。已完结项目和历史资料，只读，不再参与新项目。

【放什么】
- 已完结项目整包：SDD 三件套 + 交付物 + `ARCHIVED.md`
- 过时资料、被新规则替代的旧版原文

【不放什么】
- 进行中项目 → `01_Projects/`
- 正在生效的规则 → `02_Areas/`
- 仍在使用的素材 → `03_Resources/`
- 没有 `ARCHIVED.md` 的零散文件 → 归档时一并补标记
EOF

# ---------- 收尾 ----------
echo "已建好：${KB}  （库名：${NAME}）"
echo
echo "目录："
( cd "$KB" && find . -type d | sort | sed 's/^/  /' )
echo
echo "文件："
( cd "$KB" && find . -type f | sort | sed 's/^/  /' )
echo
echo "接下来四步："
echo "  1. 填 02_Areas/KBDD_01 §1 使用者基线五条（不填，这套结构等于空转）"
echo "  2. 填 §2 创作与工作习惯，重点是负面清单"
echo "  3. 建第一个真项目（示例项目是母版，不要删）："
echo "     bash 01_Projects/Project_Template/new_project.sh \"项目名\""
echo "  4. 审计：bash 01_Projects/Project_Template/audit.sh"
echo "  5. 放自己的 Skill：把每个 Skill 一个文件夹放进 03_Resources/Skills/self-built/"
echo "     照 03_Resources/Skills/_示例/hello-skill/ 的写法，然后："
echo "     python3 03_Resources/Skills/deploy_skills.py --dry-run   先看"
echo "     python3 03_Resources/Skills/deploy_skills.py             再部署"
echo "     （池子默认 ~/.agents/skills，AI 从这里加载；以后所有 AI 都认这一处）"