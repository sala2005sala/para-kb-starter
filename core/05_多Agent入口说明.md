---
tags:
  - 类型/模板
  - 状态/定稿
---

# 多 Agent 入口说明

不同 AI 工具认不同的入口文件名。做法只有一条：**一份正本，其余全部指向它。**

## 已生成的入口

| 文件 | 谁读它 |
|---|---|
| `AGENTS.md` | Codex、以及多数支持 Agent 约定的工具。**正本在这里** |
| `CLAUDE.md` | Claude Code |
| `GEMINI.md` | Gemini CLI |
| `.cursorrules` | Cursor（旧版规则文件位置） |
| `.cursor/rules/kb.mdc` | Cursor（新版 rules 目录，`alwaysApply: true`） |
| `.windsurfrules` | Windsurf |
| `.trae/rules/project_rules.md` | Trae |

除 `AGENTS.md` 外，其余六份都只有十几行：说明自己是谁、让对方去读 `AGENTS.md`、列出五步读库顺序。**不复制任何规则正文。**

## 为什么不把规则复制进每个入口

同一个规则写两处，早晚会不一致；不一致之后，AI 按哪一处执行就成了随机事件。入口文件只负责把人送到正本门口。

## 新增一个工具

三步：

1. 在对应位置建文件（多数工具是根目录的固定文件名，或 `.某工具/rules/` 目录）
2. 内容照抄现有入口的结构：一句话说明 + 「请先读 AGENTS.md」 + 五步列表
3. 在架构契约的「多 Agent 入口」一节补一行

## 不加也没关系

只用一个工具的人，其余入口文件留着不影响任何事。它们各自只有十几行，不占上下文。