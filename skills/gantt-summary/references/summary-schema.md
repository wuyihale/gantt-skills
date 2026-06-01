# 汇总看板 Schema 规范

本文档定义人员资源汇总看板的字段、聚合逻辑和完整命令序列。

## 1. 汇总表：人员资源汇总

### 1.1 标准字段定义（7 个）

| # | 字段名 | type | 说明 | JSON |
|---|--------|------|------|------|
| 1 | 项目名称 | text | 主标题列，甘特条显示名 | `{"type":"text","name":"项目名称"}` |
| 2 | 负责人 | select | 具体人名，用于按人分组 | 见下方 |
| 3 | 负责角色 | select | 前端/后端/测试等 | 见下方 |
| 4 | 开始日期 | datetime | 该人在该项目最早任务开始 | `{"type":"datetime","name":"开始日期","style":{"format":"yyyy-MM-dd"}}` |
| 5 | 结束日期 | datetime | 该人在该项目最晚任务结束 | `{"type":"datetime","name":"结束日期","style":{"format":"yyyy-MM-dd"}}` |
| 6 | 项目进度 | number | 该人在该项目的平均完成度 | `{"type":"number","name":"项目进度","style":{"type":"progress","percentage":true,"color":"Blue"}}` |
| 7 | 项目状态 | select | 聚合后的状态 | 见下方 |

### 1.2 select 字段完整 JSON

**负责人**（从同步的项目数据中动态收集）

```json
{
  "type": "select",
  "name": "负责人",
  "multiple": false,
  "options": []
}
```

> options 初始为空，写入记录时飞书会自动创建新选项。

**负责角色**

```json
{
  "type": "select",
  "name": "负责角色",
  "multiple": false,
  "options": [
    {"name": "前端", "hue": "Blue", "lightness": "Light"},
    {"name": "后端", "hue": "Green", "lightness": "Light"},
    {"name": "测试", "hue": "Orange", "lightness": "Light"},
    {"name": "PM", "hue": "Purple", "lightness": "Light"},
    {"name": "设计", "hue": "Carmine", "lightness": "Light"}
  ]
}
```

**项目状态**

```json
{
  "type": "select",
  "name": "项目状态",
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

## 2. 子表：项目注册表

记录所有需要汇总的项目连接信息，供 refreshAll 使用。

### 2.1 字段定义（4 个）

| # | 字段名 | type | 说明 | JSON |
|---|--------|------|------|------|
| 1 | 项目名称 | text | 主标题列 | `{"type":"text","name":"项目名称"}` |
| 2 | base_token | text | 项目甘特图的 base_token | `{"type":"text","name":"base_token"}` |
| 3 | table_id | text | 项目甘特图的 main_table_id | `{"type":"text","name":"table_id"}` |
| 4 | 状态 | select | 启用/停用 | 见下方 |

**状态**

```json
{
  "type": "select",
  "name": "状态",
  "multiple": false,
  "options": [
    {"name": "启用", "hue": "Green", "lightness": "Light"},
    {"name": "停用", "hue": "Gray", "lightness": "Light"}
  ]
}
```

### 2.2 创建命令

```bash
lark-cli base +table-create --as user \
  --base-token <BASE_TOKEN> \
  --name "项目注册表" \
  --fields '[
    {"type":"text","name":"项目名称"},
    {"type":"text","name":"base_token"},
    {"type":"text","name":"table_id"},
    {"type":"select","name":"状态","multiple":false,"options":[{"name":"启用","hue":"Green","lightness":"Light"},{"name":"停用","hue":"Gray","lightness":"Light"}]}
  ]'
```

### 2.3 注册项目

```bash
lark-cli base +record-upsert --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <REGISTRY_TABLE_ID> \
  --json '{
    "项目名称": "用户系统",
    "base_token": "app_abc123",
    "table_id": "tblXXX",
    "状态": "启用"
  }'
```

---

## 3. 子表：团队花名册

存储团队成员的姓名-角色映射，供 `gantt-creator` 创建甘特图时自动读取，实现负责人与负责角色的双向补全。

### 3.1 字段定义（3 个）

| # | 字段名 | type | 说明 | JSON |
|---|--------|------|------|------|
| 1 | 姓名 | text | 主标题列，团队成员姓名 | `{"type":"text","name":"姓名"}` |
| 2 | 角色 | select | 前端/后端/测试等 | 见下方 |
| 3 | 状态 | select | 在职/离职 | 见下方 |

**角色**

```json
{
  "type": "select",
  "name": "角色",
  "multiple": false,
  "options": [
    {"name": "前端", "hue": "Blue", "lightness": "Light"},
    {"name": "后端", "hue": "Green", "lightness": "Light"},
    {"name": "测试", "hue": "Orange", "lightness": "Light"},
    {"name": "PM", "hue": "Purple", "lightness": "Light"},
    {"name": "设计", "hue": "Carmine", "lightness": "Light"}
  ]
}
```

> 以上为常用角色，实际可根据团队情况增删。

**状态**

```json
{
  "type": "select",
  "name": "状态",
  "multiple": false,
  "options": [
    {"name": "在职", "hue": "Green", "lightness": "Light"},
    {"name": "离职", "hue": "Gray", "lightness": "Light"}
  ]
}
```

### 3.2 创建命令

```bash
lark-cli base +table-create --as user \
  --base-token <BASE_TOKEN> \
  --name "团队花名册" \
  --fields '[
    {"type":"text","name":"姓名"},
    {"type":"select","name":"角色","multiple":false,"options":[{"name":"前端","hue":"Blue","lightness":"Light"},{"name":"后端","hue":"Green","lightness":"Light"},{"name":"测试","hue":"Orange","lightness":"Light"},{"name":"PM","hue":"Purple","lightness":"Light"},{"name":"设计","hue":"Carmine","lightness":"Light"}]},
    {"type":"select","name":"状态","multiple":false,"options":[{"name":"在职","hue":"Green","lightness":"Light"},{"name":"离职","hue":"Gray","lightness":"Light"}]}
  ]'
