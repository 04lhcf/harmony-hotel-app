import router from '@ohos.router';

// ========== 修正后的类型定义（必须包含url字段） ==========
interface MenuItem {
  icon: string;
  name: string;
  url: string;
}

@Component
struct UserCenter {
  // 菜单数据，类型完全匹配
  private menuList: MenuItem[] = [
    { icon: "📋", name: "我的订单", url: "pages/OrderList" },
    { icon: "❤️", name: "我的收藏", url: "" },
    { icon: "📍", name: "地址管理", url: "" },
    { icon: "⚙️", name: "系统设置", url: "" },
    { icon: "❓", name: "帮助中心", url: "" }
  ];

  // 菜单点击事件（有url就跳转，无url弹提示）
  private onMenuClick(item: MenuItem): void {
    if (item.url.trim() !== '') {
      try {
        router.pushUrl({ url: item.url });
      } catch (e) {
        console.error("页面跳转失败");
      }
    } else {
      AlertDialog.show({
        message: `${item.name}功能开发中`,
        confirm: { value: "知道了", action: () => {} }
      });
    }
  }

  build() {
    List({ space: 1 }) {
      ForEach(this.menuList, (item: MenuItem) => {
        ListItem() {
          Row() {
            Text(item.icon)
              .fontSize(20)
              .margin({ right: 15 });
            Text(item.name)
              .fontSize(16)
              .layoutWeight(1);
            Text(">")
              .fontSize(16)
              .opacity(0.4);
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 15, bottom: 15 })
          .backgroundColor(Color.White)
          .onClick(() => {
            this.onMenuClick(item);
          });
        }
      }, (item: MenuItem) => item.name)
    }
    .width('100%')
    .height('100%');
  }
}