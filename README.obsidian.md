---
title: "ETC Ion Xe 升版與降版完整教學"
description: "ETC Ion Xe 的 Eos 軟體升版、降版、Show File 備份、USB 安裝與版本確認流程。"
slug: "etc-ion-xe-eos-update-downgrade"
---

# ETC Ion Xe 升版與降版完整教學

ETC Ion Xe 使用 Eos Family 控台軟體。這篇教學會整理版本確認、Show File 備份、軟體下載、USB 安裝、升版、降版，以及完成後的檢查流程。

> 建議不要在正式演出、彩排或進場前臨時更換版本。完成升降版後，務必重新測試控台按鍵、推桿、DMX、網路輸出與 Show File。

## 一、進入 ETC 的歷史版本下載頁面

先進入 ETC 官方的 Eos Family 軟體下載頁面，接著點選：

**View a timeline of Eos software builds**

這個頁面會列出完整的 Eos 軟體版本，可以依照版本號與發布日期，找到需要升級或降級的版本。

下載網址：[ETC Eos Family 軟體下載頁面](https://www.etcconnect.com/All-Eos-Software/)

![ETC Eos 完整版本下載頁面](images/1.jpg)
![ETC Eos 完整版本下載頁面](images/2.jpg)
![ETC Eos 完整版本下載頁面](images/3.jpg)

## 二、Ion Xe 應該下載哪一個檔案？

Ion Xe 實體控台要下載：

**Consoles and ETCnomad PC**

不要下載 `ETCnomad Mac`。Mac 版本是提供 macOS 電腦使用，不是 Ion Xe 控台的安裝檔。

下載完成後會取得 Eos Family Console Software 的安裝壓縮檔。

![ETC Eos 下載完成頁面](images/4.jpg)

## 三、準備 USB

1. 準備一支可正常讀取的 USB。
2. 將下載的 Eos 安裝檔放在 USB 最外層。
3. 不要把安裝檔放進多層資料夾。
4. 複製完成後，從電腦安全退出 USB。

## 四、升降版前先備份 Show File

在開始安裝前，先確認目前的 Show File 已經儲存，並另外備份到 USB。

![Show File 儲存](images/5.jpg)

建議至少保留：

- 控台內部的 Show File
- USB 外部備份
- 升降版前的原始版本
- 需要降到舊版時可讀取的相容格式

## 五、進入 Shell

從 Eos 主程式退出到 Shell，也就是 Eos Configuration Utility。

操作路徑：

```text
Browser > Exit
```

![操作路徑](images/6.jpg)
![離開路徑](images/7.jpg)

## 六、開啟 Software Update

在 Shell 中依序進入：

```text
Settings > General > Software Update
```

![Shell 路徑](images/8.jpg)
![Eos Configuration Utility Shell](images/9.jpg)

系統會掃描 USB 與控台內已保存的安裝程式。

## 七、執行升版

1. 選擇準備安裝的新版 Eos 軟體。
![選擇版本](images/10.jpg)
2. 再次確認版本號與檔案名稱。
![確定版本號](images/11.jpg)
3. 按下 `Install`。
4. 等待安裝完成。
![安裝進度條](images/11Snipaste_2026-08-05_14-50-54.jpg)
5. 安裝期間不要拔除 USB 或關閉控台電源。
6. 完成後依畫面指示重新啟動。

## 八、執行降版

降版使用相同入口：

```text
Settings > General > Software Update
```

差別是選擇較舊的安裝版本。

降版前要特別注意：

- 目標版本是否支援這台 Ion Xe 的硬體。
- Show File 是否包含新版功能。
- 舊版可能無法完整讀取新版建立的資料。
- Primary、Backup、Client、RPU、RVI 與 ETCnomad 應使用相容版本。
- 跨越多個大版本前，應先安排完整測試與回復方案。

## 九、重新開機後確認版本

進入 Eos 後，開啟 About 畫面，確認 Eos Software Version 已經變更。

同時檢查：

- Fixture Library Version
- Show File 是否能正常開啟
- 控台輸出授權
- 控台按鍵與推桿
- 外接螢幕與觸控
- DMX 輸出
- sACN 或其他網路輸出
- Primary 與 Backup 連線

## 十、檢查內部模組韌體

升版後如果系統提示有 Firmware Update，可以進入：

```text
Shell > Settings > Maintenance
```

確認 Detected Modules 的狀態，再依現場需求執行更新。

## 十一、完成後的測試清單

完成升版或降版後，至少測試以下項目：

- 數字鍵與功能鍵
- Encoder
- Grandmaster 與 Blackout
- Go 與 Stop Back
- 推桿與外接 Fader Wing
- Show File 的 Patch、Cue、Palette、Preset、Effect 與 Macro
- 本機 DMX 輸出
- sACN 與 Gateway
- 備援控台切換
- 完整關機與冷開機

## 更新 GitHub 版本

日後在 Obsidian 修改這份原稿後，於專案資料夾執行以下指令，即可重新產生 GitHub 用的 `README.md`：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\sync-readme.ps1
```

## 圖片插入方式

Obsidian 與 GitHub 都支援標準 Markdown 圖片語法：

```markdown
這是圖片前面的說明文字。

![圖片替代文字](images/圖片檔名.jpg)

這是圖片後面的補充說明。
```

需要控制圖片寬度時，可以改用 HTML：

```html
<img src="images/圖片檔名.jpg" alt="圖片說明" width="900">
```

## 專案資料夾結構

```text
etc-ion-xe-guide/
├─ README.md              # GitHub 顯示版本，由同步腳本產生
├─ README.obsidian.md     # Obsidian 編輯來源
├─ sync-readme.ps1        # 產生 GitHub README
└─ images/
   ├─ 1.jpg
   ├─ 2.jpg
   ├─ 3.jpg
   ├─ 4.jpg
   ├─ 5.jpg
   ├─ 6.jpg
   ├─ 7.jpg
   ├─ 8.jpg
   └─ 9.jpg
```
