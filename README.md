# k-pqc-lms

K2012 · 有状态哈希签名 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 8554 LMS/HSS 有状态哈希签名：严格单调叶索引推进、状态耗尽保护 (q >= 2^h)、RFC 8554 域前缀 (D_LEAF/D_INTR) 及 Merkle 认证路径校验。

## 架构与安装

根门面 [`pqc_lms.k`](pqc_lms.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_lms;`：

```sh
k add kense-labs/k-pqc-lms --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_lms.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：树高 (1=非法/2=4叶/3=8叶/4=非法) x 初始叶索引 q (0..9) 共 40 组状态转移，验证推进后 q 严格加 1、零复用及认证路径重建根一致。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
