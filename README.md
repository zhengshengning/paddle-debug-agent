# Paddle Debug Agent（Paddle 调试智能体）

自动调试 Paddle 框架中的 Bug，通过「复现问题 → 分析代码 → 修复 Bug → 验证测试 → 生成文档」的闭环流程，辅助完成 Bug 修复工作。

## 系统架构

```
Main Agent (Debug Orchestrator)
  ├── @reproducer     Bug 复现（bash + 只读）
  ├── @analyzer       代码分析（只读）
  ├── @fixer          Bug 修复（写）
  ├── @tester         测试验证（bash）
  └── @documenter     文档生成（写）
```

## 准备工作

在开始前，建议你已经具备：

- 一台可编译 Paddle 的开发环境（Linux，已安装 CMake、Ninja、CUDA 等编译依赖）
- GitHub 账户，以及对 Paddle 相关仓库的访问权限
- 基本的 Paddle 使用与 C++ / Python 调试能力

## 安装与初始化

### 1. 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/your-repo/paddle-debug-agent/main/install.sh | bash
```

### 2. 手动安装


```bash
# 克隆项目
git clone https://github.com/your-repo/paddle-debug-agent.git
cd paddle-debug-agent

# 安装依赖
just setup

# 克隆 Paddle 仓库（可选）
just setup-repos <your_github_username>
```

## 启动调试任务

### 基本用法

```bash
just debug-start "<bug_description>" "<repro_script_or_issue_url>"
```

### 示例

```bash
# 使用 Issue URL
just debug-start "paddle.sum 在特定 shape 下结果错误" "https://github.com/PaddlePaddle/Paddle/issues/12345"

# 使用本地复现脚本
just debug-start "conv2d 梯度计算错误" "./repro_scripts/conv2d_bug.py"
```

### 仅分析模式（不修复）

```bash
just analysis-start "<bug_description>" "<repro_info>"
```

## 工作流程说明

### Phase 1: Bug 复现
- @reproducer 执行复现脚本或根据 Issue 描述创建复现脚本
- 确认 Bug 存在并记录错误信息

### Phase 2: 代码分析
- @analyzer 追踪代码执行路径
- 定位 Bug 根因（Python → C++ → CUDA）
- 生成分析报告

### Phase 3: 修复与测试循环（最多 5 次迭代）
- @fixer 根据分析报告修改代码
- @tester 验证修复是否有效
- 如未完全修复，进入下一次迭代

### Phase 4: 文档生成
- @documenter 生成修复总结文档
- 包含 Bug 描述、根因分析、修复方案、测试结果

## 目录结构

```
paddle-debug-agent/
├── roles/                    # 智能体定义（源文件）
│   ├── debug-orchestrator.md # 主编排智能体
│   ├── reproducer.md         # Bug 复现智能体
│   ├── analyzer.md           # 代码分析智能体
│   ├── fixer.md              # Bug 修复智能体
│   ├── tester.md             # 测试验证智能体
│   └── documenter.md         # 文档生成智能体
├── knowledge/                # 领域知识库
│   ├── commons/              # 通用知识
│   └── paddle/               # Paddle 特定知识
├── .opencode/                # 生成的 opencode 配置
├── .claude/                  # 生成的 claude 配置
├── Justfile                  # 命令定义
├── refit.toml                # 适配器配置
└── README.md                 # 本文件
```

## 环境变量

| 变量 | 说明 | 默认值 |
|------|------|--------|
| `PADDLE_PATH` | Paddle 源码路径 | `.pda/repos/Paddle` |
| `PADDLETEST_PATH` | PaddleTest 路径 | `.pda/repos/PaddleTest` |

## 许可证

本项目遵循 Apache 2.0 开源许可协议。