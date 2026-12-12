# k-net-ip

K 语言的地址与网段库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

IPv4 与压缩 IPv6 CIDR 包含检查，拒绝跨族匹配，不支持区域 ID 和混合表示。

## 使用

```k
import net_ip from "kense-labs/k-net-ip@main";
```

[实际接口](net_ip.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为IPv4 末字节 0 至 255 与 /26 网段。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
