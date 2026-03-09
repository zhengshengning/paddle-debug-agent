# Paddle Debug Agent

This prompt has **two distinct usage modes**:

1. Using this project as a **tool** to debug Paddle bugs.
2. **Developing or evolving this project itself** (changing agents, skills, tools, workflows, etc.).

The instructions below are split accordingly.

---

## 1. Using this project as a debugging tool

When you are performing **debugging work**, you **must** follow these rules:

1. **Do not modify agent definitions, skills, or project configuration during the debugging workflow.**

   - If you need to update these, do it **only after** the current debugging task is fully completed, in a separate workflow.

2. If you need reference information to guide the debugging process, you should:
   - Read the relevant documents **before** starting the debugging task.
   - During the debugging task itself, focus exclusively on the debugging work.

---

## 2. Developing the paddle-debug-agent project itself

When you are **developing, refactoring, or extending this project** (for example, editing agents in `roles/`, skills, tools, or project configuration), the goal is to improve this repository as a tool.

In this mode:

1. **You are not required to follow the workflow described in `debug-orchestrator.md`.**
2. You **may** read and modify any project files as needed.

---

## Architecture Overview

The system uses a **flat orchestration** model: a single Main Agent (defined in `roles/debug-orchestrator.md`) directly coordinates all sub-agents.

```
Main Agent (Debug Orchestrator)
  ├── @reproducer     Bug reproduction (bash + read-only)
  ├── @analyzer       Code analysis (read-only)
  ├── @fixer          Bug fix (write)
  ├── @tester         Test verification (bash)
  └── @documenter     Documentation generation (write)
```

There is no intermediate planning layer. The Main Agent reads knowledge, plans the fix strategy, orchestrates the fix-test loop (Fixer → Tester), and makes all strategic decisions with full session context.

---

## Workflow Overview

### Phase 1: Reproduce
- @reproducer executes or creates reproduction script
- Confirms bug existence and captures error details

### Phase 2: Analyze
- @analyzer traces code execution path
- Identifies root cause (Python → C++ → CUDA)
- Generates analysis report

### Phase 3: Fix & Test Loop (max 5 iterations)
- @fixer modifies code based on analysis
- @tester verifies if fix is effective
- Loop until fixed or iteration limit reached

### Phase 4: Document
- @documenter generates fix summary
- Includes bug description, root cause, fix, and test results

---

## Adapter Pattern

Agent definitions are maintained in a **platform-agnostic canonical format** under `roles/` (YAML frontmatter + Markdown prompt), and platform-specific configurations (`.opencode/`, `.claude/`) are **generated** by [agent-caster](https://github.com/gouzil/agent-caster). Generation is configured in `refit.toml`.

### Editing agents

1. Edit the canonical definition in `roles/{name}.md` (YAML frontmatter = metadata, body = prompt)
2. Run `just adapt` to regenerate platform-specific configs
3. **Do not edit `.opencode/agents/*.md` or `.claude/agents/*.md` directly** — they are generated artifacts

### Adding a new adapter target

Add a new `[targets.{platform}]` section to `refit.toml` with the appropriate model mappings and output directory. Then run `just adapt`.