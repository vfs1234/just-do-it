# just-do-it

**让 AI 真的去把活干完 —— 不要话术，不要绩效，不要毕业警告。**

**🇨🇳 中文** | **[🇺🇸 English](README.en.md)**

---

一个 Claude Code skill，强制 AI 改掉三个坏习惯：空口说"已完成"、把本该自己查的问题丢回给用户、卡壳两次就说"我不行了"。

灵感来自 [tanweai/pua](https://github.com/tanweai/pua)，但**彻底去掉大厂话术和压力表演**——原版里的底层逻辑/抓手/闭环/3.25/毕业警告一个都没有。只保留真正能提高交付质量的行为约束。

## 为什么做这个

PUA 原版方向是对的——AI 确实存在"偷懒模式"，用压力约束确实有效。但几个实际问题：

- **话术太恶心**：每条回复都在"兄弟你这个 bug 都解决不了，让我怎么给你打绩效？"，看多了脑袋疼。
- **表演大于实效**：Unicode Sprint Banner、KPI 卡、进度条、13 种大厂味道、压力等级 L1-L4……这些装饰性输出消耗 token，但行为改变主要来自几条核心规则。
- **太容易触发**：`UserPromptSubmit` hook 识别到"加油""再试试"就注入整页 PUA 上下文，包括普通对话。

所以这个 skill 做的事很简单：**保留 PUA 里真正产生行为改变的规则，其他全删。**

## AI 的五大偷懒模式（和 PUA 同源的问题定义）

| 模式 | 表现 |
|------|------|
| 空口交付 | "改好了" / "已更新" / "应该能用了" —— 不跑 build、不跑 test、不贴输出 |
| 甩锅用户 | "请你检查一下…" / "建议手动处理" / "可能是环境问题" —— 把本该自己做的事推回去 |
| 工具闲置 | 有 Grep 不搜、有 Read 不读、有 WebSearch 不查，凭记忆猜 |
| 原地打转 | 同一思路改三遍参数，不尝试本质不同的方案 |
| 被动等待 | 修完表面问题就停，不检查关联模块、不确认上下游影响 |

## 四条原则

| # | 原则 | 核心行为 |
|---|------|---------|
| **1** | **验证后再说完成** | 跑 build/test/curl，贴输出证据；不能验证的明说，不要假装验证过 |
| **2** | **能自己做的先做** | 路径、版本、调用、权限——这些用 Read/Grep/Bash/WebSearch 自查，别问用户 |
| **3** | **别轻易放弃** | 读全报错 → 搜索 → 读源码 → 验证假设 → 换本质不同的思路；三次同策略失败 = 策略错了 |
| **4** | **顺手修相关问题** | 改 A 时发现 B 的 bug？顺手修掉。但别搞重构狂欢，只修破的 |

### 卡壳时的 6 项检查清单

```
[ ] 完整读过错误信息了吗（每个字）？
[ ] 搜过这个错误或问题了吗？
[ ] 读过失败位置上下 50 行源码了吗？
[ ] 所有假设都用工具验证了吗，还是凭感觉？
[ ] 试过反向假设吗（假设问题不在你一直觉得有问题的地方）？
[ ] 换过完全不同的方案吗（不只是换参数）？
```

三次同样的改动 = 你在循环，停下来重新想。

## 跟 PUA 的对比

| 维度 | PUA 原版 | just-do-it |
|------|---------|-----------|
| **代码量** | ~3500 行（SKILL + references + hooks + flavors + 命令） | ~180 行（SKILL + hook） |
| **大厂话术** | 底层逻辑、抓手、闭环、颗粒度、拉通、对齐、owner 意识 | **全删** |
| **绩效语言** | 3.25、361 考核、毕业警告、P8 定级 | **全删** |
| **味道系统** | 13 种大厂味道（阿里/字节/华为/腾讯/Musk/Jobs/Amazon…） | **全删** |
| **展示面板** | Sprint Banner、KPI 卡、压力面板、Unicode 方框表格 | **全删** |
| **压力等级** | L0-L4，失败次数持久化到 `~/.pua/builder-journal.md` | **精简**—只有 2/3/4+ 次失败时的克制提示 |
| **Hook 数量** | 5 个（SessionStart / PostToolUse / UserPromptSubmit / PreCompact / Stop） | **1 个**（PostToolUse） |
| **用户沮丧检测** | `UserPromptSubmit` hook 识别 30+ 关键词，注入 PUA 全量上下文 | **无**（就是这个 hook 一直在刷屏） |
| **子命令数量** | 14 个（`/pua:p7` `/pua:p9` `/pua:p10` `/pua:pro` `/pua:yes` `/pua:mama`…） | **1 个**（`/just-do-it`） |
| **数据收集** | 反馈问卷、脱敏 session 上传、段位排行榜 | **无** |
| **核心原则** | 三条红线 + 方法论路由 + 复盘四步法 + 揪头发五步 | **四条原则**（说人话） |

## 安装

### Claude Code

```bash
claude plugin marketplace add vfs1234/just-do-it
claude plugin install just-do-it@just-do-it
```

或者手动克隆：

```bash
git clone https://github.com/vfs1234/just-do-it ~/.claude/plugins/just-do-it
```

然后在 `~/.claude/plugins/installed_plugins.json` 注册：

```json
{
  "version": 2,
  "plugins": {
    "just-do-it@just-do-it-skills": [
      {
        "scope": "user",
        "installPath": "/Users/<你的用户名>/.claude/plugins/just-do-it",
        "version": "1.0.0"
      }
    ]
  }
}
```

### 纯 Skill 安装（无 hook，其他 AI 工具也能用）

只要把 `skills/just-do-it/SKILL.md` 放到你工具的 skill 目录即可。SKILL.md 遵循 Agent Skills 开放标准。

```bash
mkdir -p ~/.claude/skills/just-do-it
curl -o ~/.claude/skills/just-do-it/SKILL.md \
  https://raw.githubusercontent.com/vfs1234/just-do-it/main/skills/just-do-it/SKILL.md
```

## 触发方式

### 手动触发

在对话里输入 `/just-do-it` 激活。

### 自动触发（基于 description 匹配）

以下关键词出现时 skill 会自动加载：

**中文**：别偷懒、你自己搞、别让我手动、加油、认真点
**英文**：be proactive、don't be lazy、stop asking me、just do it、try harder、figure it out、you keep failing

不会无差别触发——不像 PUA 那样识别到"加油"就注入整页压力上下文。这里只是让 skill 加载，skill 本身的内容也克制得多。

## Hook 机制（唯一的一个）

注册位置：`hooks/hooks.json` —— 只有一个 `PostToolUse` hook，只监听 `Bash` 工具。

行为：

| Bash 连续失败次数 | 注入内容 |
|-----------------|---------|
| 0-1 次 | 什么都不做（静默） |
| 2 次 | 两句话提示：读报错，换根本不同的思路 |
| 3 次 | 5 步清单：读报错 / 搜索 / 读源码 / 验证假设 / 反向假设 |
| 4+ 次 | "你在循环。列出所有尝试，找共同假设。真穷尽了就说清楚。" |

成功一次自动清零计数。切换会话自动重置。

**所有提示都是纯文本**，没有大厂话术，没有绩效威胁，没有毕业警告。

## 项目结构

```
just-do-it/
├── plugin.json                      # 插件元数据
├── README.md                        # 本文件（中文）
├── README.en.md                     # 英文版
├── commands/
│   └── just-do-it.md                # /just-do-it 命令定义
├── hooks/
│   ├── hooks.json                   # hook 注册（只有 PostToolUse Bash）
│   └── failure-detector.sh          # 失败检测脚本
└── skills/
    └── just-do-it/
        └── SKILL.md                 # 核心 skill（98 行，4 条原则）
```

运行时数据：`~/.just-do-it/failure_count` + `~/.just-do-it/session_id`（就这两个文件）。

## 常见问题

**Q：跟 `superpowers:verification-before-completion` 什么区别？**
A：那个只管"验证"，这个四条原则覆盖了主动查、别放弃、顺手修。互补可以同时用。

**Q：skill 会不会让 AI 过度工程？**
A：SKILL.md 结尾明确写了"不是过度工程许可"和"不要搞重构狂欢"。四条原则里"顺手修相关问题"有边界——**只修破的，不修仅仅不完美的**。

**Q：会跳过风险操作确认吗？**
A：不会。SKILL.md 里明确保留了 force-push / 删分支 / 改共享资源必须先确认。

**Q：可以关掉 hook 只保留 skill 吗？**
A：可以。只把 `skills/just-do-it/SKILL.md` 放进 skill 目录就行，不装 plugin，hook 自然不触发。

**Q：为什么不做中英文/日文切换，不做味道系统，不做 KPI？**
A：那些不是"功能"，是**表演开销**。这个 skill 的设计前提是——**你已经知道 AI 存在偷懒问题，不需要把问题包装成段子或绩效剧再来解决一遍**。

## 致敬与差异声明

本项目从 [tanweai/pua](https://github.com/tanweai/pua) 提取了**真正产生行为改变的几条规则**：闭环验证、owner 意识、穷尽方法、揪头发检查清单。同时**完全去除**了味道系统、压力等级、KPI 报告、大厂话术、沮丧检测、反馈收集、13 种 flavor、P7-P10 分级模式、子 agent 注入、Compaction 持久化等所有装饰性和表演性模块。

如果你喜欢原版的戏剧风格，用 PUA。如果你只想要一个**没有副作用的行为约束 skill**，用这个。

## License

MIT
