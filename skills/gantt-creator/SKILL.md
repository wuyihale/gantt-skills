---
name: gantt-creator
description: "从项目研发分工方案自动创建飞书多维表格甘特图。当用户需要创建项目甘特图、排期表、生成研发排期看板时使用。"
metadata:
  requires:
    bins: ["lark-cli"]
---

# Gantt Creator

> **前置条件：** 需要安装 [lark-cli](https://github.com/larksuite/cli) 并完成飞书认证（`lark-cli config init` + `lark-cli auth login --domain base`）。

从任意格式的研发分工方案，一键创建飞书多维表格甘特图。独立、零硬编码，任何支持 lark-cli 的 AI agent 拿到本 Skill 即可使用。

---

## 触发场景

用户提供项目的研发分工方案（文字、表格、飞书文档链接、图片），希望生成甘特图。

典型表述：
- `帮我创建一个甘特图`
- `根据这个分工方案生成排期表`
- `把这个研发计划做成甘特图`

---

## 输入

1. **分工方案**（必需）：用户以任意形式提供。无固定格式要求，支持文字、表格、飞书文档链接、图片中的表格等。

> **`summary_config` 自动读取**：从 `../gantt-summary/summary-config.yaml` 自动加载汇总看板配置。如果文件不存在，提示用户先运行 `gantt-summary` 的 `createSummary` 创建汇总看板。
>
> **团队花名册自动获取**：从 `summary_config` 的花名册子表自动读取在职成员，构建人名-角色映射，用于双向补全负责人和负责角色。如花名册为空或不全，提示用户先在汇总看板中维护花名册。

---

## 执行流程

1. **加载 summary_config**：从 `../gantt-summary/summary-config.yaml` 读取汇总看板配置（文件不存在则中止并提示）
2. **读取花名册**：`base +record-list` 从花名册子表读取在职成员，构建人名-角色映射
3. **解析输入**：用 LLM 从分工方案 + 团队花名册中提取结构化任务列表（任务名、负责人、负责角色、开始/结束日期、是否关键路径）。Prompt 模板见 [gantt-schema.md § 5](references/gantt-schema.md)。
   - 花名册双向补全：方案中只有角色时查花名册填人名，只有人名时查花名册填角色
   - 一个角色对应多人且方案未指定时，向用户确认具体由谁负责
4. **确认任务清单**：向用户展示提取结果（含补全的负责人/角色），确认后再创建
5. **创建多维表格**：`base +base-create --name "<项目名>排期"`
6. **创建标准字段**：按 [gantt-schema.md § 1](references/gantt-schema.md) 定义的 9 个字段逐个创建
7. **创建甘特图视图**：`base +view-create`（type=gantt），配置 timebar 和按「负责角色→负责人」两级分组
8. **批量写入任务记录**：逐条 `base +record-upsert`，默认状态 = 待启动，进度 = 0%
9. **创建进展日志子表**：按 [gantt-schema.md § 2](references/gantt-schema.md) 的子表定义创建
10. **注册到汇总看板**：将项目 config 写入汇总看板的项目注册表（强制执行）
11. **同步汇总看板**：按 `gantt-summary` 的 syncProject 逻辑，将新项目的数据按负责人聚合后写入汇总表，确保人员资源看板立即可见
12. **输出结果**：返回甘特图链接 + `gantt_config` YAML

---

## 输出

创建完成后**必须**将以下 `gantt_config` 完整输出给用户，供后续 `gantt-updater` Skill 使用：

```yaml
gantt_config:
  base_token: "<创建后获得>"
  base_url: "<创建后获得>"
  main_table_id: "<创建后获得>"
  main_table_name: "研发排期"
  log_table_id: "<创建后获得>"
  log_table_name: "进展日志"
  gantt_view_id: "<创建后获得>"
  fields:
    task_name: "任务名称"
    assignee: "负责人"
    role: "负责角色"
    week: "周次"
    start_date: "开始日期"
    end_date: "结束日期"
    critical_path: "是否关键路径"
    status: "当前状态"
    progress: "完成进度"
```

---

## 权限

| 操作 | 所需 scope |
|------|-----------|
| 创建多维表格 | `bitable:app` |
| 读写记录/字段 | `bitable:app` |

认证方式：`lark-cli auth login --domain base`

---

## 参考文件

- [references/gantt-schema.md](references/gantt-schema.md) — 字段定义、视图配置、创建命令序列、LLM Prompt
- [examples.md](examples.md) — 完整输入输出示例

---

## 关联 Skill

- [`gantt-updater`](../gantt-updater/SKILL.md) — 通过会议纪要持续更新进度
- [`gantt-summary`](../gantt-summary/SKILL.md) — 创建跨项目人员资源汇总看板，按人查看所有项目排期
