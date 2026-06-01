# 进度更新规则

本文档定义进度提取、匹配更新、IM 摘要等完整规则。

## 1. 纪要获取

### 1.1 飞书妙记（自动模式）

搜索当天日例会并拉取纪要内容：

```bash
# 搜索今天的日例会
lark-cli vc +search --as user --query "日例会" --start <TODAY>T00:00+08:00 --end <TODAY>T23:59+08:00 --format json

# 从搜索结果中获取 meeting_id，拉取纪要
lark-cli vc +notes --as user --meeting-ids <MEETING_ID> --format json
```

如果 `+notes` 返回 `note_doc_token`，读取文档获取总结和待办：

```bash
lark-cli docs +fetch --as user --doc <note_doc_token> --format pretty
```

如果返回 `minute_token`，也可以通过妙记路径获取 AI 产物：

```bash
lark-cli vc +notes --as user --minute-tokens <MINUTE_TOKEN> --format json
```

### 1.2 飞书妙记链接（手动模式）

从用户提供的妙记 URL 提取 `minute_token`：

```
https://xxxxx.feishu.cn/minutes/obcnq3b9jl72l83w4f14xxxx
                                  ^^^^^^^^^^^^^^^^^^^^^^^^^
                                  这是 minute_token
```

```bash
lark-cli vc +notes --as user --minute-tokens <MINUTE_TOKEN> --format json
```

### 1.3 纯文字稿（手动模式）

直接使用用户粘贴的文字内容，跳过上述获取步骤。

---

## 2. LLM 提取 Prompt

以下 Prompt 用于从纪要内容中提取任务进展。`{TASK_LIST}` 和 `{NOTES_CONTENT}` 为运行时注入的变量。

```
你是一个项目进度分析助手。请从以下会议纪要中提取每个任务的进展信息。

【当前甘特图任务清单】
{TASK_LIST}

【会议纪要内容】
{NOTES_CONTENT}

请以 JSON 数组格式输出，每个元素包含：
- task_name: 匹配到的任务名称（必须与清单中的名称尽量一致）
- status: 状态（待启动 | 进行中 | 已阻塞 | 已完成）
- progress: 完成百分比（0-100 整数）
- summary: 一句话进展摘要
- confidence: 匹配置信度（high | medium | low）

规则：
1. 只输出在纪要中被提及的任务，未提及的不要输出
2. 任务名称要与清单中的名称模糊匹配，优先精确匹配
3. 如果纪要中的表述与清单中的任务不能确定对应关系，confidence 标为 low
4. 进度估算规则见下方"进度估算规则表"
5. 如果纪要明确说"完成"、"上线"、"done"，状态设为"已完成"，进度设为 100
6. 如果纪要提到"阻塞"、"卡住"、"等待"、"blocked"，状态设为"已阻塞"
7. 如果任务在纪要中有进展讨论但未标明完成，状态设为"进行中"

只输出 JSON 数组，不要添加其他文字。
```

---

## 3. 进度估算规则表

当纪要未给出精确百分比时，按以下规则估算：

| 纪要关键词/表述 | 状态 | 进度 |
|----------------|------|------|
| 还没开始 / 待启动 / 未开始 | 待启动 | 0% |
| 刚开始 / 开始做了 / 启动了 | 进行中 | 10% |
| 在做了 / 开发中 / 编码中 | 进行中 | 30% |
| 做了一半 / 基本功能完成 | 进行中 | 50% |
| 差不多了 / 快完了 / 收尾中 | 进行中 | 80% |
| 在测试 / 提测了 / 联调中 | 进行中 | 70% |
| 测试通过 / 验收中 | 进行中 | 90% |
| 完成 / 上线 / done / 已交付 | 已完成 | 100% |
| 阻塞 / 卡住 / blocked / 等待依赖 | 已阻塞 | 保持当前进度 |

---

## 4. 匹配与更新规则

### 4.1 任务匹配策略

1. **精确匹配**：纪要中的任务名与甘特图任务名完全一致
2. **模糊匹配**：包含关系或关键词重叠度 > 60%
3. **辅助确认**：同时比对负责角色，角色一致可提升 confidence
4. **多匹配处理**：一个纪要条目匹配到多个任务时，标记 confidence=low，由 agent 判断最佳匹配

