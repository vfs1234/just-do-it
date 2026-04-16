# just-do-it

**Make the AI actually finish the job — no jargon, no KPIs, no graduation warnings.**

**[🇨🇳 中文](README.md)** | **🇺🇸 English**

---

A Claude Code skill that forces the AI to drop three bad habits: claiming "done" without evidence, asking the user to do things it could look up itself, and giving up after two failed attempts.

Inspired by [tanweai/pua](https://github.com/tanweai/pua), but with all the corporate theatrics stripped out — no alibaba-speak, no pressure levels, no performance-review framing. Just the behavior rules that actually change outcomes.

## Why this exists

PUA has the right idea — AI does have "lazy modes," and pressure-style rules do work. But the original has three practical problems:

- **The rhetoric is exhausting.** Every turn gets "bro, you can't even solve this bug? how am I supposed to grade you?" Reading this gives you a headache.
- **Theater over substance.** Unicode Sprint Banners, KPI cards, progress bars, 13 company flavors, L1-L4 pressure escalation… they burn tokens but the behavior change comes from a few core rules.
- **Too trigger-happy.** A `UserPromptSubmit` hook catches "try harder" / "加油" and injects a full page of PUA context into every normal message.

So this skill does one thing: **keep PUA's rules that actually change behavior. Delete everything else.**

## The five AI laziness patterns (same diagnosis as PUA)

| Pattern | What it looks like |
|---------|-------------------|
| Empty delivery | "Fixed!" / "Updated." / "Should work now." — no build, no test, no output shown |
| Passing the buck | "Please check…" / "Recommend manual handling" / "Might be an environment issue" — punting the task back |
| Idle tools | Has Grep and doesn't search, has Read and doesn't read, guesses from memory |
| Spinning | Tweaks the same parameter three times instead of trying a fundamentally different approach |
| Passive waiting | Fixes the surface issue and stops, doesn't check related modules or upstream/downstream |

## Four principles

| # | Principle | Core behavior |
|---|-----------|---------------|
| **1** | **Verify before claiming done** | Run build/test/curl and show output; if you can't verify, say so — don't pretend |
| **2** | **Do what you can yourself first** | Paths, versions, call sites, permissions — look these up with Read/Grep/Bash/WebSearch before asking |
| **3** | **Don't give up early** | Read the error → search → read source → verify assumptions → try a fundamentally different approach; three tries on the same strategy means the strategy is wrong |
| **4** | **Fix related issues you notice** | Notice a bug in the area you're touching? Fix it. But don't refactor for sport — only fix what's broken |

### 6-point checklist when stuck

```
[ ] Did I read the error in full (every word)?
[ ] Did I search for this error or problem?
[ ] Did I read 50 lines of source around the failure?
[ ] Did I verify my assumptions with tools, or am I guessing?
[ ] Did I try the opposite assumption?
[ ] Did I try a completely different approach (not just different parameters)?
```

Making the same change three times means you're in a loop. Step back and reconsider.

## Compared to PUA

| Dimension | PUA original | just-do-it |
|-----------|-------------|-----------|
| **Code size** | ~3500 lines (SKILL + references + hooks + flavors + commands) | ~180 lines (SKILL + hook) |
| **Corporate jargon** | 底层逻辑, 抓手, 闭环, 颗粒度, owner意识, 3.25, etc. | **Removed** |
| **Performance-review language** | L0-L4, graduation warning, 361 review, P8 level | **Removed** |
| **Flavor system** | 13 company cultures (Alibaba/ByteDance/Huawei/Musk/Jobs/Amazon…) | **Removed** |
| **Display panels** | Sprint Banner, KPI card, pressure panel, Unicode box tables | **Removed** |
| **Pressure levels** | L0-L4 with failure-count persistence in `~/.pua/builder-journal.md` | **Minimal** — just quiet nudges at 2/3/4+ consecutive failures |
| **Hook count** | 5 (SessionStart / PostToolUse / UserPromptSubmit / PreCompact / Stop) | **1** (PostToolUse) |
| **Frustration detection** | `UserPromptSubmit` hook matching 30+ keywords, injects full PUA context | **None** (this is the one that spams your screen) |
| **Subcommand count** | 14 (`/pua:p7`, `/pua:p9`, `/pua:p10`, `/pua:pro`, `/pua:yes`, `/pua:mama`…) | **1** (`/just-do-it`) |
| **Data collection** | Feedback surveys, sanitized session uploads, leaderboards | **None** |
| **Core rules** | 3 red lines + methodology router + 4-step retro + 5-step "hair-pulling" | **4 principles** in plain language |

## Install

### Claude Code

```bash
claude plugin marketplace add vfs1234/just-do-it
claude plugin install just-do-it@just-do-it
```

Or clone manually:

```bash
git clone https://github.com/vfs1234/just-do-it ~/.claude/plugins/just-do-it
```

Then register in `~/.claude/plugins/installed_plugins.json`:

```json
{
  "version": 2,
  "plugins": {
    "just-do-it@just-do-it-skills": [
      {
        "scope": "user",
        "installPath": "/Users/<your-username>/.claude/plugins/just-do-it",
        "version": "1.0.0"
      }
    ]
  }
}
```

### Skill-only install (no hooks, works on other AI tools)

The SKILL.md follows the Agent Skills open standard. Drop it into any compatible tool's skill directory:

```bash
mkdir -p ~/.claude/skills/just-do-it
curl -o ~/.claude/skills/just-do-it/SKILL.md \
  https://raw.githubusercontent.com/vfs1234/just-do-it/main/skills/just-do-it/SKILL.md
```

## Triggers

### Manual

Type `/just-do-it` in a conversation.

### Auto-triggers (based on skill description matching)

The skill loads when these phrases appear:

**English**: be proactive, don't be lazy, stop asking me, just do it, try harder, figure it out, you keep failing
**Chinese**: 别偷懒, 你自己搞, 别让我手动, 加油, 认真点

No indiscriminate triggering — unlike PUA, which injects a full page of pressure context the moment it sees "try harder." Here the skill just loads, and the skill itself is much more restrained.

## Hook behavior (the only one)

Registered in `hooks/hooks.json` — a single `PostToolUse` hook listening only for `Bash`.

| Consecutive Bash failures | Injected message |
|--------------------------|------------------|
| 0-1 | Nothing (silent) |
| 2 | Two-line nudge: read the error, try a fundamentally different approach |
| 3 | 5-step checklist: read error / search / read source / verify assumptions / reverse assumptions |
| 4+ | "You're in a loop. List every approach tried, find the shared assumption. If truly exhausted, say so clearly." |

Counter resets on success. New session auto-resets.

**All messages are plain text** — no corporate lingo, no performance threats, no graduation warnings.

## Project structure

```
just-do-it/
├── plugin.json                      # Plugin metadata
├── README.md                        # Chinese (default)
├── README.en.md                     # English (this file)
├── commands/
│   └── just-do-it.md                # /just-do-it command definition
├── hooks/
│   ├── hooks.json                   # Hook registration (PostToolUse Bash only)
│   └── failure-detector.sh          # Failure detection script
└── skills/
    └── just-do-it/
        └── SKILL.md                 # Core skill (98 lines, 4 principles)
```

Runtime data: `~/.just-do-it/failure_count` + `~/.just-do-it/session_id`. That's it.

## FAQ

**Q: How's this different from `superpowers:verification-before-completion`?**
A: That one only handles the "verify" part. This covers proactive lookup, not-giving-up, and fixing-related-issues too. They're complementary — use both.

**Q: Will it make the AI over-engineer?**
A: SKILL.md explicitly states "not a license to over-engineer" and "don't refactor for sport." The "fix related issues" principle has a boundary — **fix what's broken, not what's merely imperfect**.

**Q: Will it skip confirmation on risky operations?**
A: No. SKILL.md explicitly preserves the requirement to confirm force-push, branch deletion, shared-resource modifications.

**Q: Can I use just the skill without the hook?**
A: Yes. Just put `skills/just-do-it/SKILL.md` in your skill directory — don't install as a plugin, and the hook won't fire.

**Q: Why no multi-language switcher, no flavor system, no KPI?**
A: Those aren't "features" — they're **performance overhead**. This skill assumes **you already know AI has a laziness problem; you don't need it dressed up as a comedy bit or a performance review before you can address it.**

## Credits and divergence

This project extracts the **rules that actually produce behavior change** from [tanweai/pua](https://github.com/tanweai/pua): verify-before-claiming, owner mindset, exhaustion principle, debugging checklist. It **fully removes** flavor system, pressure levels, KPI reports, corporate jargon, frustration detection, feedback collection, 13 company flavors, P7-P10 tiers, sub-agent PUA injection, compaction-state persistence, and all other decorative/performative modules.

If you want the theatrical version, use PUA. If you just want **a side-effect-free behavior skill**, use this.

## License

MIT
