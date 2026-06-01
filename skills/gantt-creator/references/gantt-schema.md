# 甘特图 Schema 规范

本文档定义甘特图创建使用的标准字段、视图配置和完整命令序列。

## 1. 主表：研发排期

### 1.1 标准字段定义（9 个）

按以下顺序创建。第 1 个字段用于更新系统默认首列（`+table-create --fields` 的第一个元素）。

| # | 字段名 | type | 说明 | JSON |
|---|--------|------|------|------|
| 1 | 任务名称 | text | 主标题列 | `{"type":"text","name":"任务名称"}` |
| 2 | 负责人 | select | 具体人名，用于汇总看板 | 见下方 |
| 3 | 负责角色 | select | 前端/后端/测试/PM 等 | 见下方 |
| 4 | 周次 | select | W1/W2/W3... | 见下方 |
| 5 | 开始日期 | datetime | 甘特图起始时间 | `{"type":"datetime","name":"开始日期","style":{"format":"yyyy-MM-dd"}}` |
| 6 | 结束日期 | datetime | 甘特图结束时间 | `{"type":"datetime","name":"结束日期","style":{"format":"yyyy-MM-dd"}}` |
| 7 | 是否关键路径 | select | 标记关键路径任务 | 见下方 |
| 8 | 当前状态 | select | 四种状态 | 见下方 |
| 9 | 完成进度 | number | 进度条样式 | `{"type":"number","name":"完成进度","style":{"type":"progress","percentage":true,"color":"Blue"}}` |

### 1.2 select 字段完整 JSON

**负责人**（动态生成：从用户分工方案中提取具体人名）

```json
{
  "type": "select",
  "name": "负责人",
  "multiple": false,
  "options": [
    {"name": "张三", "hue": "Blue", "lightness": "Light"},
    {"name": "李四", "hue": "Green", "lightness": "Light"},
    {"name": "王五", "hue": "Orange", "lightness": "Light"}
  ]
}
```

> 以上为示例，实际选项从用户提供的分工方案中动态提取具体人名。如果分工方案中没有具体人名（只有角色），则跳过此字段或提示用户补充。

**负责角色**（动态生成：从用户分工方案中提取所有角色，自动赋色）

```json
{
  "type": "select",
  "name": "负责角色",
  "multiple": false,
  "options": [
    {"name": "前端", "hue": "Blue", "lightness": "Light"},
    {"name": "后端", "hue": "Green", "lightness": "Light"},
    {"name": "测试", "hue": "Orange", "lightness": "Light"},
    {"name": "PM", "hue": "Purple", "lightness": "Light"}
  ]
}
```

> 以上为示例，实际选项从用户提供的分工方案中动态提取。可用色值：Red, Orange, Yellow, Lime, Green, Turquoise, Wathet, Blue, Carmine, Purple, Gray。

**周次**（动态生成：根据项目时间跨度计算周数）

```json
{
  "type": "select",
  "name": "周次",
  "multiple": false,
  "options": [
    {"name": "W1", "hue": "Blue", "lightness": "Lighter"},
    {"name": "W2", "hue": "Green", "lightness": "Lighter"},
    {"name": "W3", "hue": "Orange", "lightness": "Lighter"},
    {"name": "W4", "hue": "Purple", "lightness": "Lighter"}
  ]
}
```

**是否关键路径**

```json
{
  "type": "select",
  "name": "是否关键路径",
  "multiple": false,
  "options": [
    {"name": "是", "hue": "Red", "lightness": "Light"},
    {"name": "否", "hue": "Gray", "lightness": "Lighter"}
  ]
}
```

**当前状态**

```json
{
  "type": "select",
  "name": "当前状态",
  "multiple": false,
  "options": [
    {"name": "待启动", "hue": "Gray", "lightness": "Light"},
    {"name": "进行中", "hue": "Green", "lightness": "Light"},
    {"name": "已阻塞", "hue": "Red", "lightness": "Light"},
    {"name": "已完成", "hue": "Blue", "lightness": "Light"}
  ]
}
```

---

## 2. 子表：进展日志

用于记录每次进度更新的详细日志，供 `gantt-updater` Skill 使用。

### 2.1 字段定义（5 个）

| # | 字段名 | type | 说明 | JSON |
|---|--------|------|------|------|
| 1 | 日志标题 | text | 首列，占位用 | `{"type":"text","name":"日志标题"}` |
| 2 | 关联任务 | link | 关联主表记录 | `{"type":"link","name":"关联任务","link_table":"研发排期","bidirectional":false}` |
| 3 | 日期 | datetime | 更新日期 | `{"type":"datetime","name":"日期","style":{"format":"yyyy-MM-dd"}}` |
| 4 | 进展摘要 | text | 本次进展描述 | `{"type":"text","name":"进展摘要"}` |
| 5 | 纪要来源 | text | 妙记链接或"手动输入" | `{"type":"text","name":"纪要来源","style":{"type":"url"}}` |