### 4.2 更新逻辑

读取主表现有记录：

```bash
lark-cli base +record-list --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --format json
```

对每条匹配到的任务：

**主表更新**：

```bash
lark-cli base +record-upsert --as user \
  --base-token <BASE_TOKEN> --table-id <TABLE_ID> --record-id <RECORD_ID> \
  --json '{"当前状态": "<新状态>", "完成进度": <新进度>}'
```

**子表追加日志**：

```bash
lark-cli base +record-upsert --as user \
  --base-token <BASE_TOKEN> --table-id <LOG_TABLE_ID> \
  --json '{
    "日志标题": "<任务名称> - <日期>",
    "关联任务": [{"id": "<主表record_id>"}],
    "日期": "<TODAY> 00:00:00",
    "进展摘要": "<LLM提取的摘要>",
    "纪要来源": "<妙记链接或手动输入>"
  }'
```

### 4.3 手动修正保护

在更新前先检查当前进度：

```
if 当前进度（主表） > LLM 估算进度:
    不覆盖进度（PM 手动调过的优先）
    在子表日志中备注"LLM 估算进度 X%，低于手动设置的 Y%，已跳过"
```

### 4.4 幂等保护

更新前检查子表是否已有当天该纪要来源的日志：

```
检查：子表中是否已存在 关联任务 = 该记录 AND 日期 = 今天 AND 纪要来源 = 相同来源
如果存在：更新该条日志（不新增），主表正常更新
如果不存在：新增日志条目
```

---

## 5. IM 摘要模板

当 `send_im_summary = true` 时，发送以下格式的 IM 消息：

```
📊 甘特图进度更新 - {日期}

来源：{纪要来源（妙记标题或"手动输入")}

✅ 已更新：
• {任务名称} → {状态}（{进度}%）：{摘要}
• {任务名称} → {状态}（{进度}%）：{摘要}

⏭️ 未变化：{N} 个任务未在纪要中提及
⚠️ 低置信匹配：
• {任务名称}：{原因}

🔗 甘特图：{base_url}
```

---

## 6. 失败处理策略

| 场景 | 处理方式 |
|------|---------|
| 搜不到当天日例会 | 提示用户"今天未找到匹配的日例会，可以手动粘贴会议纪要" |
| 妙记无纪要内容 | 提示用户"该妙记暂无可用的纪要内容" |
| LLM 提取结果为空 | 提示用户"纪要中未识别到与甘特图任务相关的进展" |
| 某条记录更新失败 | 跳过该条，继续更新其余任务，最终汇总失败列表 |
| gantt_config 不完整 | 提示用户补充必要的配置信息（base_token、table_id） |
| 权限不足 | 提示用户执行认证：`lark-cli auth login --domain base --domain vc` |

---

## 7. 工具命令速查

| 步骤 | 命令 |
|------|------|
| 搜索会议 | `lark-cli vc +search --as user --query "<关键词>" --start <起始> --end <截止>` |
| 获取纪要（meeting_id） | `lark-cli vc +notes --as user --meeting-ids <ID>` |
| 获取纪要（minute_token） | `lark-cli vc +notes --as user --minute-tokens <TOKEN>` |
| 读取文档内容 | `lark-cli docs +fetch --as user --doc <DOC_TOKEN>` |
| 读取主表记录 | `lark-cli base +record-list --as user --base-token <TOKEN> --table-id <ID>` |
| 更新主表记录 | `lark-cli base +record-upsert --as user --base-token <TOKEN> --table-id <ID> --record-id <REC_ID> --json '<JSON>'` |
| 追加子表日志 | `lark-cli base +record-upsert --as user --base-token <TOKEN> --table-id <LOG_TABLE_ID> --json '<JSON>'` |
| 读取汇总表记录 | `lark-cli base +record-list --as user --base-token <SUMMARY_TOKEN> --table-id <SUMMARY_TABLE_ID>` |
| 写入/更新汇总表 | `lark-cli base +record-upsert --as user --base-token <SUMMARY_TOKEN> --table-id <SUMMARY_TABLE_ID> [--record-id <ID>] --json '<JSON>'` |
| 发送 IM 消息 | `lark-cli im +send --receive-id <ID> --msg-type text --content '<内容>'` |
