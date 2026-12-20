# k-archive-seekable

K0299 · 分块随机解压 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

分块随机解压归档索引，维护有序帧跳表并在任意逻辑偏移执行跨块有界随机读取，拒绝越界与负偏移。

## 架构与安装

根门面 [`archive_seekable.k`](archive_seekable.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_seekable;`：

```sh
k add kense-labs/k-archive-seekable --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_seekable.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖偏移 0..9 与读取长度 1..4 跨多帧边界及越界读取共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