---

## 3. 甘特图视图配置

### 3.1 创建甘特视图

```bash
lark-cli base +view-create \
  --base-token <BASE_TOKEN> \
  --table-id <TABLE_ID> \
  --json '{"name":"甘特图","type":"gantt"}'
```

### 3.2 配置时间轴（timebar）

创建甘特视图后，必须配置 timebar 才能显示时间条：

```bash
lark-cli base +view-set-timebar \
  --base-token <BASE_TOKEN> \
  --table-id <TABLE_ID> \
  --view-id <GANTT_VIEW_ID> \
  --json '{"start_time":"开始日期","end_time":"结束日期","title":"任务名称"}'
```

### 3.3 配置分组（按角色→负责人两级分组）

甘特图必须按「负责角色→负责人」两级分组，先按角色分区，同角色下再按人细分：

```bash
lark-cli base +view-set-group \
  --base-token <BASE_TOKEN> \
  --table-id <TABLE_ID> \
  --view-id <GANTT_VIEW_ID> \
  --json '[{"field":"负责角色","desc":false},{"field":"负责人","desc":false}]'
```

---

## 4. 完整创建命令序列

以下为完整执行序列。所有命令串行执行。

### 步骤 0：加载 summary_config + 读取团队花名册

从 `../gantt-summary/summary-config.yaml` 自动读取 `summary_config`（文件不存在则中止，提示用户先运行 `gantt-summary createSummary`）。

然后从花名册子表读取团队成员：

```bash
lark-cli base +record-list --as user \
  --base-token <summary_config.base_token> --table-id <summary_config.roster_table_id>
```

筛选「状态=在职」的记录，构建映射表并注入 LLM Prompt 的 `{TEAM_ROSTER}` 变量：

```
张三: 后端
李四: 前端
王五: 测试
```

如花名册为空，提示用户先在汇总看板中维护团队花名册。

### 步骤 1：创建 Base

```bash
lark-cli base +base-create --as user --name "<项目名>排期"
```

记录返回的 `base_token` 和 `url`。

### 步骤 2：获取默认表信息

```bash
lark-cli base +table-list --as user --base-token <BASE_TOKEN>
```

记录默认表的 `table_id`。

### 步骤 3：重命名默认表

```bash
lark-cli base +table-update --as user --base-token <BASE_TOKEN> --table-id <TABLE_ID> --name "研发排期"
```

### 步骤 4：创建字段

依次创建 9 个字段。第一个字段（任务名称）用 `+field-update` 更新默认首列，其余用 `+field-create`。

```bash
# 先获取默认首列 field_id
lark-cli base +field-list --as user --base-token <BASE_TOKEN> --table-id <TABLE_ID>

# 更新首列为"任务名称"
lark-cli base +field-update --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --field-id <DEFAULT_FIELD_ID> \
  --json '{"type":"text","name":"任务名称"}'

# 创建其余 8 个字段（逐个执行）
lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '<负责人 JSON>'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '<负责角色 JSON>'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '<周次 JSON>'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"datetime","name":"开始日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"datetime","name":"结束日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"select","name":"是否关键路径","multiple":false,"options":[{"name":"是","hue":"Red","lightness":"Light"},{"name":"否","hue":"Gray","lightness":"Lighter"}]}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"select","name":"当前状态","multiple":false,"options":[{"name":"待启动","hue":"Gray","lightness":"Light"},{"name":"进行中","hue":"Green","lightness":"Light"},{"name":"已阻塞","hue":"Red","lightness":"Light"},{"name":"已完成","hue":"Blue","lightness":"Light"}]}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"number","name":"完成进度","style":{"type":"progress","percentage":true,"color":"Blue"}}'
```

### 步骤 5：创建甘特图视图 + 配置 timebar + 分组

```bash
lark-cli base +view-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"name":"甘特图","type":"gantt"}'

# 用返回的 view_id 配置 timebar
lark-cli base +view-set-timebar --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --view-id <GANTT_VIEW_ID> \
  --json '{"start_time":"开始日期","end_time":"结束日期","title":"任务名称"}'

# 按角色→负责人两级分组
lark-cli base +view-set-group --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --view-id <GANTT_VIEW_ID> \
  --json '[{"field":"负责角色","desc":false},{"field":"负责人","desc":false}]'
```

### 步骤 6：批量写入任务记录

逐条写入，每条记录的默认值：`当前状态 = "待启动"`、`完成进度 = 0`。

```bash
lark-cli base +record-upsert --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{
    "任务名称": "用户登录模块",
    "负责人": "张三",
    "负责角色": "后端",
    "周次": "W1",
    "开始日期": "2026-06-01 00:00:00",
    "结束日期": "2026-06-05 00:00:00",
    "是否关键路径": "是",
    "当前状态": "待启动",
    "完成进度": 0
  }'
```

