# k-observe-redact

K0830 · 敏感字段遮蔽 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按调用方指定字段名遮蔽单行 JSON 对象中的完整值。解码转义键名，ASCII 大小写不敏感，保留未选字段原始字节。拒绝重复键、非法 JSON 和超限输出。最多 64 个规则、48 层、2048 个节点、256 KiB。不会自动发现自由文本或未列出的敏感信息，失败时不得回退到原文。

## 使用与验证

在消费项目运行 `k add kense-labs/k-observe-redact` 和 `k lock`，然后在源码中使用 `import observe_redact;`。

[实现](observe_redact.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

六个键名、六种 JSON 值、完整或截断输入和三档预算，逐字节核对替换、命中计数及失败保留。另测重复转义键、嵌套、幂等和容量耗尽。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
