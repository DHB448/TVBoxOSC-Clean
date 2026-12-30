# TVBoxOSC-Clean

基于开源 [TVBoxOS](https://github.com/q215613905/TVBoxOS)（TVBoxOSC 系，AGPLv3）的**纯净云端编译版**。全部构建在 GitHub Actions 的 Ubuntu 云主机上完成，本地无需安装 Android SDK / Gradle。

## 纯净处理
- 源码本身不含 Bugly、友盟、在线升级或广告 SDK（`app/build.gradle` 中 Bugly 已注释）。
- 构建前移除高危权限：`REQUEST_INSTALL_PACKAGES`、`ACCESS_FINE_LOCATION`、`ACCESS_COARSE_LOCATION`、`SYSTEM_ALERT_WINDOW`、`READ_PHONE_STATE`、`RECORD_AUDIO`、`RECEIVE_BOOT_COMPLETED`。
- 注入自有签名证书 `CN=TVBoxOSC Clean`（v1 + v2 + v3），以后任何改版都用同一把密钥，不会因换签名导致闪退。
- 每次发布附带清理后的源码压缩包，遵守上游 AGPLv3 协议。

## 构建与下载
- 手动触发：Actions → **Build Clean TVBoxOSC** → Run workflow，完成后在 Artifacts 或 Releases 下载 APK。
- 自动触发：每周一 04:00（北京时间）检查一次。
- 构建产物为 `java` flavor（同时含 armeabi-v7a 与 arm64-v8a）。

## 使用
首次安装请卸载其他签名不同的 TVBox/影视仓；进入「设置 → 配置接口」填入自己的订阅地址即可。

## Credits
- [q215613905/TVBoxOS](https://github.com/q215613905/TVBoxOS)（基于 CatVodTVOfficial/TVBoxOSC）
- [j4Uq/TVBoxOSC](https://github.com/j4Uq/TVBoxOSC) 的云端构建方案
