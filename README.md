# Gantt Skills

一组 [Cursor](https://cursor.com/) AI Agent Skills，帮助团队从研发分工方案一键创建飞书甘特图，并自动生成跨项目的人员资源汇总看板。

## 功能

| Skill | 用途 |
|-------|------|
| **gantt-creator** | 从任意格式的分工方案（文字/表格/图片）自动创建飞书多维表格甘特图 |
| **gantt-updater** | 通过飞书妙记或会议纪要文字自动更新甘特图进度 |
| **gantt-summary** | 创建跨项目人员资源汇总看板，按角色和负责人分组查看所有项目排期 |

### 分工表模板

为了让生成的甘特图更规范准确，建议研发使用标准模板填写分工方案：**[task-template.md](docs/task-template.md)**

### 工作流程

```
分工方案 ──→ gantt-creator ──→ 项目甘特图
                  │                  │
                  │                  ▼
                  │           gantt-updater（进度更新）
                  │                  │
                  ▼                  ▼
            gantt-summary ◀── 自动同步数据
                  │
                  ▼
           人员资源汇总看板
```

## 快速开始

### 前置依赖

- [Node.js](https://nodejs.org/) (v16+)
- [Cursor IDE](https://cursor.com/)
- 飞书账号

### 安装

**方式一：一键安装（推荐）**

```bash
git clone https://github.com/wuyihale/gantt-skills.git
cd gantt-skills

# macOS / Linux
chmod +x install.sh && ./install.sh

# Windows (PowerShell)
.\install.ps1
```

安装脚本会自动：
- 安装 [lark-cli](https://github.com/larksuite/cli)
- 将三个 Skill 复制到 `~/.cursor/skills/`

**方式二：让 Agent 帮你安装**

把项目中的 `skills/` 文件夹拖进 Cursor 聊天窗口，对 Agent 说：

> 帮我安装飞书 CLI 工具（项目地址：https://github.com/larksuite/cli），然后把这三个 skill 安装到本地，最后帮我完成飞书认证

### 飞书配置

安装完成后，在终端执行：

```bash
# 1. 配置飞书应用
lark-cli config init --new

# 2. 登录飞书用户身份
lark-cli auth login --domain base
```

### 首次使用

打开 Cursor，对 Agent 说：

1. **创建汇总看板**（仅需一次）：

   > 帮我创建一个人员资源汇总看板

   这会创建飞书多维表格并自动生成 `summary-config.yaml` 配置文件。

2. **创建项目甘特图**：

   > 帮我创建一个甘特图，以下是分工方案：
   >
   > 用户系统（W1-W2）：
   > - 后端：用户注册登录接口，6/2-6/6
   > - 前端：登录注册页面，6/5-6/10

3. **更新进度**：

   > 同步甘特图

4. **刷新汇总看板**：

   > 刷新汇总看板

## 项目结构

```
gantt-skills/
├── README.md
├── LICENSE
├── install.sh              # macOS/Linux 安装脚本
├── install.ps1             # Windows 安装脚本
├── skills/
│   ├── gantt-creator/      # 创建项目甘特图
│   ├── gantt-updater/      # 更新进度
│   └── gantt-summary/      # 人员资源汇总看板
└── docs/
    └── tutorial.md         # 详细使用教程
```

## 常见问题

### 创建甘特图时报错「summary_config 找不到」

你还没有创建汇总看板。先对 Agent 说「帮我创建一个人员资源汇总看板」，完成后再创建项目甘特图。

### 分工方案支持哪些格式？

支持纯文字、Markdown 表格、截图、飞书文档链接等任意格式，Agent 会自动识别并提取任务信息。

### 多个团队成员可以共用一个汇总看板吗？

可以。第一个人创建汇总看板后，把生成的 `summary-config.yaml` 文件分发给其他成员放到 `~/.cursor/skills/gantt-summary/` 目录下即可。

### 我不用 Cursor，能使用这些 Skill 吗？

这些 Skill 基于 Markdown 格式定义，理论上可以适配任何支持 lark-cli 的 AI Agent 平台。核心逻辑和命令序列在 `references/` 目录中有完整描述。

## 贡献

欢迎提交 Issue 和 Pull Request。

## 许可证

[MIT](LICENSE)
