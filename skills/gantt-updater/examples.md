# 进度更新示例

## 示例 1：从纯文字更新进度

### 用户输入

```
帮我更新甘特图进度，以下是今天日例会的纪要：

gantt_config:
  base_token: "app_abc123"
  main_table_id: "tblXXX"
  log_table_id: "tblLOG"

今天日例会纪要：
1. 用户注册登录接口已经完成了开发，明天开始联调
2. 登录注册页面做了大概一半，预计后天完成
3. 消息推送服务遇到了点问题，第三方 SDK 有 bug，暂时被阻塞了
4. 用户权限管理还没开始
```

### Agent 执行过程

**Step 1：读取主表现有记录**

```bash
lark-cli base +record-list --as user --base-token app_abc123 --table-id tblXXX --format json
```

返回当前 7 条任务记录（均为"待启动"、进度 0%）。

**Step 2：LLM 提取任务进展**

注入任务清单 + 纪要内容到 Prompt，LLM 输出：

```json
[
  {
    "task_name": "用户注册登录接口",
    "status": "进行中",
    "progress": 70,
    "summary": "开发完成，明天开始联调",
    "confidence": "high"
  },
  {
    "task_name": "登录注册页面",
    "status": "进行中",
    "progress": 50,
    "summary": "完成约50%，预计后天完成",
    "confidence": "high"
  },
  {
    "task_name": "消息推送服务",
    "status": "已阻塞",
    "progress": 30,
    "summary": "第三方SDK有bug导致阻塞",
    "confidence": "high"
  },
  {
    "task_name": "用户权限管理",
    "status": "待启动",
    "progress": 0,
    "summary": "尚未开始",
    "confidence": "high"
  }
]
```

**Step 3：匹配并更新**

对 4 条匹配结果逐条更新：

```bash
# 更新：用户注册登录接口 → 进行中 70%
lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblXXX --record-id rec001 --json '{"当前状态":"进行中","完成进度":70}'

# 追加日志
lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblLOG --json '{"日志标题":"用户注册登录接口 - 2026-06-05","关联任务":[{"id":"rec001"}],"日期":"2026-06-05 00:00:00","进展摘要":"开发完成，明天开始联调","纪要来源":"手动输入"}'

# 更新：登录注册页面 → 进行中 50%
lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblXXX --record-id rec003 --json '{"当前状态":"进行中","完成进度":50}'

lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblLOG --json '{"日志标题":"登录注册页面 - 2026-06-05","关联任务":[{"id":"rec003"}],"日期":"2026-06-05 00:00:00","进展摘要":"完成约50%，预计后天完成","纪要来源":"手动输入"}'

# 更新：消息推送服务 → 已阻塞 30%
lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblXXX --record-id rec004 --json '{"当前状态":"已阻塞","完成进度":30}'

lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblLOG --json '{"日志标题":"消息推送服务 - 2026-06-05","关联任务":[{"id":"rec004"}],"日期":"2026-06-05 00:00:00","进展摘要":"第三方SDK有bug导致阻塞","纪要来源":"手动输入"}'

# 用户权限管理 — 状态和进度均未变化，不更新主表，但追加日志
lark-cli base +record-upsert --as user --base-token app_abc123 --table-id tblLOG --json '{"日志标题":"用户权限管理 - 2026-06-05","关联任务":[{"id":"rec002"}],"日期":"2026-06-05 00:00:00","进展摘要":"尚未开始","纪要来源":"手动输入"}'
```

### 最终输出

> 甘特图进度已更新（2026-06-05）
>
> **已更新 3 个任务：**
> - 用户注册登录接口 → 进行中（70%）：开发完成，明天开始联调
> - 登录注册页面 → 进行中（50%）：完成约50%，预计后天完成
> - 消息推送服务 → 已阻塞（30%）：第三方SDK有bug导致阻塞
>
> **未变化 4 个任务：** 用户权限管理、消息中心页面、集成测试、UAT 验收
>
> 甘特图链接：https://xxx.feishu.cn/base/app_abc123?table=tblXXX&view=viwGGG

---

## 示例 2：从飞书妙记链接更新

### 用户输入

```
同步甘特图 https://xxx.feishu.cn/minutes/obcnq3b9jl72l83w4f14xxxx

gantt_config:
  base_token: "app_abc123"
  main_table_id: "tblXXX"
  log_table_id: "tblLOG"
```

### Agent 执行过程

**Step 1：提取 minute_token 并获取纪要**

```bash
lark-cli vc +notes --as user --minute-tokens obcnq3b9jl72l83w4f14xxxx --format json
```

**Step 2-4：同示例 1**

后续流程与示例 1 完全一致，仅 `纪要来源` 字段变为妙记链接。

---

## 示例 3：自动搜索日例会（定时模式）

### 触发

每工作日 18:00 自动执行，或用户输入"同步甘特图"（不附带妙记链接或文字）。

### Agent 执行过程

**Step 1：搜索当天日例会**

```bash
lark-cli vc +search --as user --query "日例会" --start "2026-06-05T00:00+08:00" --end "2026-06-05T23:59+08:00" --format json
```

如果搜到多个结果，取最近的一条（按时间排序）。

**Step 2：获取纪要**

```bash
lark-cli vc +notes --as user --meeting-ids <MEETING_ID> --format json
```

**Step 3-5：同示例 1**

后续流程与示例 1 一致，`纪要来源` 字段为妙记对应的 URL。

如果搜不到日例会：

> 今天未找到匹配的日例会记录。你可以：
> 1. 直接粘贴会议纪要文字给我
> 2. 提供妙记链接让我同步
