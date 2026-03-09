---
title: Paddle 架构概述
category: paddle
created_at: 2026-03-09
updated_at: 2026-03-09
tags: [paddle, architecture, codebase]
target_agents: [analyzer, fixer]
summary: Paddle 框架的代码结构和核心组件说明
---

## 概述

PaddlePaddle（飞桨）是百度开源的深度学习框架。理解其架构有助于快速定位代码位置。

## 目录结构

```
Paddle/
├── python/paddle/           # Python API 层
│   ├── tensor/              # Tensor 操作 API
│   ├── nn/                  # 神经网络模块
│   └── optimizer/           # 优化器
├── paddle/                  # C++ 核心代码
│   ├── phi/                 # PHI (Paddle HIgh reusability)
│   │   ├── api/             # C++ API
│   │   ├── kernels/         # Kernel 实现
│   │   │   ├── cpu/         # CPU Kernel
│   │   │   ├── gpu/         # GPU Kernel
│   │   │   └── funcs/       # 公共函数
│   │   ├── infermeta/       # Shape 推导
│   │   └── ops/             # 算子定义
│   ├── fluid/               # 旧版 Fluid 代码
│   └── pir/                 # 新 IR 系统
└── test/                    # 测试代码
```

## 代码调用链

### Python → C++ 完整路径

```
1. Python API (python/paddle/tensor/math.py)
   │
   └── paddle.sum(x)
       │
2. _C_ops 调用 (自动生成的绑定)
   │
   └── _C_ops.sum(x, axis, keepdim)
       │
3. PyBind 绑定 (paddle/fluid/pybind/)
   │
4. C++ API (paddle/phi/api/lib/)
   │
   └── phi::Sum(x, axis, keepdim)
       │
5. Kernel 调度 (paddle/phi/kernels/)
   │
   └── SumKernel<T, Context>()
       │
6. 具体实现
   ├── CPU: paddle/phi/kernels/cpu/sum_kernel.cc
   └── GPU: paddle/phi/kernels/gpu/sum_kernel.cu
```

## 关键组件

### PHI (Paddle HIgh reusability)

PHI 是 Paddle 的新一代 Kernel 库，特点：
- 算子与框架解耦
- 支持多后端（CPU、GPU、XPU 等）
- Kernel 可独立编译

### InferMeta

Shape 和 dtype 推导逻辑：
- 位置: `paddle/phi/infermeta/`
- 在运行前推导输出的 shape 和 dtype
- 用于静态图编译和动态图预检查

### Kernel 注册

```cpp
// Kernel 注册宏
PD_REGISTER_KERNEL(sum,
                   GPU,
                   ALL_LAYOUT,
                   phi::SumKernel,
                   float,
                   double,
                   phi::dtype::float16) {}
```

## 常见文件位置

| 功能 | 位置 |
|------|------|
| Python API | `python/paddle/tensor/` |
| C++ API | `paddle/phi/api/` |
| InferMeta | `paddle/phi/infermeta/` |
| CPU Kernel | `paddle/phi/kernels/cpu/` |
| GPU Kernel | `paddle/phi/kernels/gpu/` |
| 单元测试 | `test/legacy_test/` |

## 搜索技巧

### 找 Python API

```bash
grep -r "def sum" python/paddle/
```

### 找 Kernel

```bash
# 找 Kernel 定义
grep -r "SumKernel" paddle/phi/kernels/

# 找 Kernel 注册
grep -r "PD_REGISTER_KERNEL(sum" paddle/
```

### 找 InferMeta

```bash
grep -r "SumInferMeta" paddle/phi/infermeta/
```