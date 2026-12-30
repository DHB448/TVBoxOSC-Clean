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

## 影视仓 6.1.9 外观定制
`overlay/` 提供按影视仓 6.1.9（yscatv.apk）复刻的外观资源，由 `cleanup.sh` 在编译前套用：
- 应用名与首页标题：`影视仓`
- 应用图标：影视仓橙红渐变图标（全密度）
- 首页布局：顶部标题 + 日期栏、横向频道导航 + 内容 ViewPager（对应开源版 `NoScrollViewPager`）
- 8 个界面 PNG：返回、空状态、占位图、加载、播放、上一个及滚动指示
- 纯黑窗口背景（替代开源版蓝色渐变），首页固定显示「影视仓」与橙色完整日期时间
- 设置页单列化（每行一项、左标题右当前值 + 箭头），配置/API 扫码弹窗改为白底竖向卡片
- 首页快捷入口增加「关于」「退出」，隐藏电视传输入口

功能与代码仍来自开源 TVBoxOS，不含影视仓闭源魔改独有类（如 `TvViewPager`、`BasePopup` 弹窗框架、私有自动换解析/登录/网盘等模块），也没有任何外联升级、弹窗广告和统计上报。

## 使用
首次安装请卸载其他签名不同的 TVBox/影视仓；进入「设置 → 配置接口」填入自己的订阅地址即可。
EPG 可订阅本项目配套的 `https://raw.githubusercontent.com/DHB448/EPG2/main/epg/epg_cn.xml.gz`。

## Credits
- [q215613905/TVBoxOS](https://github.com/q215613905/TVBoxOS)（基于 CatVodTVOfficial/TVBoxOSC）
- [j4Uq/TVBoxOSC](https://github.com/j4Uq/TVBoxOSC) 的云端构建方案
