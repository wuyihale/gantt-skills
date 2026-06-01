# 甘特图 Skill 使用教程

## 概述

本文档介绍三个 AI Agent Skill 的接入和使用方法，帮助团队成员快速创建项目甘特图，并自动汇总到团队人员资源看板。

**需要的 Skill 文件：**

- **gantt-creator** — 从分工方案一键创建项目甘特图
- **gantt-updater** — 通过会议纪要自动更新进度
- **gantt-summary** — 跨项目人员资源汇总看板

---

## 一、接入步骤

### 最简单的方式：一句话搞定

把下面这段话直接发给你的 Cursor Agent：

> 帮我安装飞书 CLI 工具（项目地址：https://github.com/larksuite/cli），然后把附件里的 gantt-creator、gantt-updater 和 gantt-summary 三个 skill 安装到本地，最后帮我完成飞书认证

Agent 会自动完成 npm 安装、skill 文件放置、应用配置和用户认证，全程你只需要点一下授权链接。

如果你想了解每一步的细节，或者 Agent 执行中遇到问题，可以参考以下手动步骤。

---

### 手动步骤 1：获取 Skill 文件

**方式 A：使用安装脚本**

```bash
git clone https://github.com/linmf2/gantt-skills.git
cd gantt-skills

# macOS / Linux
chmod +x install.sh && ./install.sh

# Windows (PowerShell)
.\install.ps1
```

**方式 B：让 Agent 帮你安装**

把 `skills/` 文件夹下的三个子文件夹拖进 Cursor 聊天窗口，对 Agent 说：

> 帮我把这三个 skill 安装到本地

Agent 会自动复制到正确的目录。

**方式 C：手动放置**

将三个文件夹复制到你本地的 Cursor Skills 目录：

| 系统 | 路径 |
|------|------|
| Windows | `C:\Users\<你的用户名>\.cursor\skills\` |
| macOS | `~/.cursor/skills/` |

放置后目录结构应如下：

```
.cursor/skills/
├── gantt-creator/
│   ├── SKILL.md
│   ├── references/
│   │   └── gantt-schema.md
│   └── examples.md
├── gantt-updater/
│   ├── SKILL.md
│   ├── references/
│   │   └── progress-rules.md
│   └── examples.md
└── gantt-summary/
    ├── SKILL.md
    ├── summary-config.yaml   ← 首次使用时自动生成
    ├── references/
    │   └── summary-schema.md
    └── examples.md
