# 甘特图创建示例

## 示例 1：标准创建流程

### 用户输入

```
帮我创建一个甘特图，以下是我们的研发分工：

用户系统（W1-W2）：
- 后端：用户注册登录接口，6/2-6/6，关键路径
- 后端：用户权限管理，6/9-6/13
- 前端：登录注册页面，6/5-6/10

消息模块（W2-W3）：
- 后端：消息推送服务，6/9-6/17，关键路径
- 前端：消息中心页面，6/12-6/18

测试（W3-W4）：
- 测试：集成测试，6/16-6/20
- 测试：UAT 验收，6/23-6/25
```

### Agent 执行过程

**Step 0：加载 summary_config + 读取花名册**

从 `../gantt-summary/summary-config.yaml` 自动读取配置，然后读取花名册：

```bash
lark-cli base +record-list --as user --base-token app_sum001 --table-id tblROS
```

返回在职成员：张三(后端)、李四(前端)、王五(测试)

**Step 1：LLM 解析 + 花名册双向补全**

花名册中每个角色只有一人，LLM 自动补全所有 assignee：

```json
[
  {"task_name": "用户注册登录接口", "assignee": "张三", "role": "后端", "start_date": "2026-06-02", "end_date": "2026-06-06", "week": "W1", "is_critical": true, "needs_confirm": false},
  {"task_name": "用户权限管理", "assignee": "张三", "role": "后端", "start_date": "2026-06-09", "end_date": "2026-06-13", "week": "W2", "is_critical": false, "needs_confirm": false},
  {"task_name": "登录注册页面", "assignee": "李四", "role": "前端", "start_date": "2026-06-05", "end_date": "2026-06-10", "week": "W1", "is_critical": false, "needs_confirm": false},
  {"task_name": "消息推送服务", "assignee": "张三", "role": "后端", "start_date": "2026-06-09", "end_date": "2026-06-17", "week": "W2", "is_critical": true, "needs_confirm": false},
  {"task_name": "消息中心页面", "assignee": "李四", "role": "前端", "start_date": "2026-06-12", "end_date": "2026-06-18", "week": "W2", "is_critical": false, "needs_confirm": false},
  {"task_name": "集成测试", "assignee": "王五", "role": "测试", "start_date": "2026-06-16", "end_date": "2026-06-20", "week": "W3", "is_critical": false, "needs_confirm": false},
  {"task_name": "UAT 验收", "assignee": "王五", "role": "测试", "start_date": "2026-06-23", "end_date": "2026-06-25", "week": "W4", "is_critical": false, "needs_confirm": false}
]
```

**Step 2：向用户确认任务清单**

> 我从分工方案中提取了 7 个任务，已根据花名册自动补全负责人，请确认：
>
> | # | 任务 | 负责人 | 角色 | 周次 | 日期 | 关键路径 |
> |---|------|--------|------|------|------|---------|
> | 1 | 用户注册登录接口 | 张三 | 后端 | W1 | 6/2-6/6 | 是 |
> | 2 | 用户权限管理 | 张三 | 后端 | W2 | 6/9-6/13 | 否 |
> | 3 | 登录注册页面 | 李四 | 前端 | W1 | 6/5-6/10 | 否 |
> | 4 | 消息推送服务 | 张三 | 后端 | W2 | 6/9-6/17 | 是 |
> | 5 | 消息中心页面 | 李四 | 前端 | W2 | 6/12-6/18 | 否 |
> | 6 | 集成测试 | 王五 | 测试 | W3 | 6/16-6/20 | 否 |
> | 7 | UAT 验收 | 王五 | 测试 | W4 | 6/23-6/25 | 否 |
>
> 确认后我会创建甘特图。

**Step 3：创建 Base**

```bash
lark-cli base +base-create --as user --name "用户系统排期"
```

返回：`base_token = app_abc123`, `url = https://xxx.feishu.cn/base/app_abc123`

**Step 4：获取默认表 + 重命名**

```bash
lark-cli base +table-list --as user --base-token app_abc123
# 返回 table_id = tblXXX

lark-cli base +table-update --as user --base-token app_abc123 --table-id tblXXX --name "研发排期"
```

**Step 5：创建字段（9 个）**

```bash
# 更新首列
lark-cli base +field-list --as user --base-token app_abc123 --table-id tblXXX
# 返回默认首列 field_id = fldAAA

lark-cli base +field-update --as user --base-token app_abc123 --table-id tblXXX --field-id fldAAA --json '{"type":"text","name":"任务名称"}'

# 创建负责人字段
lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"select","name":"负责人","multiple":false,"options":[{"name":"张三","hue":"Blue","lightness":"Light"},{"name":"李四","hue":"Green","lightness":"Light"},{"name":"王五","hue":"Orange","lightness":"Light"}]}'

# 创建其余字段
lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"select","name":"负责角色","multiple":false,"options":[{"name":"前端","hue":"Blue","lightness":"Light"},{"name":"后端","hue":"Green","lightness":"Light"},{"name":"测试","hue":"Orange","lightness":"Light"}]}'

lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"select","name":"周次","multiple":false,"options":[{"name":"W1","hue":"Blue","lightness":"Lighter"},{"name":"W2","hue":"Green","lightness":"Lighter"},{"name":"W3","hue":"Orange","lightness":"Lighter"},{"name":"W4","hue":"Purple","lightness":"Lighter"}]}'

lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"datetime","name":"开始日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"datetime","name":"结束日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"select","name":"是否关键路径","multiple":false,"options":[{"name":"是","hue":"Red","lightness":"Light"},{"name":"否","hue":"Gray","lightness":"Lighter"}]}'

lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"select","name":"当前状态","multiple":false,"options":[{"name":"待启动","hue":"Gray","lightness":"Light"},{"name":"进行中","hue":"Green","lightness":"Light"},{"name":"已阻塞","hue":"Red","lightness":"Light"},{"name":"已完成","hue":"Blue","lightness":"Light"}]}'

lark-cli base +field-create --as user --base-token app_abc123 --table-id tblXXX --json '{"type":"number","name":"完成进度","style":{"type":"progress","percentage":true,"color":"Blue"}}'
```

