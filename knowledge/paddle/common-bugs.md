---
title: Paddle 常见 Bug 类型
category: paddle
created_at: 2026-03-09
updated_at: 2026-03-09
tags: [paddle, bugs, common-issues]
target_agents: [analyzer, fixer]
summary: Paddle 框架中常见的 Bug 类型及其典型原因
---

## 概述

本文档总结了 Paddle 中常见的 Bug 类型，帮助快速识别和定位问题。

## 1. Shape 相关 Bug

### 1.1 维度不匹配

**症状**:
```
ValueError: The size of input's dimension[0] should be equal to ...
```

**常见原因**:
- broadcast 逻辑错误
- axis 参数处理不当
- 负数索引转换错误

**检查位置**:
- `paddle/phi/infermeta/` 中的 InferMeta 函数
- Python API 层的参数验证

### 1.2 空 Tensor 处理

**症状**:
```
CUDA error / Segmentation fault with size=0 tensor
```

**常见原因**:
- Kernel 未处理 size=0 情况
- 除以 numel() 导致除零

**修复模式**:
```cpp
if (x.numel() == 0) {
  // 提前返回或特殊处理
  return;
}
```

## 2. 类型相关 Bug

### 2.1 dtype 不支持

**症状**:
```
NotFoundError: Could not find kernel ... for dtype int64
```

**常见原因**:
- Kernel 注册时遗漏了某些 dtype
- Kernel 实现不支持该 dtype

**检查位置**:
- `PD_REGISTER_KERNEL` 宏调用

### 2.2 类型提升问题

**症状**:
- 与 PyTorch 结果不一致
- 精度损失

**常见原因**:
- 中间结果未使用高精度类型
- 类型提升规则不一致

## 3. 数值计算 Bug

### 3.1 NaN / Inf

**症状**:
- 输出包含 NaN 或 Inf
- 训练 loss 变成 nan

**常见原因**:
- 除以零（如 softmax 中的 sum=0）
- log(0) 或 sqrt(负数)
- 数值溢出

**修复模式**:
```cpp
// 添加 epsilon
T safe_div = x / (y + epsilon);

// 使用数值稳定算法
T log_sum_exp = max_val + log(sum(exp(x - max_val)));
```

### 3.2 精度不一致

**症状**:
- 与 PyTorch 结果有微小差异
- 累加结果顺序敏感

**常见原因**:
- 并行累加顺序
- 算法实现差异

## 4. 内存相关 Bug

### 4.1 越界访问

**症状**:
```
CUDA error: an illegal memory access was encountered
```

**常见原因**:
- Kernel 中索引计算错误
- 未检查边界条件

**调试方法**:
```bash
compute-sanitizer python repro.py
```

### 4.2 内存未初始化

**症状**:
- 结果随机变化
- 部分数据异常

**检查位置**:
- 输出 Tensor 是否正确初始化

## 5. 边界条件 Bug

### 5.1 特殊参数值

常见触发条件：
- `axis=-1` 或其他负数
- `keepdim=True/False`
- 空列表 `[]`
- 超大 shape

### 5.2 特殊输入

常见触发条件：
- 0 维 Tensor (scalar)
- 1 个元素的 Tensor
- 非连续内存的 Tensor

## Bug 定位检查表

- [ ] Shape 是否包含 0？
- [ ] axis 参数是否是负数？
- [ ] dtype 是否是特殊类型（int64, fp16, bf16）？
- [ ] 是否涉及 broadcast？
- [ ] 是否涉及数值计算（除法、log、sqrt）？
- [ ] 是 forward 还是 backward 出错？