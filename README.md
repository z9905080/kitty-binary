# kitty-binary

kitty 終端機官方預編譯 binary 的鏡像。clone 下來執行 `install.sh` 就能用，適用 Ubuntu 24.04（x86_64 / arm64）與 macOS（Intel / Apple Silicon），不需要 root。

## 一行安裝

```bash
git clone https://github.com/z9905080/kitty-binary.git && cd kitty-binary && ./install.sh
```

`install.sh` 會：

1. 用 `uname` 判斷系統與架構：Linux 分 `x86_64` / `arm64`；macOS 使用 `macos-amd64/kitty.app`（官方 universal build，Intel 與 Apple Silicon 都能跑，簽章與公證完整保留）。
2. 在 `~/.local/bin` 建立 `kitty`、`kitten` 的 symlink。
3. Linux：把 `kitty.desktop`、`kitty-open.desktop` 複製到 `~/.local/share/applications`，Icon / Exec 改成絕對路徑（跟官方安裝說明一樣）。macOS：把 `kitty.app` 複製到 `~/Applications`（不做 symlink，避免破壞簽章/Gatekeeper 檢查）。
4. 如果 `~/.local/bin` 不在 PATH 裡，會提示你把它加進去。

可以重複執行，結果一樣。

### 選項

- `./install.sh --copy`：先把 binary 複製到 `~/.local/kitty.app` 再建 symlink，之後刪掉這個 repo 也能用。
- 預設（不加參數）：symlink 直接指向 repo，**不要移動或刪除這個 repo 資料夾**。

### 設成預設終端機（可選）

```bash
mkdir -p ~/.config && echo 'kitty.desktop' > ~/.config/xdg-terminals.list
```

### 移除

```bash
./uninstall.sh
```

只會刪除 install.sh 建立的 symlink、desktop 檔，以及（用過 `--copy` 時）`~/.local/kitty.app`。

## 目錄結構

```
x86_64/       kitty-0.51.1-x86_64.txz 解壓後的內容（bin/ lib/ share/）
arm64/        kitty-0.51.1-arm64.txz 解壓後的內容
macos-amd64/  kitty-0.51.1.dmg 抽出的 kitty.app（universal，未修改）
install.sh / uninstall.sh
SHA256SUMS  原始 tarball 的 SHA256
```

## 來源與驗證

- 版本：**kitty 0.51.1**
- 來源：<https://github.com/kovidgoyal/kitty/releases/tag/v0.51.1>（官方檔案，未修改，只是解壓）
- 原始 tarball 已用 Kovid Goyal 的 GPG key 驗證簽章：`3CE1 780F 78DD 88DF 4519 4FD7 06BC 317B 515A CE7C`
- 原始 tarball SHA256：

```
d309be978f017dbdcccae175d281092fefe7c8bc64478fa620581604ab0b53c0  kitty-0.51.1-x86_64.txz
9c3e8e38a5068c511e3a94e065cbd2c5af4922d76d2d205d5084018e8572648d  kitty-0.51.1-arm64.txz
7a1c492103d7e5ff825351bdda1833bdf6f95d33da9e1ae22e52f61cc5ec013e  kitty-0.51.1.dmg
```

## 原始 tarball（Release）

原本的 `.txz`、`.dmg`、`.sig` 和 `SHA256SUMS` 放在 [Release v0.51.1](https://github.com/z9905080/kitty-binary/releases/tag/v0.51.1)，可以直接下載：

```bash
curl -LO https://github.com/z9905080/kitty-binary/releases/download/v0.51.1/kitty-0.51.1-x86_64.txz
```

## 授權

kitty 由 Kovid Goyal 開發，以 **GPLv3** 授權。原始碼與授權全文：<https://github.com/kovidgoyal/kitty>（[LICENSE](https://github.com/kovidgoyal/kitty/blob/master/LICENSE)）。
