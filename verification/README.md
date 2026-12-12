# 有限域契约验证

- 实现提交 `ed16c5cfc2844e01cff7b1a70cb5c1fd3280aab1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对 KB01 日志在指定修订按二进制前缀生成半开区间和排序的存活键值索引。空前缀查询全部，末尾连续 0xff 向前进位，全 0xff 不设上界。另支持用单字节长度加作用域编码隔离重名逻辑键。调用方保留原日志，作用域编码仅用于独立键空间，不作访问控制。不处理并发写入或远程查询。
- [独立判据及枚举](model.k) 生成 324 个观察值，期望为真的有 66 个，为假的有 258 个。
- 输入边界为十二种键与十二种前缀对照直接前缀判据，再核对五种修订和三种日志状态下的顺序、删除与失败隔离。端到端覆盖重叠作用域、零字节、空值、批次拒绝与文件截断恢复。未穷尽所有键长和二进制组合。
- 契约文件 SHA-256 为 `477c445d9ccba8820df7792db9045231ff251ef1775fff825ee9f18d07c0c839`。

## 结果

```text
states: 647 generated, 324 distinct, 0 left on queue, depth 2
actions (times enabled): Done=323 Evaluate=323
VERDICT: PASS
states: 649 generated, 325 distinct, 0 left on queue, depth 2
actions (times enabled): Done=324 Evaluate=324
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `upper.push(prefix[n - 1] + 1)` 改为 `upper.push(prefix[n - 1])` 后，第 27 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
