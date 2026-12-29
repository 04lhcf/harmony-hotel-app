# HarmonyOS 酒店预订 App（ArkTS）

用 ArkTS 与 ArkUI 声明式语法实现的酒店预订应用：8 个页面覆盖「搜酒店 → 看房型 → 下单 → 查订单」，另含收藏、地址管理、系统设置与帮助中心。

11 个 ArkTS 文件、约 1 400 行源码（去掉空行与注释约 1 070 行），无第三方 UI 库，全部用系统组件搭建。

## 页面

| 页面 | 文件 | 主要功能 |
|---|---|---|
| 首页 | `pages/Index.ets` | 搜索框本地过滤、入住/离店日期选择、酒店档次筛选、酒店卡片列表 |
| 酒店详情 | `pages/HotelDetail.ets` | 房型列表、按入住晚数计算总价、填写入住人信息并下单 |
| 我的订单 | `pages/OrderList.ets` | 订单列表、状态区分、删除、待支付订单入口 |
| 我的收藏 | `pages/Favorite.ets` | 收藏酒店列表、取消收藏二次确认 |
| 地址管理 | `pages/AddressManage.ets` | 地址列表、新增地址弹窗、删除确认 |
| 系统设置 | `pages/Setting.ets` | 分组设置项、通知/深色模式开关、退出登录确认 |
| 帮助中心 | `pages/HelpCenter.ets` | 常见问题折叠列表 |
| 个人中心 | `pages/UserCenter.ets` | 头像区与五个功能入口 |

## 技术点

- **导航**：底部 `Tabs + TabContent` 承载首页 / 订单 / 我的三个主 Tab；二级页面通过 `router.pushUrl` 跳转，并按 `hotelId`、入住与离店日期传参，详情页在 `aboutToAppear` 中 `router.getParams()` 取参渲染。
- **状态管理**：页面内状态用 `@State`；订单数据用 `@StorageLink` 绑定 `AppStorage`，下单后 `unshift` 进全局列表，首页与订单页实时同步。
- **弹窗与交互**：`@CustomDialog` 实现登录、确认预订、新增地址三个自定义弹窗；`DatePickerDialog` 选择入住/离店日期并按晚数计算总价；`AlertDialog` 做删除与退出登录的二次确认；`Toggle` 控制设置开关。
- **列表渲染**：`List + ForEach` 渲染酒店卡片与房型，`Scroll` 承载长页面，`layoutWeight` 做弹性布局。
- **数据建模**：定义 `Hotel`、`Room`、`OrderItem` 接口，配置 4 家酒店、12 种房型的本地数据，图片使用 `$r("app.media.*")` 引用本地资源。

## 目录结构

```
harmony-hotel-app/
├── AppScope/                     # 应用级配置与图标
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── entryability/     # 应用入口
│       │   ├── entrybackupability/
│       │   ├── model/HotelModel.ets   # 数据模型与 mock 数据
│       │   └── pages/            # 8 个页面
│       ├── resources/            # 图片、颜色、字符串资源
│       └── module.json5          # 路由与页面注册
├── build-profile.json5           # 编译配置（HarmonyOS 6.0.2 / API 22）
└── oh-package.json5
```

## 运行

1. 用 DevEco Studio 6.0 及以上打开工程根目录；
2. 等待 `oh_modules` 依赖同步完成；
3. 选择模拟器或真机运行 `entry` 模块。

工程未携带 `local.properties`（含本地 SDK 路径），首次打开时由 IDE 自动生成。

## 已知限制

- 数据全部为本地 mock，**未接入后端与网络请求**，搜索与筛选均在内存中完成；
- 登录、支付只有界面与状态流转，未对接真实账号与支付服务；
- 图片为演示素材，取自公开图源。

## License

MIT