```

### 3.3 读取花名册（供 gantt-creator 使用）

```bash
lark-cli base +record-list --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <ROSTER_TABLE_ID>
```

筛选「状态=在职」的记录，构建人名-角色映射后注入 LLM Prompt。

---

## 4. 甘特图视图配置

### 2.1 创建甘特视图

```bash
lark-cli base +view-create \
  --base-token <BASE_TOKEN> \
  --table-id <TABLE_ID> \
  --json '{"name":"人员甘特图","type":"gantt"}'
```

### 2.2 配置时间轴（timebar）

```bash
lark-cli base +view-set-timebar \
  --base-token <BASE_TOKEN> \
  --table-id <TABLE_ID> \
  --view-id <GANTT_VIEW_ID> \
  --json '{"start_time":"开始日期","end_time":"结束日期","title":"项目名称"}'
```

### 2.3 配置分组（按角色→负责人两级分组）

```bash
lark-cli base +view-set-group \
  --base-token <BASE_TOKEN> \
  --table-id <TABLE_ID> \
  --view-id <GANTT_VIEW_ID> \
  --json '[{"field":"负责角色","desc":false},{"field":"负责人","desc":false}]'
```

---

## 5. 数据聚合逻辑

从某个项目的甘特图主表同步到汇总表时，按「负责人」分组聚合：

```
读取项目主表所有记录 (base +record-list)

对于项目中的每个不同的「负责人」P：
  开始日期 = P 在该项目中所有任务的 MIN(开始日期)
  结束日期 = P 在该项目中所有任务的 MAX(结束日期)
  项目进度 = P 在该项目中所有任务的 AVG(完成进度)，四舍五入到整数
  负责角色 = P 在该项目中最常出现的角色
  项目状态 =
    如果 P 的所有任务都「已完成」→ 已完成
    如果有任何任务「已阻塞」→ 已阻塞
    如果有任务「进行中」→ 进行中
    否则 → 待启动

  在汇总表中查找「项目名称 = 项目名」且「负责人 = P」的记录：
    如果存在 → 用 record_id 更新 (base +record-upsert --record-id <ID>)
    如果不存在 → 新增 (base +record-upsert)
```

---

## 6. 完整命令序列

### Job 1: createSummary

#### 步骤 1：创建 Base

```bash
lark-cli base +base-create --as user --name "<看板名称>"
```

#### 步骤 2：获取默认表 + 重命名

```bash
lark-cli base +table-list --as user --base-token <BASE_TOKEN>
lark-cli base +table-update --as user --base-token <BASE_TOKEN> --table-id <TABLE_ID> --name "人员资源汇总"
```

#### 步骤 3：创建字段

```bash
# 获取默认首列 field_id
lark-cli base +field-list --as user --base-token <BASE_TOKEN> --table-id <TABLE_ID>

# 更新首列
lark-cli base +field-update --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --field-id <DEFAULT_FIELD_ID> \
  --json '{"type":"text","name":"项目名称"}'

# 创建其余 6 个字段
lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"select","name":"负责人","multiple":false,"options":[]}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '<负责角色 JSON>'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"datetime","name":"开始日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"datetime","name":"结束日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"type":"number","name":"项目进度","style":{"type":"progress","percentage":true,"color":"Blue"}}'

lark-cli base +field-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '<项目状态 JSON>'
```

#### 步骤 4：创建甘特视图 + 配置 timebar + 分组

```bash
lark-cli base +view-create --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> \
  --json '{"name":"人员甘特图","type":"gantt"}'

lark-cli base +view-set-timebar --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --view-id <GANTT_VIEW_ID> \
  --json '{"start_time":"开始日期","end_time":"结束日期","title":"项目名称"}'

lark-cli base +view-set-group --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --view-id <GANTT_VIEW_ID> \
  --json '[{"field":"负责角色","desc":false},{"field":"负责人","desc":false}]'
