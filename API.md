# 分块随机解压接口草案

建议导入名为 `archive_seekable`。以下为讨论用伪签名，未承诺 K ABI。

```text
add_frame(idx: SeekIndex&, raw_off: i64, len: i64) -> bool
read_at(idx: SeekIndex&, backing: const u8[:], offset: i64, req_len: i64, out: ReadSlice&) -> i64
frame_for_offset(idx: const SeekIndex&, offset: i64) -> i64
frame_count(idx: const SeekIndex&) -> i64
total_size(idx: const SeekIndex&) -> i64
validate_index(idx: const SeekIndex&, backing_len: i64) -> i64
reset_index(idx: SeekIndex&)
seekable_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 归档输入与资源预算，首个夹具使用「为分块随机解压构造最小有效归档输入与资源预算，调用 read_at。对照组覆盖空文件、嵌套目录与大块数据」 |
| 成功 | 返回数据块与元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。损坏数据或超过额度时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
