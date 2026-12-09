# OnePlus 13T：iPhone 互聯通話無聲修復（Magisk 模組）

適用：**OnePlus 13T（PKX110，CN）ColorOS 16.0.2.400**

## 問題

用 LuckyTool 嘅「強制啟用 iPhone 互聯」之後，OnePlus 13T 可以接聽 iPhone 來電，但接聽後**兩邊都冇聲**，聽筒同喇叭都一樣。

## 原因

16.0.2.400 嘅 `/odm` 音訊設定未包含藍牙免提（HFP client）通話音訊：

- `resourcemanager.xml` 冇 `OPLUS_HFP_SUPPORT=true`，音訊 HAL 收到 `hfp_enable=true` 會直接忽略
- `usecaseKvManager.xml` 欠聽筒、送音去藍牙 SCO 等 HFP 路由
- 音訊校準資料庫 `acdb_cal.acdb` 冇對應嘅 HFP 圖（只有部分喇叭圖），所以 `pal_stream_start` 失敗（`-19`）

同型號 **16.0.3.501** 已由 OPPO 補齊（設定檔內註明 `2025/07/30, add for oplus HFP feature`）。

## 做法

模組開機時用 bind mount 將 16.0.3.501 嘅四個檔案蓋喺原檔上面。**唔會改動系統分區**，唔使升級，唔會觸發防回滾（ARB）。

| 掛載到 | 來源檔案（16.0.3.501） |
|---|---|
| `/odm/etc/resourcemanager.xml` | `proprietary/odm/etc/resourcemanager.xml` |
| `/odm/etc/usecaseKvManager.xml` | `proprietary/odm/etc/usecaseKvManager.xml` |
| `/odm/etc/mixer_paths.xml` | `proprietary/odm/etc/mixer_paths.xml` |
| `/odm/etc/acdbdata/acdb_cal.acdb` | `proprietary/vendor/etc/acdbdata/sun_mtp/acdb_cal.acdb` |

新版資料庫包含原版全部 820 個音訊圖，另外新增 22 個（幾乎全部係 HFP）。

**安全檢查：** 只喺 `ro.product.model=PKX110`，而且四個原檔 MD5 同 16.0.2.400 完全一致先會掛載；否則自動略過（例如 OTA 之後）。`service.sh` 會喺音訊 HAL 早過掛載啟動時重啟佢一次。記錄寫喺模組目錄 `last.log`。

## 安裝 / 移除

- 安裝：Magisk → 模組 → 從本地安裝 `op13t_iphone_hfp-v1.0.1.zip`，重啟。仍然需要 LuckyTool 嘅「強制啟用 iPhone 互聯」。
- 移除：喺 Magisk 停用或移除，重啟即還原。

## 已測試

PKX110 16.0.2.400(CN01)：iPhone 來電喺 OnePlus 接聽，聽筒同喇叭模式雙向有聲。

## 注意

- 只適用於上面嘅型號同版本，其他機唔好裝。
- 新版資料庫亦可能調整咗其他聲音嘅校準數值；如果音樂或者一般通話聲音有異常，停用模組。
- 風險自負。

## 來源及鳴謝

- 四個 OPPO 音訊檔案取自 [yankedi/proprietary_vendor_oneplus_pagani](https://github.com/yankedi/proprietary_vendor_oneplus_pagani)，branch `lineage-23.2`，commit [`ea655f8`](https://github.com/yankedi/proprietary_vendor_oneplus_pagani/commit/ea655f85abd3bdbd000b3d8d4e14b973f0e4ba07)（"pagani: add proprietary files from PKX110 16.0.3.501"）。檔案版權屬 OPPO / OnePlus，本 repo 只係原樣轉載。
- 「強制啟用 iPhone 互聯」來自 [LuckyTool](https://github.com/luckyzyx/LuckyTool)（`force_enable_iphone_shared_support`）。

## 授權

模組腳本同文件以 [Apache License 2.0](LICENSE) 授權。轉發或改用時要保留 [NOTICE](NOTICE) 入面嘅出處聲明，改過嘅檔案要註明有改動。

`src/files/` 入面四個 OPPO / OnePlus 檔案**唔屬於**本授權範圍，版權屬原權利人，詳見 [NOTICE](NOTICE)。

## MD5

| 檔案 | 16.0.2.400 原版 | 本模組（16.0.3.501） |
|---|---|---|
| resourcemanager.xml | `8433d4155def279e1bff8fa32a49b21f` | `4a648772cf6e972ca0541f3de270e028` |
| usecaseKvManager.xml | `dd7a5f352bc429635bb012d594682fb9` | `baab4defaffc3b653841a530cdc3310e` |
| mixer_paths.xml | `29f3aa529667d3e5db02bf5229147a98` | `4d4a15c38958016c5ec722636b2d99c7` |
| acdb_cal.acdb | `a0262e8fbd9451ad1f5bcb7b799cd24a` | `0476172f451c12e34e4007483fb47d02` |
