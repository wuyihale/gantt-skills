---
name: gantt-summary
description: "创建跨项目人员资源汇总看板，从多个项目甘特图同步数据，按人查看所有项目排期和忙闲状态。"
metadata:
  requires:
    bins: ["lark-cli"]
---

# Gantt Summary

> **前置条件：** 需要安装 [lark-cli](https://github.com/larksuite/cli) 并完成飞书认证（`lark-cli config init` + `lark-cli auth login --domain base`）。

创建跨项目人员资源汇总看板。将多个项目甘特图的数据按「负责人」聚合，生成一张甘特图，让管理者一眼看到每个人的项目排期和忙闲状态。

---

## 触发场景

用户需要查看跨项目的人员资源分配，了解每个人参与了哪些项目、各项目进度如何、何时可用。

典型表述：
- `创建一个人员资源看板`
- `我想看每个人的项目排期`
- `帮我做一个跨项目的汇总甘特图`
- `同步项目 A 的数据到汇总看板`
- `刷新汇总看板` / `同步所有项目`

---

## 三个 Job

### Job 1: createSummary — 创建汇总看板

**输入**：看板名称（如 `"团队资源看板"`）

**执行流程**：

1. 创建 Base：`base +base-create --name "<看板名称>"`
2. 获取默认表 + 重命名为 `"人员资源汇总"`
3. 创建 7 个标准字段（见 [summary-schema.md § 1](references/summary-schema.md)）
4. 创建甘特图视图：type=gantt，按「负责角色→负责人」两级分组
5. 配置 timebar：开始日期~结束日期，title=项目名称
6. 创建「项目注册表」子表（见 [summary-schema.md § 2](references/summary-schema.md)）
7. 创建「团队花名册」子表（见 [summary-schema.md § 3](references/summary-schema.md)）

**输出**：
- 将 `summary_config` 自动写入 Skill 目录下的 `summary-config.yaml` 文件（路径：`<本Skill目录>/summary-config.yaml`），供 `gantt-creator` 和 `gantt-updater` 自动读取
- 同时在对话中输出 YAML 内容供用户确认

```yaml
# 自动写入到 <gantt-summary Skill 目录>/summary-config.yaml
summary_config:
  base_token: "<创建后获得>"
  base_url: "<创建后获得>"
  table_id: "<创建后获得>"
  table_name: "人员资源汇总"
  registry_table_id: "<创建后获得>"
  registry_table_name: "项目注册表"
  roster_table_id: "<创建后获得>"
  roster_table_name: "团队花名册"
  gantt_view_id: "<创建后获得>"
  fields:
    project_name: "项目名称"
    assignee: "负责人"
    role: "负责角色"
    start_date: "开始日期"
    end_date: "结束日期"
    progress: "项目进度"
    status: "项目状态"
```

---

### Job 2: syncProject — 从项目甘特图同步到汇总看板

**输入**：
- `gantt_config`：某个项目的甘特图配置（由 `gantt-creator` 生成）
- `project_name`：项目名称（用于汇总表中的显示名）

> `summary_config` 自动从 `<本Skill目录>/summary-config.yaml` 读取，无需手动提供。

**执行流程**：

1. 读取项目主表所有记录：`base +record-list`
2. 按「负责人」聚合数据（聚合逻辑见 [summary-schema.md § 5](references/summary-schema.md)）
3. 对每个负责人，在汇总表中 upsert 一行记录
4. 如果项目注册表中没有该项目，自动注册

**聚合规则**：
- 开始日期 = 该人在该项目中所有任务的 MIN(开始日期)
- 结束日期 = 该人在该项目中所有任务的 MAX(结束日期)
- 项目进度 = 该人在该项目中所有任务的 AVG(完成进度)
- 项目状态 = 所有已完成→已完成；有阻塞→已阻塞；有进行中→进行中；否则→待启动

**幂等性**：同一项目+同一负责人在汇总表中只有一行。重复同步时更新已有记录，不新增。匹配方式：先 `base +record-list` 读取汇总表，按「项目名称」+「负责人」查找已有 record_id。

**全量对比与清理（关键！）**：
- 同步时必须将源项目的最新数据与汇总表中该项目的已有记录做**全量对比**
- 如果汇总表中某条记录的「负责人」在源项目中已不存在（被删除或重新分配），必须**删除该汇总记录**
- 如果源项目中出现新的负责人，必须在汇总表中**新增记录**
- 对比范围：记录条数、负责人、负责角色、开始/结束日期、进度、状态——所有字段都要检查，不能只看状态和进度

---

### Job 3: refreshAll — 一键刷新所有项目

**输入**：无需任何输入（`summary_config` 自动从配置文件读取）

**执行流程**：

1. 从 `<本Skill目录>/summary-config.yaml` 读取 `summary_config`
2. 读取项目注册表中所有「状态=启用」的记录
3. 对每个项目，使用注册表中的 `base_token` 和 `table_id` 执行 syncProject 逻辑（含全量对比与清理）
4. 输出刷新报告（每个项目的同步结果汇总，需明确列出新增/更新/删除的记录）

**典型表述**：
- `刷新汇总看板`
- `同步所有项目到汇总看板`

用户无需提供任何配置，直接说"刷新汇总看板"即可。

---

## 权限

| 操作 | 所需 scope |
|------|-----------|
| 创建多维表格 | `bitable:app` |
| 读写记录/字段 | `bitable:app` |

认证方式：`lark-cli auth login --domain base`

---

## 参考文件

- [references/summary-schema.md](references/summary-schema.md) — 字段定义、聚合逻辑、命令序列
- [examples.md](examples.md) — 完整输入输出示例

---

## 关联 Skill

- [`gantt-creator`](../gantt-creator/SKILL.md) — 创建项目甘特图（含「负责人」字段），输出 `gantt_config`，可自动注册到项目注册表
- [`gantt-updater`](../gantt-updater/SKILL.md) — 更新项目进度后可自动触发 syncProject
