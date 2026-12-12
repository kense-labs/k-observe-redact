# 有限域契约验证

- 实现提交 `8b69fbc214fbf29cb76b7091aaddc5930729512d`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按调用方指定字段名遮蔽单行 JSON 对象中的完整值。解码转义键名，ASCII 大小写不敏感，保留未选字段原始字节。拒绝重复键、非法 JSON 和超限输出。最多 64 个规则、48 层、2048 个节点、256 KiB。不会自动发现自由文本或未列出的敏感信息，失败时不得回退到原文。
- [独立判据及枚举](model.k) 生成 216 个观察值，期望为真的有 72 个，为假的有 144 个。
- 输入边界为六个键名、六种 JSON 值、完整或截断输入和三档预算，逐字节核对替换、命中计数及失败保留。另测重复转义键、嵌套、幂等和容量耗尽。
- 契约文件 SHA-256 为 `971e1be0f1781d69a756084e2433b4e3cea9004fddad6baa95ea0e093e55ebe6`。

## 结果

```text
states: 431 generated, 216 distinct, 0 left on queue, depth 2
actions (times enabled): Done=215 Evaluate=215
VERDICT: PASS
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `folded(a[i]) != folded(b[i])` 改为 `a[i] != folded(b[i])` 后，第 36 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
