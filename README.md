---
tags:
  - 类型/技能说明
  - 状态/定稿
---

# para-kb-starter

> 版本：v1.3.4
> 一条命令生成完整的 PARA 知识库骨架（含 Skill 真身仓与加载池部署脚本），再引导 AI 把使用者本人的规则填进去。
> 仓库：https://github.com/sala2005sala/para-kb-starter （MIT，随便拿去用）

## 安装

这是个 Skill，不是软件。装法就是把它放进 AI 的技能目录：

```bash
# 方式一：进全局技能池（推荐，之后所有项目都能用）
git clone https://github.com/sala2005sala/para-kb-starter.git ~/.agents/skills/para-kb-starter

# 方式二：已经有自己的技能目录，拷过去
cp -R para-kb-starter <你的技能目录>/
```

放好就完事，不用配置：AI 读到 `SKILL.md` 就知道什么时候该用它。之后建库只要一句「用 para-kb-starter 给我建个知识库」，或者自己跑第一步那条命令。

认 `SKILL.md`（frontmatter 里 `name` + `description`）这套约定的客户端都能直接吃：Claude Code、Cursor、Trae、豆包等。

## 解决的问题

一个人用多个 AI 工具轮着干活，每次开新对话都要重新交代一遍背景：文件放哪、说话什么调、这个项目上次定过什么。交代完，它还是会把东西建在错的地方。

这套骨架把三件事变成文件里的规则：

- **目录有归属**（PARA 四层）——一个东西只有一个正确位置
- **规则有正身**（四份契约）——改一处全库生效，不靠对话记忆
- **项目有合同**（SDD 三件套）——目标、进度、变更各归各位

## 一条命令之后，使用者手上有什么

```
我的知识库/
├── _README.md                      根目录门牌
├── AGENTS.md                       主入口：读库顺序 / 落盘四问 / 红线 / 常用命令
├── CLAUDE.md  GEMINI.md            其他 Agent 入口，只指向 AGENTS.md
├── .cursorrules  .windsurfrules    同上
├── .cursor/rules/kb.mdc            同上
├── .trae/rules/project_rules.md    同上
├── 01_Projects/
│   ├── _README.md
│   ├── Project_Template/
│   │   ├── new_project.sh          建项目：复制示例、改名、补齐三件套
│   │   └── audit.sh                审计：三件套 / 门牌 / 空壳 / 命名
│   └── 20260101_示例项目/          文件齐全的示例，也是建项目母版
│       ├── _README.md
│       ├── 00_SDD_项目主规范.md
│       ├── 01_Task_任务清单.md
│       ├── 02_ChangeLog_项目变更日志.md
│       ├── _模板/_README.md
│       └── 20260101_示例产出/
│           ├── _README.md
│           ├── assets/             放图片附件（含 .gitkeep 占位）
│           └── _tmp/               中间产物（含 .gitkeep 占位）
├── 02_Areas/                       四份契约，全是【待填】
├── 03_Resources/                   外部文章、Skill 真身仓，各带门牌
│   └── Skills/
│       ├── _README.md              门牌：放哪、怎么部署、纪律
│       ├── self-built/             自己写的（推 GitHub）
│       ├── third-party/            下载的（只本地备份）
│       ├── _示例/hello-skill/      照抄的骨架，`_` 开头不进池
│       └── deploy_skills.py        库 → 加载池，一条命令
└── 04_Archives/
```

## 三步

| 步 | 动作 | 产出 |
|---|---|---|
| 1 | `bash core/01_初始化脚本.sh <目录> "库名"` | 上面整棵树，含空目录与示例项目 |
| 2 | 按 `core/02_使用者基线二十问.md` 访谈 | 填好的全局规则（画像与规则） |
| 3 | 按 `core/03_旧资产归并流程.md` 整包归并 | 旧资料就地融进新结构，不留平行副本 |

## 外部依赖怎么管（一张表，记装过什么）

换机器最费时间的不是装东西，是想不起来原来装过什么。`02_Areas/KBDD_02` 第 3 节给一张表：

| 名称 | 类 | 干什么 | 装法 | 自查 |
|---|---|---|---|---|
| `ffmpeg`【示例】 | CLI | 视频转码、抽帧 | `brew install ffmpeg` | `ffmpeg -version` |

