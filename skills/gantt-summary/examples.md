# 汇总看板示例

## 示例 1：创建汇总看板（createSummary）

### 用户输入

```
帮我创建一个团队资源看板，用来查看每个人的项目排期
```

### Agent 执行过程

**Step 1：创建 Base**

```bash
lark-cli base +base-create --as user --name "团队资源看板"
```

返回：`base_token = app_sum001`, `url = https://xxx.feishu.cn/base/app_sum001`

**Step 2：获取默认表 + 重命名**

```bash
lark-cli base +table-list --as user --base-token app_sum001
# 返回 table_id = tblSUM

lark-cli base +table-update --as user --base-token app_sum001 --table-id tblSUM --name "人员资源汇总"
```

**Step 3：创建字段（7 个）**

```bash
lark-cli base +field-list --as user --base-token app_sum001 --table-id tblSUM
# 返回默认首列 field_id = fldDEF

lark-cli base +field-update --as user --base-token app_sum001 --table-id tblSUM --field-id fldDEF --json '{"type":"text","name":"项目名称"}'

lark-cli base +field-create --as user --base-token app_sum001 --table-id tblSUM --json '{"type":"select","name":"负责人","multiple":false,"options":[]}'

lark-cli base +field-create --as user --base-token app_sum001 --table-id tblSUM --json '{"type":"select","name":"负责角色","multiple":false,"options":[{"name":"前端","hue":"Blue","lightness":"Light"},{"name":"后端","hue":"Green","lightness":"Light"},{"name":"测试","hue":"Orange","lightness":"Light"},{"name":"PM","hue":"Purple","lightness":"Light"},{"name":"设计","hue":"Carmine","lightness":"Light"}]}'

lark-cli base +field-create --as user --base-token app_sum001 --table-id tblSUM --json '{"type":"datetime","name":"开始日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user --base-token app_sum001 --table-id tblSUM --json '{"type":"datetime","name":"结束日期","style":{"format":"yyyy-MM-dd"}}'

lark-cli base +field-create --as user --base-token app_sum001 --table-id tblSUM --json '{"type":"number","name":"项目进度","style":{"type":"progress","percentage":true,"color":"Blue"}}'

lark-cli base +field-create --as user --base-token app_sum001 --table-id tblSUM --json '{"type":"select","name":"项目状态","multiple":false,"options":[{"name":"待启动","hue":"Gray","lightness":"Light"},{"name":"进行中","hue":"Green","lightness":"Light"},{"name":"已阻塞","hue":"Red","lightness":"Light"},{"name":"已完成","hue":"Blue","lightness":"Light"}]}'
```

**Step 4：创建甘特视图 + 配置**

```bash
lark-cli base +view-create --as user --base-token app_sum001 --table-id tblSUM --json '{"name":"人员甘特图","type":"gantt"}'
# 返回 view_id = viwPER

lark-cli base +view-set-timebar --as user --base-token app_sum001 --table-id tblSUM --view-id viwPER --json '{"start_time":"开始日期","end_time":"结束日期","title":"项目名称"}'

lark-cli base +view-set-group --as user --base-token app_sum001 --table-id tblSUM --view-id viwPER --json '[{"field":"负责角色","desc":false},{"field":"负责人","desc":false}]'
```

**Step 5：创建项目注册表子表**

```bash
lark-cli base +table-create --as user --base-token app_sum001 --name "项目注册表" --fields '[{"type":"text","name":"项目名称"},{"type":"text","name":"base_token"},{"type":"text","name":"table_id"},{"type":"select","name":"状态","multiple":false,"options":[{"name":"启用","hue":"Green","lightness":"Light"},{"name":"停用","hue":"Gray","lightness":"Light"}]}]'
# 返回 registry_table_id = tblREG
```

**Step 6：创建团队花名册子表**

```bash
lark-cli base +table-create --as user --base-token app_sum001 --name "团队花名册" --fields '[{"type":"text","name":"姓名"},{"type":"select","name":"角色","multiple":false,"options":[{"name":"前端","hue":"Blue","lightness":"Light"},{"name":"后端","hue":"Green","lightness":"Light"},{"name":"测试","hue":"Orange","lightness":"Light"},{"name":"PM","hue":"Purple","lightness":"Light"},{"name":"设计","hue":"Carmine","lightness":"Light"}]},{"type":"select","name":"状态","multiple":false,"options":[{"name":"在职","hue":"Green","lightness":"Light"},{"name":"离职","hue":"Gray","lightness":"Light"}]}]'
# 返回 roster_table_id = tblROS
```

### 最终输出

```yaml
summary_config:
  base_token: "app_sum001"
  base_url: "https://xxx.feishu.cn/base/app_sum001"
  table_id: "tblSUM"
  table_name: "人员资源汇总"
  registry_table_id: "tblREG"
  registry_table_name: "项目注册表"
  roster_table_id: "tblROS"
  roster_table_name: "团队花名册"
  gantt_view_id: "viwPER"
  fields:
    project_name: "项目名称"
    assignee: "负责人"
    role: "负责角色"
    start_date: "开始日期"
    end_date: "结束日期"
    progress: "项目进度"
    status: "项目状态"
```

> 汇总看板已创建！配置已自动保存到 `summary-config.yaml`，后续创建甘特图和更新进度时无需再手动提供。
> 请先在飞书中打开「团队花名册」表录入团队成员。
> 看板链接：https://xxx.feishu.cn/base/app_sum001?table=tblSUM&view=viwPER

---

## 示例 2：同步项目数据（syncProject）

### 用户输入

```
把用户系统项目的甘特图数据同步到汇总看板
```

用户提供的配置：

