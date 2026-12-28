#!/bin/sh
# 重新构建 comb-scan（aarch64 静态 musl，Android 直接可执行，无动态依赖）
# 需要: rustup + aarch64-unknown-linux-musl target
#   rustup target add aarch64-unknown-linux-musl
cd "$(dirname "$0")" || exit 1
rustc --target aarch64-unknown-linux-musl -O -C lto=fat -C strip=symbols \
      -C panic=abort -C link-self-contained=yes -C linker=rust-lld \
      comb-scan.rs -o comb-scan || exit 1
chmod 755 comb-scan
echo "built: $(pwd)/comb-scan"