规则只有一条：**只记已经装了的**，没装的不写、空着。表是记录，不是待办。每行带「装法」和「自查」，换机器照装、跑自查验，不用改表。

收的就五类：CLI 装可执行文件、MCP 装一段配置、API 装协议与钥匙、UGI 装系统权限、扩展装进别人的宿主。

不收的：系统自带（`git`、`jq`）、平台自带（内置插件、沙盒运行时）、运行环境（brew、uv、npm）、系统配置（代理、PATH）、字体素材、数据语料。判断只有一句：换机器后它会不会自己回来，会就不记。

骨架自带三行【示例】给使用者看格式，可以直接删。

## Skill 怎么管（一源多目标）

骨架里不含任何 Skill 本体，只给位置、示例和一个部署脚本。

| 位置 | 作用 |
|---|---|
| `03_Resources/Skills/self-built/` | 自己写的 Skill，改只改这里，也是推 GitHub 的来源 |
| `03_Resources/Skills/third-party/` | 下载来用的，原样放着，只作备份，不推 |
| `~/.agents/skills/` | 加载池，AI 实际读的地方；纯副本，只由脚本写 |

```bash
cd 03_Resources/Skills
cp -R _示例/hello-skill self-built/我的技能        # 新建：抄骨架改名
python3 deploy_skills.py --list                   # 看库里有什么
python3 deploy_skills.py --dry-run                # 看会写什么
python3 deploy_skills.py                          # 部署，AI 才看得见
```

三条纪律：池里那份不许手改；项目文档引用 Skill 只写名称（路径统一用池子）；产品自带的能力不抄进库。

## 目录结构

```
para-kb-starter/
├── SKILL.md                     ← 入口，AI 读这个
├── README.md                    ← 本文件
├── VERSION
├── LICENSE
└── core/
    ├── 01_初始化脚本.sh          建骨架（可独立运行，不依赖 AI）
    ├── 02_使用者基线二十问.md    访谈提纲，分五组
    ├── 03_旧资产归并流程.md      七步归并法
    ├── 04_审计命令.md            审计脚本与判定标准
    ├── 05_多Agent入口说明.md     各工具入口文件的写法与新增方法
    └── deploy_skills.py          建库时复制进 03_Resources/Skills/ 的部署脚本
```

## 设计前提

- **只出结构，不出规则**。脚本不预填任何行业、地域、偏好、经验条文，全部留【待填】
- **一条命令到底**。空目录、示例项目、脚本、Agent 入口全部生成，不让使用者手工搭
- **入口只做指向**。共七份入口文件，一份正本 `AGENTS.md`，其余六份都指向它，规则正文永远只有一份
- **示例即模板**。`new_project.sh` 复制示例项目来建新项目，不另存一套模板；Skill 同理，抄 `_示例/hello-skill/`
- **一源多目标**。Skill 只在库内改，池子是副本，由脚本单向覆盖——两边各改一份，早晚不一致

## 不适用

- 多人协作、需要角色与审批的团队（没有权限模型）
- 纯临时记事（直接建文件夹更快）
- 已经有一套知识库、只想改其中某个项目（改那个项目就行，不用重建）

## 已知限制

- **空目录靠 .gitkeep 保命**：`assets/`、`_tmp/` 里各放了一个 `.gitkeep`，git 克隆回来不会丢；不用 git 的人可以忽略这个文件
- **示例项目是母版，不能删**：`new_project.sh` 复制它来建项目，删了就没母版；真删了要从别的项目复制一份改回 `20260101_示例项目`
- **改名只替换三处**：`示例项目`、`示例产出`、`20260101`。项目名里带 `&` 已做转义，带斜杠会被拦住
- **没有卸载命令**：建完想重来，自己删目录再跑一次
- **审计只查结构**：三件套 / 门牌 / 空壳 / 命名，不查内容质量、不查双链是否有效；`.gitkeep` 不计入空壳
- **部署脚本不猜路径**：默认池是 `~/.agents/skills`，其他 AI 用 `--target` 指定；池子里多出来的目录只报告不删除

## 许可

MIT，见 `LICENSE`。想改成自己的一套，直接 fork，不用问。

## 更新

本仓库由作者的本地库推送，一次提交对应一个 `VERSION`。要拿最新版，`git pull` 或重新 clone 覆盖即可；建库脚本不依赖版本状态，重复跑会拒绝非空目录。