```

#### 步骤 5：创建项目注册表子表

```bash
lark-cli base +table-create --as user \
  --base-token <BASE_TOKEN> \
  --name "项目注册表" \
  --fields '[
    {"type":"text","name":"项目名称"},
    {"type":"text","name":"base_token"},
    {"type":"text","name":"table_id"},
    {"type":"select","name":"状态","multiple":false,"options":[{"name":"启用","hue":"Green","lightness":"Light"},{"name":"停用","hue":"Gray","lightness":"Light"}]}
  ]'
```

记录返回的 `registry_table_id`。

#### 步骤 6：创建团队花名册子表

```bash
lark-cli base +table-create --as user \
  --base-token <BASE_TOKEN> \
  --name "团队花名册" \
  --fields '[
    {"type":"text","name":"姓名"},
    {"type":"select","name":"角色","multiple":false,"options":[{"name":"前端","hue":"Blue","lightness":"Light"},{"name":"后端","hue":"Green","lightness":"Light"},{"name":"测试","hue":"Orange","lightness":"Light"},{"name":"PM","hue":"Purple","lightness":"Light"},{"name":"设计","hue":"Carmine","lightness":"Light"}]},
    {"type":"select","name":"状态","multiple":false,"options":[{"name":"在职","hue":"Green","lightness":"Light"},{"name":"离职","hue":"Gray","lightness":"Light"}]}
  ]'
```

记录返回的 `roster_table_id`。

> 创建完成后，提示用户在飞书中打开团队花名册表，录入团队成员信息。

#### 步骤 7：写入 summary-config.yaml + 输出

将以下 YAML 写入 `<本Skill目录>/summary-config.yaml` 文件，供 `gantt-creator` 和 `gantt-updater` 自动读取：

```yaml
summary_config:
  base_token: "app_xxxxx"
  base_url: "https://xxxxx.feishu.cn/base/app_xxxxx"
  table_id: "tblXXXXX"
  table_name: "人员资源汇总"
  registry_table_id: "tblREG"
  registry_table_name: "项目注册表"
  roster_table_id: "tblROS"
  roster_table_name: "团队花名册"
  gantt_view_id: "viwZZZZZ"
  fields:
    project_name: "项目名称"
    assignee: "负责人"
    role: "负责角色"
    start_date: "开始日期"
    end_date: "结束日期"
    progress: "项目进度"
    status: "项目状态"
```

### Job 2: syncProject

#### 步骤 1：读取项目主表记录

```bash
lark-cli base +record-list --as user \
  --base-token <项目 BASE_TOKEN> --table-id <项目 TABLE_ID>
```

#### 步骤 2：按负责人聚合

由 LLM 根据 § 3 的聚合逻辑处理返回的记录数据。

#### 步骤 3：读取汇总表现有记录（用于幂等匹配）

```bash
lark-cli base +record-list --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <汇总 TABLE_ID>
```

查找每个「项目名称+负责人」对应的 record_id。

#### 步骤 4：全量对比 + 写入/更新/删除汇总表

**必须执行全量对比**：将步骤 2 的聚合结果（源项目当前负责人列表）与步骤 3 中该项目在汇总表的已有记录做对比：

- **源项目中存在、汇总表也存在** → 更新该记录（所有字段都要检查：负责角色、日期、进度、状态）
- **源项目中存在、汇总表不存在** → 新增记录
- **源项目中不存在、汇总表存在** → **删除该记录**（说明该人已被从项目中移除）

```bash
# 新增记录
lark-cli base +record-upsert --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <汇总 TABLE_ID> \
  --json '{
    "项目名称": "用户系统",
    "负责人": "张三",
    "负责角色": "后端",
    "开始日期": "2026-06-02 00:00:00",
    "结束日期": "2026-06-17 00:00:00",
    "项目进度": 35,
    "项目状态": "进行中"
  }'

# 更新已有记录
lark-cli base +record-upsert --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <汇总 TABLE_ID> \
  --record-id <EXISTING_RECORD_ID> \
  --json '{
    "开始日期": "2026-06-02 00:00:00",
    "结束日期": "2026-06-17 00:00:00",
    "项目进度": 70,
    "项目状态": "进行中"
  }'

# 删除已不存在的记录
lark-cli base +record-delete --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <汇总 TABLE_ID> \
  --record-id <STALE_RECORD_ID> --yes
```

### Job 3: refreshAll

#### 步骤 1：读取项目注册表

```bash
lark-cli base +record-list --as user \
  --base-token <汇总 BASE_TOKEN> --table-id <REGISTRY_TABLE_ID>
```

筛选「状态=启用」的记录，获取每个项目的 `项目名称`、`base_token`、`table_id`。

#### 步骤 2：逐个项目执行 syncProject

对每个启用的项目，执行 Job 2 的完整流程（步骤 1-4），使用注册表中记录的 `base_token` 和 `table_id` 作为项目 gantt_config。

#### 步骤 3：输出刷新报告

```
汇总看板已刷新，共同步 N 个项目：
- 项目A：更新 2 人（张三、李四），新增 1 人（赵六），删除 1 人（王五）
- 项目B：更新 2 人（李四、王五），无增删
- 项目C：同步失败（权限不足）

看板链接：<base_url>
```
