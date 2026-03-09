# Paddle Debug 知识库

本目录包含 **人工维护的 Paddle 调试相关知识**，供 Paddle Debug Agent 系统的各个智能体**只读访问**。

## ?? 访问权限

- **智能体权限**: 只读（Read-only）
- **维护方式**: 人工编辑和更新
- **版本控制**: 通过 Git 管理

**重要**: 智能体不得修改此目录下的任何内容。

---

## 📂 目录结构

```
knowledge/
├── commons/              # 通用调试知识
│   ├── error-patterns.md # 常见错误模式
│   └── debug-tips.md     # 调试技巧
└── paddle/               # Paddle 特定知识
    ├── architecture.md   # Paddle 架构概述
    ├── common-bugs.md    # 常见 Bug 类型
    └── build-system.md   # 构建系统说明
```

---

## 📖 各目录说明

### `commons/` - 通用调试知识

包含通用的软件调试知识：
- 错误模式识别
- 调试方法论
- 日志分析技巧

**目标读者**: 所有智能体

### `paddle/` - Paddle 特定知识

包含 Paddle 框架特定的知识：
- 代码架构和目录结构
- 常见 Bug 类型和原因
- 构建系统和测试框架

**目标读者**: @analyzer, @fixer

---

## ✍️ 贡献指南

### 文件模板

```markdown
---
title: {知识点标题}
category: {commons|paddle}
created_at: {YYYY-MM-DD}
updated_at: {YYYY-MM-DD}
tags: [tag1, tag2]
target_agents: [analyzer, fixer, ...]
summary: {一句话概述}
---

## 概述

{详细说明}

## 使用场景

{何时使用}

## 示例

{代码或配置示例}

## 相关知识

- 链接到其他相关文档
```

---

## 🔄 与会话数据的关系

| 特性 | `knowledge/` (人工) | `.pda/sessions/` (自动) |
|------|---------------------|-------------------------|
| **内容来源** | 人工编写和维护 | 智能体自动生成 |
| **智能体权限** | 只读 (Read-only) | 读写 (Read-Write) |
| **内容性质** | 通用知识、最佳实践 | 特定任务的执行记录 |
| **更新频率** | 按需更新 | 每次任务自动更新 |