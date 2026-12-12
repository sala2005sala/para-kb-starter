---
name: para-kb-starter
description: 一条命令生成完整的 PARA 知识库骨架——四层目录、门牌、七份入口文件（1 正本 + 6 指向）、四份契约占位、示例项目、建项目与审计脚本；再引导 AI 把使用者本人的规则填进去、把旧资料归并进来。Use when the user wants to set up a knowledge base for AI collaboration, replicate a PARA/contract-style vault, or migrate existing notes into such a structure. Do not use for editing content inside an existing project, or for team permission and approval systems.
---

# PARA KB Starter

让一个人 + 多个 AI 共用一个知识库：AI 进库不用重新交代背景，换工具不用重讲规则。

产出的是**空框架**。骨架里没有任何人的偏好、行业信息或经验条文——所有具体规则由使用者本人说、AI 现场写。

## 一条命令拿到什么

| 拿到 | 说明 |
|---|---|
| 四层目录 | `01_Projects` / `02_Areas` / `03_Resources` / `04_Archives`，空目录一并建好 |
| 每层门牌 | 每个目录一份 `_README.md`，写清放什么、不放什么 |
| 七份入口文件 | `AGENTS.md` 为正本；`CLAUDE.md`、`GEMINI.md`、`.cursorrules`、`.cursor/rules/`、`.windsurfrules`、`.trae/rules/` 六份只指向它 |
| 四份契约 | 架构 / 全局规则 / 参考索引 / 变更日志，全是【待填】空架 |
| 一个示例项目 | `01_Projects/20260101_示例项目/`：三件套 + `_模板/` + 产出目录 + `assets/` + `_tmp/`，文件全部到位 |
| 两个脚本 | `new_project.sh` 建项目、`audit.sh` 结构审计 |

## 三步

1. **建骨架** — `bash core/01_初始化脚本.sh <目标目录> "库名"`
2. **填规则** — 按 `core/02_使用者基线二十问.md` 访谈，答案写进全局规则的【待填】处
3. **归旧资产** — 按 `core/03_旧资产归并流程.md` 把旧笔记、旧规则、旧项目目录就地融进来

## 执行

### 第一步：建骨架

在 skill 目录下执行：

```bash
bash core/01_初始化脚本.sh <目标目录> "库名"
```

（不在 skill 目录时，用脚本的绝对路径调用，参数不变。）

- 目标目录须不存在或为空，否则脚本中止，不覆盖任何东西
- 每个文件里都有【待填】，脚本不预填任何内容
- 跑完打印目录树、文件清单与四步清单，照清单走
- **不要让使用者手工建目录**：入口文件、示例项目、两个脚本、连 .gitkeep 占位都已生成

### 第二步：填规则

先读 `core/02_使用者基线二十问.md`，一次问 3–5 个、分组问，不要一口气念二十条。

- 用使用者的原话，不替他润色成"专业表述"
- 答不上来的留【待填】，不猜、不填示范值
- 写完让使用者过一遍：有没有写错、有没有他其实不认的

### 第三步：归旧资产

见 `core/03_旧资产归并流程.md`。核心只有一条：**就地融进现有结构**，不在旁边另起一套并排存放。

## 多 Agent 入口

入口文件只做指向，规则正文只有一份。用户用到别的工具时，按 `core/05_多Agent入口说明.md` 加一行入口，不要复制规则。

## 约束

- **不预置个人内容**：任何行业、地域、偏好、经验条文都不写进骨架，一律留【待填】
- **不替使用者拍板规则**：拿不准就问，不拿通用最佳实践冒充他的规矩
- **不改结构**：四层 PARA、四份契约的编号与职责是骨架的一部分，使用者要改，先说明代价
- **不建团队体系**：这套没有角色、审批、权限模型，多人协作用例不适用

## 交付

- 建完在库根目录跑 `bash 01_Projects/Project_Template/audit.sh`，把输出贴给使用者
- 交付时说明：现在拿到的是空框架，规则随项目累积，不是一份现成答案