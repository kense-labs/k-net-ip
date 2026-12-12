# k-net-ip

K0403 · 地址与网段 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

IPv4 与压缩 IPv6 包含检查、双栈前缀索引、同网段覆盖、精确删除和按前缀从短到长查询，删除后复用空节点。不支持区域 ID 和混合表示。

## 使用与验证

在消费项目运行 `k add kense-labs/k-net-ip` 和 `k lock`，然后在源码中使用 `import net_ip;`。

[实现](net_ip.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

IPv4 /26 末字节穷举，另对 IPv4 父子网段与 IPv6 主机的插入和删除穷举四步序列。逐步核对顺序、值、长度、非法掩码和失败保留。未证明任意长度序列、并发写入、套接字生命周期或完整隧道。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