> 日期值格式：`"yyyy-MM-dd HH:mm:ss"` 字符串。

### 步骤 7：创建进展日志子表

```bash
lark-cli base +table-create --as user \
  --base-token <BASE_TOKEN> \
  --name "进展日志" \
  --fields '[
    {"type":"text","name":"日志标题"},
    {"type":"link","name":"关联任务","link_table":"研发排期","bidirectional":false},
    {"type":"datetime","name":"日期","style":{"format":"yyyy-MM-dd"}},
    {"type":"text","name":"进展摘要"},
    {"type":"text","name":"纪要来源","style":{"type":"url"}}
  ]'
```

### 步骤 8：注册到汇总看板

将项目注册到汇总看板的项目注册表（强制执行，使用步骤 0 加载的 `summary_config`）：

```bash
lark-cli base +record-upsert --as user \
  --base-token <summary_config.base_token> --table-id <summary_config.registry_table_id> \
  --json '{
    "项目名称": "<项目名>",
    "base_token": "<本项目 BASE_TOKEN>",
    "table_id": "<本项目 TABLE_ID>",
    "状态": "启用"
  }'
```

### 步骤 9：同步汇总看板

注册完成后，立即将新项目的数据同步到汇总表，让人员资源看板即时更新：

1. 读取刚创建的项目主表所有记录（步骤 6 已写入的数据可直接复用，无需再次读取）
2. 按「负责人」聚合：MIN(开始日期)、MAX(结束日期)、AVG(完成进度)、最常出现的角色、聚合状态
3. 读取汇总表现有记录，按「项目名称+负责人」匹配
4. 对每个负责人写入一条汇总记录

```bash
lark-cli base +record-upsert --as user \
  --base-token <summary_config.base_token> --table-id <summary_config.table_id> \
  --json '{
    "项目名称": "<项目名>",
    "负责人": "<人名>",
    "负责角色": "<角色>",
    "开始日期": "<聚合后开始日期>",
    "结束日期": "<聚合后结束日期>",
    "项目进度": <聚合后进度>,
    "项目状态": "<聚合后状态>"
  }'
```

> 新创建的项目所有任务均为待启动/0%，聚合结果可直接从写入的记录中计算，无需额外 API 调用。

### 步骤 10：输出 gantt_config

将创建过程中获取的所有 ID 组装为 YAML 输出给用户：

```yaml
gantt_config:
  base_token: "app_xxxxx"
  base_url: "https://xxxxx.feishu.cn/base/app_xxxxx"
  main_table_id: "tblXXXXX"
  main_table_name: "研发排期"
  log_table_id: "tblYYYYY"
  log_table_name: "进展日志"
  gantt_view_id: "viwZZZZZ"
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

## 5. 分工方案解析 LLM Prompt

```
你是一个项目管理助手。请从以下研发分工方案中提取结构化的任务列表。

【分工方案】
{PLAN_CONTENT}

【团队花名册】
{TEAM_ROSTER}

请以 JSON 数组格式输出，每个元素包含：
- task_name: 任务名称
- assignee: 负责人（具体人名）
- role: 负责角色（必须使用团队花名册中的角色名称，如"AI全栈工程师"、"PM Builder"等，禁止自行缩写或编造）
- start_date: 开始日期（yyyy-MM-dd 格式）
- end_date: 结束日期（yyyy-MM-dd 格式）
- week: 周次标签（W1/W2/W3...，根据开始日期所在项目周推算）
- is_critical: 是否关键路径（true/false，影响后续任务启动的标为 true）
- needs_confirm: 是否需要用户确认（true/false）

规则：
1. 尽量保留原文中的任务粒度，不要自行合并或拆分
2. 如果没有明确日期，根据上下文推算合理日期
3. 角色名称必须使用团队花名册中的原始角色名（如花名册中是"AI全栈工程师"就用"AI全栈工程师"，不要缩写为"开发"或"工程师"）
4. 一个任务只有一个负责角色
5. 双向补全规则（利用团队花名册）：
   a. 方案中只有角色没有人名 → 查花名册：该角色只有一人则自动填入 assignee，有多人则 assignee 填"待确认"并 needs_confirm=true
   b. 方案中只有人名没有角色 → 查花名册填入对应 role
   c. 方案中人名和角色都有 → 直接使用
   d. 花名册中找不到匹配时，有人名填人名，无人名 assignee 留空字符串并 needs_confirm=true
6. needs_confirm = true 仅在无法确定唯一负责人时使用

只输出 JSON 数组，不要添加其他文字。
```

> 当 LLM 输出中有 `needs_confirm: true` 的任务时，agent 必须列出候选人让用户选择，确认后再继续创建。
