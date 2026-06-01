---
name: gantt-updater
description: "通过飞书妙记或手动文字稿更新甘特图进度。当用户需要同步甘特图、更新项目进度、更新排期进度时使用。"
metadata:
  requires:
    bins: ["lark-cli"]
---

# Gantt Updater

> **前置条件：** 需要安装 [lark-cli](https://github.com/larksuite/cli) 并完成飞书认证（`lark-cli config init` + `lark-cli auth login --domain base --domain vc`）。

从会议纪要（飞书妙记或纯文字）提取任务进展，自动更新甘特图的状态和进度。独立、零硬编码，任何支持 lark-cli 的 AI agent 拿到本 Skill 即可使用。

---

## 触发场景

以下表述触发本 Skill：

- `同步甘特图` / `更新甘特图` / `同步进度` / `更新排期进度`
- `同步甘特图 <妙记链接>`（指定妙记）
- 用户直接贴会议纪要文字并要求更新进度
- 定时模式：每工作日 18:00 自动执行

---

## 三种输入源

1. **飞书妙记（自动）**：`vc +search` 搜当天日例会 → `vc +notes` 拉取纪要
2. **飞书妙记链接（手动）**：用户粘贴妙记 URL → `vc +notes` 拉取
3. **纯文字稿（手动）**：用户直接把会议纪要文字发过来，跳过妙记步骤

---

## 必要输入

```yaml
gantt_config:          # 由 gantt-creator 生成，必须提供
  base_token: ""
  main_table_id: ""
  log_table_id: ""
  fields: {}
source:                # 三选一
  minutes_token: ""    # 妙记 token
  minutes_url: ""      # 妙记链接
  transcript_text: ""  # 纯文字稿
options:
  search_keyword: "日例会"    # 定时模式搜索关键词
  send_im_summary: false      # 是否发送 IM 摘要
  im_receive_id: ""           # IM 接收方（chat_id 或 open_id）
project_name: ""       # 项目名称，用于汇总看板中的显示名
# summary_config 自动从 ../gantt-summary/summary-config.yaml 读取，无需手动提供
```

---

## 执行流程

1. **获取纪要内容**：根据输入源拉取或直接使用文字
2. **读取主表现有记录**：`base +record-list`
3. **LLM 提取任务进展**：按 [progress-rules.md](references/progress-rules.md) 的 Prompt 模板提取
4. **按任务名称匹配**：模糊匹配 + 负责角色辅助确认
5. **更新主表**：`base +record-upsert` 更新状态和进度
6. **追加子表日志**：`base +record-upsert` 写入进展日志
7. **同步汇总看板**：自动从 `../gantt-summary/summary-config.yaml` 读取 `summary_config`，按 `gantt-summary` 的 syncProject 逻辑同步（配置文件不存在则跳过并提示）。同步时必须全量对比源表与汇总表数据，处理人员增删（源表中删除的人要从汇总表中一并删除，新增的人要在汇总表中新增记录）
8. **发送 IM 摘要**（可选）

---

## 更新规则（关键）

- **匹配到**：更新状态 + 进度，追加子表日志
- **未匹配到**：不新增行，在子表记一条"未匹配"日志供 PM 审查
- **纪要未提及的任务**：不修改
- **手动修正保护**：PM 手动改过的进度高于 LLM 估算时不覆盖

## 截图/手动修改对比规则（关键！）

当用户提供截图或说"有更新"时，必须严格执行全量对比：

1. **先读 API 数据，再逐行与截图对比**：检查记录条数、任务名称、负责人、负责角色、开始/结束日期、关键路径、状态、进度——所有字段
2. **记录增删最优先**：截图行数 vs API 记录数不一致时，立即定位哪些记录被新增/删除/重新分配
3. **源表和汇总表必须同步**：源项目表的变更必须同步到汇总表（删人→汇总表也删，改人→汇总表也改）
4. **操作前先输出变更清单**：列出所有差异（字段 | 旧值 → 新值），让用户确认后再执行

---

## 权限

| 操作 | 所需 scope |
|------|-----------|
| 读写记录/字段 | `bitable:app` |
| 搜索会议 | `vc:meeting.search:read` |
| 获取纪要 | `vc:note:read`, `minutes:minutes:readonly` |
| 发送 IM | `im:message:send_as_bot` |

认证方式：`lark-cli auth login --domain base --domain vc`

---

## 详细规则

进度估算、状态映射、LLM Prompt、匹配逻辑、IM 模板详见 [references/progress-rules.md](references/progress-rules.md)。

---

## 参考文件

- [references/progress-rules.md](references/progress-rules.md) — 进度提取、匹配更新、Prompt 模板
- [examples.md](examples.md) — 完整输入输出示例

---

## 关联 Skill

- [`gantt-creator`](../gantt-creator/SKILL.md) — 创建项目甘特图，输出 `gantt_config`
- [`gantt-summary`](../gantt-summary/SKILL.md) — 创建跨项目汇总看板。每次更新进度后自动同步汇总看板（通过 `summary-config.yaml` 自动获取配置）
