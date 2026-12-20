# k-net-ip

K0403 · 地址与网段 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

IPv4 与压缩 IPv6 包含检查、双栈前缀索引、同网段覆盖、精确删除和按前缀从短到长查询，删除后复用空节点。不支持区域 ID 和混合表示。

## 架构与安装

公开接口与实现位于 [`net_ip.k`](net_ip.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import net_ip;`：

```sh
k add kense-labs/k-net-ip --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](net_ip.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：IPv4 /26 末字节穷举，另对 IPv4 父子网段与 IPv6 主机的插入和删除穷举四步序列。逐步核对顺序、值、长度、非法掩码和失败保留。未证明任意长度序列、并发写入、套接字生命周期或完整隧道。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
