# k-kv-prefix

K0639 · 键空间隔离 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对 KB01 日志在指定修订按二进制前缀生成半开区间和排序的存活键值索引。空前缀查询全部，末尾连续 0xff 向前进位，全 0xff 不设上界。另支持用单字节长度加作用域编码隔离重名逻辑键。调用方保留原日志，作用域编码仅用于独立键空间，不作访问控制。不处理并发写入或远程查询。

## 使用与验证

在消费项目运行 `k add kense-labs/k-kv-prefix` 和 `k lock`，然后在源码中使用 `import kv_prefix;`。

[实现](kv_prefix.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

十二种键与十二种前缀对照直接前缀判据，再核对五种修订和三种日志状态下的顺序、删除与失败隔离。端到端覆盖重叠作用域、零字节、空值、批次拒绝与文件截断恢复。未穷尽所有键长和二进制组合。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