```yaml
gantt_config:
  base_token: "app_abc123"
  main_table_id: "tblXXX"
  fields:
    task_name: "任务名称"
    assignee: "负责人"
    role: "负责角色"
    start_date: "开始日期"
    end_date: "结束日期"
    status: "当前状态"
    progress: "完成进度"
# summary_config 自动从 summary-config.yaml 读取
```

### Agent 执行过程

**Step 1：读取项目主表**

```bash
lark-cli base +record-list --as user --base-token app_abc123 --table-id tblXXX
```

返回 7 条记录：

| 任务名称 | 负责人 | 负责角色 | 开始日期 | 结束日期 | 当前状态 | 完成进度 |
|---------|--------|---------|---------|---------|---------|---------|
| 用户注册登录接口 | 张三 | 后端 | 6/2 | 6/6 | 进行中 | 70% |
| 用户权限管理 | 张三 | 后端 | 6/9 | 6/13 | 待启动 | 0% |
| 登录注册页面 | 李四 | 前端 | 6/5 | 6/10 | 进行中 | 40% |
| 消息推送服务 | 张三 | 后端 | 6/9 | 6/17 | 待启动 | 0% |
| 消息中心页面 | 李四 | 前端 | 6/12 | 6/18 | 待启动 | 0% |
| 集成测试 | 王五 | 测试 | 6/16 | 6/20 | 待启动 | 0% |
| UAT 验收 | 王五 | 测试 | 6/23 | 6/25 | 待启动 | 0% |

**Step 2：按负责人聚合**

| 负责人 | 负责角色 | 开始日期 | 结束日期 | 项目进度 | 项目状态 |
|--------|---------|---------|---------|---------|---------|
| 张三 | 后端 | 6/2 | 6/17 | 23% | 进行中 |
| 李四 | 前端 | 6/5 | 6/18 | 20% | 进行中 |
| 王五 | 测试 | 6/16 | 6/25 | 0% | 待启动 |

聚合说明：
- 张三：MIN(6/2,6/9,6/9)=6/2, MAX(6/6,6/13,6/17)=6/17, AVG(70,0,0)=23%, 有进行中→进行中
- 李四：MIN(6/5,6/12)=6/5, MAX(6/10,6/18)=6/18, AVG(40,0)=20%, 有进行中→进行中
- 王五：MIN(6/16,6/23)=6/16, MAX(6/20,6/25)=6/25, AVG(0,0)=0%, 全待启动→待启动

**Step 3：读取汇总表现有记录**

```bash
lark-cli base +record-list --as user --base-token app_sum001 --table-id tblSUM
```

假设首次同步，返回 0 条记录。

**Step 4：写入汇总表**

```bash
lark-cli base +record-upsert --as user --base-token app_sum001 --table-id tblSUM --json '{"项目名称":"用户系统","负责人":"张三","负责角色":"后端","开始日期":"2026-06-02 00:00:00","结束日期":"2026-06-17 00:00:00","项目进度":23,"项目状态":"进行中"}'

lark-cli base +record-upsert --as user --base-token app_sum001 --table-id tblSUM --json '{"项目名称":"用户系统","负责人":"李四","负责角色":"前端","开始日期":"2026-06-05 00:00:00","结束日期":"2026-06-18 00:00:00","项目进度":20,"项目状态":"进行中"}'

lark-cli base +record-upsert --as user --base-token app_sum001 --table-id tblSUM --json '{"项目名称":"用户系统","负责人":"王五","负责角色":"测试","开始日期":"2026-06-16 00:00:00","结束日期":"2026-06-25 00:00:00","项目进度":0,"项目状态":"待启动"}'
```

### 最终输出

> 已将「用户系统」项目数据同步到汇总看板：
> - 张三（后端）：6/2-6/17，进度 23%，进行中
> - 李四（前端）：6/5-6/18，进度 20%，进行中
> - 王五（测试）：6/16-6/25，进度 0%，待启动
>
> 打开看板查看甘特图：https://xxx.feishu.cn/base/app_sum001?table=tblSUM&view=viwPER

---

## 示例 3：一键刷新所有项目（refreshAll）

### 用户输入

```
刷新汇总看板
```

> 用户无需提供任何配置，`summary_config` 自动从 `summary-config.yaml` 读取。

### Agent 执行过程

**Step 0：加载 summary_config**

从 `summary-config.yaml` 读取配置。

**Step 1：读取项目注册表**

```bash
lark-cli base +record-list --as user --base-token app_sum001 --table-id tblREG
```

返回：

| 项目名称 | base_token | table_id | 状态 |
|---------|-----------|----------|------|
| 用户系统 | app_abc123 | tblXXX | 启用 |
| 支付模块 | app_def456 | tblYYY | 启用 |
| 旧项目 | app_old789 | tblZZZ | 停用 |

筛选后得到 2 个启用项目。

**Step 2：逐个同步**

对「用户系统」和「支付模块」分别执行 syncProject 流程（读取项目主表 → 按负责人聚合 → 写入汇总表）。

```bash
# 同步项目1：用户系统
lark-cli base +record-list --as user --base-token app_abc123 --table-id tblXXX
# → 聚合后写入 3 条记录（张三、李四、王五）

# 同步项目2：支付模块
lark-cli base +record-list --as user --base-token app_def456 --table-id tblYYY
# → 聚合后写入 2 条记录（李四、王五）
```

### 最终输出

> 汇总看板已刷新，共同步 2 个项目：
> - 用户系统：同步 3 人（张三、李四、王五）
> - 支付模块：同步 2 人（李四、王五）
> - 旧项目：已停用，跳过
>
> 打开看板查看甘特图：https://xxx.feishu.cn/base/app_sum001?table=tblSUM&view=viwPER