**Step 6：创建甘特视图 + 配置 timebar + 分组**

```bash
lark-cli base +view-create --as user --base-token app_abc123 --table-id tblXXX --json '{"name":"甘特图","type":"gantt"}'
# 返回 view_id = viwGGG

lark-cli base +view-set-timebar --as user --base-token app_abc123 --table-id tblXXX --view-id viwGGG --json '{"start_time":"开始日期","end_time":"结束日期","title":"任务名称"}'

# 按角色→负责人两级分组
lark-cli base +view-set-group --as user --base-token app_abc123 --table-id tblXXX --view-id viwGGG --json '[{"field":"负责角色","desc":false},{"field":"负责人","desc":false}]'
```

**Step 7：写入任务记录**

```bash
lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblXXX --json '{"任务名称":"用户注册登录接口","负责人":"张三","负责角色":"后端","周次":"W1","开始日期":"2026-06-02 00:00:00","结束日期":"2026-06-06 00:00:00","是否关键路径":"是","当前状态":"待启动","完成进度":0}'

lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblXXX --json '{"任务名称":"用户权限管理","负责人":"张三","负责角色":"后端","周次":"W2","开始日期":"2026-06-09 00:00:00","结束日期":"2026-06-13 00:00:00","是否关键路径":"否","当前状态":"待启动","完成进度":0}'

# ...（其余任务类似）
```

**Step 8：创建进展日志子表**

```bash
lark-cli base +table-create --as user --base-token app_abc123 --name "进展日志" --fields '[{"type":"text","name":"日志标题"},{"type":"link","name":"关联任务","link_table":"研发排期","bidirectional":false},{"type":"datetime","name":"日期","style":{"format":"yyyy-MM-dd"}},{"type":"text","name":"进展摘要"},{"type":"text","name":"纪要来源","style":{"type":"url"}}]'
# 返回 log_table_id = tblLOG
```

### 最终输出

```yaml
gantt_config:
  base_token: "app_abc123"
  base_url: "https://xxx.feishu.cn/base/app_abc123"
  main_table_id: "tblXXX"
  main_table_name: "研发排期"
  log_table_id: "tblLOG"
  log_table_name: "进展日志"
  gantt_view_id: "viwGGG"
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

> 甘特图已创建完成！请保存上方的 `gantt_config`，后续更新进度时提供给 `gantt-updater`，汇总到人员看板时提供给 `gantt-summary`。
> 甘特图链接：https://xxx.feishu.cn/base/app_abc123?table=tblXXX&view=viwGGG

---

## 示例 2：多人同角色 — 需要用户确认

### 用户输入

```
帮我创建甘特图：

分工：
- 后端：用户登录接口，6/2-6/6，关键路径
- 前端：登录页面，6/5-6/10
```

### Agent 执行过程

**Step 0：加载 summary_config + 读取花名册**

从 `../gantt-summary/summary-config.yaml` 自动读取配置，然后读取花名册：

```bash
lark-cli base +record-list --as user --base-token app_sum001 --table-id tblROS
```

返回在职成员：张三(后端)、刘忠(后端)、李四(前端)

**Step 1：LLM 解析**

花名册中"后端"有张三和刘忠两人，无法自动确定：

```json
[
  {"task_name": "用户登录接口", "assignee": "待确认", "role": "后端", "start_date": "2026-06-02", "end_date": "2026-06-06", "week": "W1", "is_critical": true, "needs_confirm": true},
  {"task_name": "登录页面", "assignee": "李四", "role": "前端", "start_date": "2026-06-05", "end_date": "2026-06-10", "week": "W1", "is_critical": false, "needs_confirm": false}
]
```

**Step 2：向用户确认**

> 以下任务的负责人需要确认：
>
> - **用户登录接口**（后端）：花名册中有 张三、刘忠 两位后端，请问由谁负责？

用户回复："张三"

Agent 更新 assignee 为"张三"，继续创建。

---

## 示例 3：只有人名没有角色

### 用户输入

```
帮我创建甘特图：

分工：
- 刘忠：API 网关开发，6/2-6/10
- 赵六：接口测试，6/11-6/15
```

### Agent 执行过程

**Step 0：加载 summary_config + 读取花名册**

从 `../gantt-summary/summary-config.yaml` 自动读取配置，然后读取花名册：

```bash
lark-cli base +record-list --as user --base-token app_sum001 --table-id tblROS
```

返回在职成员：刘忠(后端)、赵六(测试)

**Step 1：LLM 解析**

从花名册反查角色：

```json
[
  {"task_name": "API 网关开发", "assignee": "刘忠", "role": "后端", "start_date": "2026-06-02", "end_date": "2026-06-10", "week": "W1", "is_critical": false, "needs_confirm": false},
  {"task_name": "接口测试", "assignee": "赵六", "role": "测试", "start_date": "2026-06-11", "end_date": "2026-06-15", "week": "W2", "is_critical": false, "needs_confirm": false}
]
```

无需确认，直接展示清单后创建。后续步骤同示例 1。
