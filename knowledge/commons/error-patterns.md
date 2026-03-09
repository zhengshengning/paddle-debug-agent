---
title: 常见错误模式识别
category: commons
created_at: 2026-03-09
updated_at: 2026-03-09
tags: [error, debug, patterns]
target_agents: [reproducer, analyzer]
summary: 识别和分类常见的错误类型，帮助快速定位问题
---

## 概述

在调试过程中，快速识别错误类型是定位根因的第一步。本文档总结了常见的错误模式及其典型特征。

## Python 层错误

### ValueError

**特征**: 参数值不符合预期

```python
ValueError: axis -5 is out of bounds for tensor of dimension 4
```

**常见原因**:
- 参数范围检查不足
- 负数索引处理不当
- Shape 不匹配

**定位方向**: Python API 层的参数验证

### TypeError

**特征**: 类型不匹配

```python
TypeError: expected Tensor, got NoneType
```

**常见原因**:
- 输入类型检查缺失
- 返回值未正确处理
- dtype 转换问题

### RuntimeError

**特征**: 运行时逻辑错误

```python
RuntimeError: CUDA error: invalid configuration argument
```

**常见原因**:
- CUDA kernel 配置错误
- 内存分配失败
- 并发问题

## C++ 层错误

### PADDLE_ENFORCE 失败

**特征**: Paddle 内部断言失败

```
Error: Expected x.dims().size() >= 1, but received x.dims().size(): 0
```

**定位方向**: 搜索 `PADDLE_ENFORCE` 对应的检查条件

### 段错误 (Segmentation Fault)

**特征**: 程序崩溃，无明确错误信息

**常见原因**:
- 空指针访问
- 数组越界
- 内存已释放

**调试方法**: 使用 gdb 获取堆栈

## CUDA 错误

### illegal memory access

```
CUDA error: an illegal memory access was encountered
```

**常见原因**:
- Kernel 中数组越界
- 错误的线程/块配置
- 未同步的内存访问

### invalid configuration argument

```
CUDA error: invalid configuration argument
```

**常见原因**:
- block size 或 grid size 为 0
- 超过硬件限制

## 数值错误

### NaN / Inf

**特征**: 计算结果包含 NaN 或 Inf

**常见原因**:
- 除以零
- 数值溢出
- log(0) 或 sqrt(负数)

**调试方法**: 添加 `paddle.isnan()` 检查中间结果

### 精度问题

**特征**: 结果与预期有微小差异

**常见原因**:
- 浮点累加顺序
- 类型提升差异
- 数值稳定性算法不同

## 错误定位流程图

```
错误发生
    │
    ├── Python 异常? ──→ 检查 Python API 层
    │
    ├── C++ 异常? ──→ 检查 PADDLE_ENFORCE
    │
    ├── CUDA 错误? ──→ 检查 Kernel 实现
    │
    └── 结果错误? ──→ 检查计算逻辑
```