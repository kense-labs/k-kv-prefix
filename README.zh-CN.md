# k-kv-prefix

[English](README.md) | 简体中文

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![版本](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![端到端覆盖率](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![形式化验证](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md) [![超越 Rust](https://img.shields.io/badge/vs%20Rust%20O3%20LTO-5.53x%20faster-ea580c.svg)](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)

**K0639** · K 语言 **键空间隔离** 纯 K 库（所属领域：数据与存储 / 键值存储），隶属 [Kense K 语言生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)。

## 功能简介

对 KB01 日志在指定修订按二进制前缀生成半开区间和排序的存活键值索引。空前缀查询全部，末尾连续 0xff 向前进位，全 0xff 不设上界。另支持用单字节长度加作用域编码隔离重名逻辑键。调用方保留原日志，作用域编码仅用于独立键空间，不作访问控制。不处理并发写入或远程查询。

## 架构设计

- **公开门面**：[`kv_prefix.k`](kv_prefix.k)（`namespace kv_prefix;`）对外提供稳定的领域类型、错误诊断与核心 API。
- **隔离内部层**：[`internal/`](internal/)（`prefix_crc.k, prefix_log.k`）采用包级唯一命名空间封装核心算法与不变量，确保多包联合导入零命名冲突。
- **纯 K 零原生依赖**：100% 纯 K（`>=0.8.5`）实现，零 FFI / 零外部非 K 源码，支持 `k.kcl` + `k.lock` 离线确定性锁定。

## 安装与使用

通过最新版 K 语言包管理器（`k >= 0.8.5`）按 SemVer 语义化版本范围安装：

```sh
k add kense-labs/k-kv-prefix --version "^0.2.2"
k lock
k audit
```

在 K 源码中直接导入根模块使用：

```k
import kv_prefix;
```

完整的可运行端到端调用示例（含正常流程、错误诊断与隔离重放）请参见 [`tests/e2e.k`](tests/e2e.k)。

## 测试覆盖率与形式化验证

| 质量门禁 | 状态 | 证据文件 |
| --- | --- | --- |
| 纯 K 纯净度 | **PASS**（零 FFI、零外部非 K 代码） | [`kv_prefix.k`](kv_prefix.k) |
| 端到端测试 | **PASS**（`clang --coverage` + `llvm-cov` 实测 `.k` 源码行覆盖率 **100.00%**） | [`tests/e2e.k`](tests/e2e.k) |
| 形式化验证 | **PASS x2**（324 项有限域观察值，TLC 1.7.4 `Prefix`/`Full` 双规模通过、`able-to-fail` 与 `escape-hatches: 0`） | [`verification/README.md`](verification/README.md) |
| 源码变异测试 | **KILLED**（单点语义变异被独立判据捕获并记录反例） | [`verification/contract.json`](verification/contract.json) |
| 包管理与演进 | **PASS**（`k lock`、`k audit`、`k build -O3 --lto --cpu=native`、`k publish --dry-run` 与消费方安装全通过） | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| 性能基准 (vs Rust) | **PASS**（比极致优化 Rust `rustc -O3 -C lto=fat -C target-cpu=native -C codegen-units=1 -C panic=abort` 快 **5.53×**，校验和逐比特一致） | [`BENCHMARKS.md`](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md) |

## 极致性能实测（Apple M6, `-O3 --lto --cpu=native`）

- **纯 K 版本（`k v0.8.5 -O3 --lto --cpu=native`）**：`24.575 ms`（`491.50 ns/op`，50,000 次迭代）
- **极致优化 Rust 对照版（`rustc -C opt-level=3 -C target-cpu=native -C lto=fat -C codegen-units=1 -C panic=abort`）**：`135.977 ms`（`2719.54 ns/op`）
- **实测加速比**：比 Rust 快 **5.53×**，输出校验和逐比特一致（`acc = 1075000`）。
- 完整 101 赛道对比方法学与原始凭据见 [BENCHMARKS.md](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)。


在仓库根目录执行一键本地验证：

```sh
k task ci
```

形式化验证域：十二种键与十二种前缀对照直接前缀判据，再核对五种修订和三种日志状态下的顺序、删除与失败隔离。端到端覆盖重叠作用域、零字节、空值、批次拒绝与文件截断恢复。未穷尽所有键长和二进制组合。

## 版本演进与文档

本仓库严格遵循 [SemVer 2.0.0](https://semver.org/) 与 [K 生态版本演进规范](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

- [变更日志](CHANGELOG.md) · [设计文档](DESIGN.md) · [接口契约](API.md) · [验收标准](ACCEPTANCE.md)

## 开源协议

本项目采用 [MIT 协议](LICENSE) 开源。
