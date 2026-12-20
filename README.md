# k-kv-prefix

K0639 · 键空间隔离 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对 KB01 日志在指定修订按二进制前缀生成半开区间和排序的存活键值索引。空前缀查询全部，末尾连续 0xff 向前进位，全 0xff 不设上界。另支持用单字节长度加作用域编码隔离重名逻辑键。调用方保留原日志，作用域编码仅用于独立键空间，不作访问控制。不处理并发写入或远程查询。

## 架构与安装

根门面 [`kv_prefix.k`](kv_prefix.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import kv_prefix;`：

```sh
k add kense-labs/k-kv-prefix --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](kv_prefix.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：十二种键与十二种前缀对照直接前缀判据，再核对五种修订和三种日志状态下的顺序、删除与失败隔离。端到端覆盖重叠作用域、零字节、空值、批次拒绝与文件截断恢复。未穷尽所有键长和二进制组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