```

### 手动步骤 2：安装 lark-cli

需要先有 Node.js 环境，然后通过 npm 全局安装：

```bash
npm install -g @larksuite/cli
```

安装完成后验证：

```bash
lark-cli --version
```

如果输出版本号（如 1.0.0）说明安装成功。

### 手动步骤 3：应用配置

首次使用需要完成飞书应用配置：

```bash
lark-cli config init --new
```

按提示打开链接完成应用授权。

### 手动步骤 4：飞书认证

完成应用配置后，需要登录飞书用户身份：

```bash
lark-cli auth login --domain base
```

按提示完成浏览器授权即可。

完成以上步骤，你就可以开始使用了！

---

## 二、gantt-creator — 创建项目甘特图

### 功能

从任意格式的研发分工方案（文字、表格、图片），一键创建飞书多维表格甘特图。

自动完成：
- 从团队花名册读取成员信息，自动补全负责人和角色
- 创建标准化的甘特图（按角色→人两级分组）
- 注册到团队汇总看板并同步人员资源数据

### 使用方法

直接告诉 Agent 你要创建甘特图，然后贴上分工方案即可。

**示例对话：**

> 帮我创建一个甘特图，以下是分工方案：
>
> 用户系统（W1-W2）：
> - 后端：用户注册登录接口，6/2-6/6，关键路径
> - 前端：登录注册页面，6/5-6/10
>
> 测试（W3）：
> - 测试：集成测试，6/16-6/20

### 支持的输入格式

| 格式 | 说明 |
|------|------|
| 纯文字 | 直接粘贴分工描述 |
| 表格 | Markdown 表格或截图 |
| 图片 | 截图中的排期表，Agent 会自动识别 |
| 飞书文档链接 | 包含分工方案的飞书文档 |

### 创建完成后

Agent 会输出：

1. **甘特图链接** — 直接点击打开飞书多维表格
2. **gantt_config** — 项目配置信息（YAML 格式），后续更新进度时需要

> **请保存 gantt_config！**
>
> 创建完成后输出的 `gantt_config` 包含项目的所有 ID 信息，后续如需更新进度会用到。建议保存到项目文档中。

### 注意事项

- **角色名称**会自动使用团队花名册中的原始角色名，不需要手动指定
- 如果分工方案中只写了角色没写人名，且该角色有多人，Agent 会让你确认由谁负责
- 创建完成后会**自动注册**到团队汇总看板，无需额外操作

---

## 三、gantt-updater — 更新项目进度

### 功能

通过飞书妙记或手动文字稿，自动更新甘特图的状态和进度。

### 使用方法

**自动搜索当天会议纪要：**

> 同步甘特图

**粘贴妙记链接：**

> 同步甘特图 https://xxx.feishu.cn/minutes/xxx

**直接贴会议纪要文字：**

> 更新进度，以下是今天的进展：
> - 用户注册接口已完成，进入联调
> - 登录页面完成 80%
> - 集成测试环境搭建中

---

## 四、gantt-summary — 人员资源汇总看板

### 功能

跨项目的人员资源汇总看板，按「角色→人」两级分组显示甘特图，一眼看到每个人参与了哪些项目、各项目进度如何。

### 首次创建

对 Agent 说：

> 帮我创建一个人员资源汇总看板

创建后会自动生成 `summary-config.yaml` 配置文件。

### 刷新汇总看板

如果需要手动刷新所有项目的数据，对 Agent 说：

> 刷新汇总看板

Agent 会自动拉取所有已注册项目的最新数据并更新汇总表。

### 团队共享

第一个人创建汇总看板后，把 `~/.cursor/skills/gantt-summary/summary-config.yaml` 文件分发给其他成员，放到相同位置即可共享同一个汇总看板。

---

## 五、团队花名册维护

团队花名册存储在汇总看板的子表中，记录了每位成员的姓名和角色。新成员入职或角色变更时需要更新。

| 字段 | 说明 |
|------|------|
| 姓名 | 成员姓名 |
| 角色 | 如 AI全栈工程师、AI设计师、PM Builder、AI原生测试工程师 |
| 状态 | 在职 / 离职 |

---

## 六、常见问题

### Q: 我只有 gantt-creator，没有 gantt-summary 可以吗？

不行。`gantt-creator` 需要从 `gantt-summary/summary-config.yaml` 读取汇总看板的配置信息。但你不需要了解 `gantt-summary` 的其他内容，只要确保文件夹存在即可。

### Q: 创建甘特图时报错「summary_config 找不到」？

检查 `~/.cursor/skills/gantt-summary/summary-config.yaml` 文件是否存在。如果不存在，先对 Agent 说「帮我创建一个人员资源汇总看板」。

### Q: 分工方案中的人名不在花名册里怎么办？

Agent 会提示你确认。如果是新成员，请在汇总看板的「团队花名册」子表中添加。

### Q: 创建完甘特图后，汇总看板会自动更新吗？

会。`gantt-creator` 在创建完成后会自动同步数据到汇总看板。

### Q: 我想修改甘特图中的任务进度怎么办？

可以直接在飞书多维表格中手动修改。修改后如需同步到汇总看板，让 Agent「刷新汇总看板」即可。

### Q: 我不用 Cursor，能使用吗？

这些 Skill 基于 Markdown 格式定义，理论上可以适配任何支持 lark-cli 的 AI Agent 平台。核心逻辑和命令序列在各 Skill 的 `references/` 目录中有完整描述。
