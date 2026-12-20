# k-observe-redact

K0830 · 敏感字段遮蔽 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按调用方指定字段名遮蔽单行 JSON 对象中的完整值。解码转义键名，ASCII 大小写不敏感，保留未选字段原始字节。拒绝重复键、非法 JSON 和超限输出。最多 64 个规则、48 层、2048 个节点、256 KiB。不会自动发现自由文本或未列出的敏感信息，失败时不得回退到原文。

## 架构与安装

根门面 [`observe_redact.k`](observe_redact.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import observe_redact;`：

```sh
k add kense-labs/k-observe-redact --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](observe_redact.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：六个键名、六种 JSON 值、完整或截断输入和三档预算，逐字节核对替换、命中计数及失败保留。另测重复转义键、嵌套、幂等和容量耗尽。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
