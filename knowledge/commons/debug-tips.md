---
title: 调试技巧与方法论
category: commons
created_at: 2026-03-09
updated_at: 2026-03-09
tags: [debug, methodology, tips]
target_agents: [analyzer, fixer]
summary: 系统性的调试方法和实用技巧
---

## 概述

高效的调试需要系统性的方法。本文档总结了调试的核心方法论和实用技巧。

## 调试方法论

### 1. 最小复现原则

**目标**: 创建能复现 Bug 的最小代码

**步骤**:
1. 从完整代码开始
2. 逐步移除不相关的部分
3. 直到无法再简化

**好处**:
- 更容易定位问题
- 排除干扰因素
- 便于分享和讨论

### 2. 二分法定位

**适用场景**: 不确定问题出在哪个环节

**方法**:
1. 在代码中间点添加检查
2. 确定问题在前半部分还是后半部分
3. 递归缩小范围

### 3. 对比分析法

**适用场景**: 有正确的参考实现（如 PyTorch）

**方法**:
1. 准备相同的输入
2. 在关键点打印中间结果
3. 找出第一个出现差异的位置

## 实用技巧

### Python 层调试

```python
# 打印 Tensor 信息
def debug_tensor(name, t):
    print(f"{name}: shape={t.shape}, dtype={t.dtype}, "
          f"min={t.min().item():.6f}, max={t.max().item():.6f}, "
          f"mean={t.mean().item():.6f}")

# 检查 NaN/Inf
def check_nan_inf(name, t):
    if paddle.isnan(t).any():
        print(f"WARNING: {name} contains NaN")
    if paddle.isinf(t).any():
        print(f"WARNING: {name} contains Inf")
```

### C++ 层调试

```cpp
// 打印 Tensor 信息
#define DEBUG_TENSOR(name, tensor) \
  VLOG(0) << #name << ": " << tensor.dims() << ", dtype=" << tensor.dtype()

// 添加检查点
PADDLE_ENFORCE_EQ(condition, true,
                  phi::errors::InvalidArgument("Debug checkpoint failed at line %d", __LINE__));
```

### CUDA 层调试

```cpp
// 同步并检查错误
#define CUDA_CHECK() \
  do { \
    cudaDeviceSynchronize(); \
    cudaError_t err = cudaGetLastError(); \
    if (err != cudaSuccess) { \
      printf("CUDA error at %s:%d: %s\n", __FILE__, __LINE__, cudaGetErrorString(err)); \
    } \
  } while(0)
```

## 常用调试工具

| 工具 | 用途 | 使用场景 |
|------|------|----------|
| pdb | Python 交互调试 | Python 层逻辑问题 |
| gdb | C++ 调试 | 段错误、C++ 异常 |
| cuda-gdb | CUDA 调试 | Kernel 问题 |
| nvprof | 性能分析 | 性能问题 |
| compute-sanitizer | CUDA 内存检查 | 内存越界 |

## 调试检查清单

- [ ] Bug 是否可以稳定复现？
- [ ] 最小复现代码是什么？
- [ ] 错误类型是什么？
- [ ] 错误发生在哪一层（Python/C++/CUDA）？
- [ ] 是否有正确的参考实现可以对比？
- [ ] 是否是边界条件问题？
- [ ] 是否与特定 dtype/shape/device 相关？