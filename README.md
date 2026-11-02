# kitty-binary

kitty 終端機官方預編譯 Linux binary 的鏡像，方便在 Ubuntu 24.04 直接下載。

- 版本：**0.49.2**
- 來源：<https://github.com/kovidgoyal/kitty/releases/tag/v0.49.2>（未修改，原檔重新上傳）
- 簽章：每個 `.txz` 附上官方 `.sig`（Kovid Goyal GPG key `3CE1 780F 78DD 88DF 4519 4FD7 06BC 317B 515A CE7C`）
- 授權：kitty 以 **GPLv3** 授權，原始碼見 <https://github.com/kovidgoyal/kitty>

## 在 Ubuntu 24.04 安裝

```bash
VER=0.49.2
ARCH=x86_64   # ARM 機器改成 arm64
curl -LO https://github.com/z9905080/kitty-binary/releases/download/v${VER}/kitty-${VER}-${ARCH}.txz

# （可選）驗證 SHA256
curl -LO https://github.com/z9905080/kitty-binary/releases/download/v${VER}/SHA256SUMS
sha256sum --ignore-missing -c SHA256SUMS

# 解壓到 ~/.local/kitty.app
mkdir -p ~/.local/kitty.app ~/.local/bin
tar -xJf kitty-${VER}-${ARCH}.txz -C ~/.local/kitty.app

# 建立指令連結（確認 ~/.local/bin 在 PATH 裡）
ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/

# 桌面捷徑（與官方安裝說明相同）
mkdir -p ~/.local/share/applications
cp ~/.local/kitty.app/share/applications/kitty.desktop ~/.local/share/applications/
cp ~/.local/kitty.app/share/applications/kitty-open.desktop ~/.local/share/applications/
sed -i "s|Icon=kitty|Icon=$(readlink -f ~)/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" ~/.local/share/applications/kitty*.desktop
sed -i "s|Exec=kitty|Exec=$(readlink -f ~)/.local/kitty.app/bin/kitty|g" ~/.local/share/applications/kitty*.desktop
echo 'kitty.desktop' > ~/.config/xdg-terminals.list   # 可選：設為預設終端機

kitty --version
```

## 驗證 GPG 簽章（可選）

```bash
curl -LO https://github.com/z9905080/kitty-binary/releases/download/v${VER}/kitty-${VER}-${ARCH}.txz.sig
curl -L https://calibre-ebook.com/signatures/kovid.gpg | gpg --import
gpg --verify kitty-${VER}-${ARCH}.txz.sig kitty-${VER}-${ARCH}.txz
```
