import router from '@ohos.router';

interface Hotel {
  id: number;
  name: string;
  image: Resource;
  level: string;
  rating: number;
  reviews: number;
  location: string;
  price: number;
  tags: string[];
}

interface OrderItem {
  id: string;
  hotelName: string;
  roomName: string;
  checkInDate: string;
  checkOutDate: string;
  price: number;
  status: string;
}

interface MenuItem {
  icon: string;
  name: string;
  url: string;
}

interface TabItem {
  icon: string;
  name: string;
}

@CustomDialog
struct LoginDialog {
  controller: CustomDialogController = new CustomDialogController({ builder: {} });
  onLoginSuccess: (name: string) => void = () => {};
  @State account: string = '';
  @State password: string = '';

  build() {
    Column({ space: 18 }) {
      Text("用户登录").fontSize(22).fontWeight(FontWeight.Bold).width('100%');
      TextInput({ placeholder: "请输入账号", text: this.account })
        .width('100%').height(45)
        .onChange((val: string) => { this.account = val; });
      TextInput({ placeholder: "请输入密码", text: this.password })
        .width('100%').height(45).type(InputType.Password)
        .onChange((val: string) => { this.password = val; });
      Row({ space: 15 }) {
        Button("取消").layoutWeight(1).height(42).backgroundColor('#EEEEEE').fontColor('#333333')
          .onClick(() => { this.controller.close(); });
        Button("登录").layoutWeight(1).height(42).backgroundColor('#2F80ED').fontColor(Color.White)
          .onClick(() => {
            if (this.account.trim() === '' || this.password.trim() === '') {
              try {
                AlertDialog.show({ message: "账号和密码不能为空", confirm: { value: "知道了", action: () => {} } });
              } catch (e) {}
              return;
            }
            this.onLoginSuccess(this.account);
            this.controller.close();
          });
      }.width('100%').margin({ top: 5 });
    }.width('85%').padding(25).backgroundColor(Color.White).borderRadius(15);
  }
}

@Entry
@Component
struct Index {
  @State private currentTab: number = 0;
  @State private searchKeyword: string = "";
  @State private selectedLevel: string = "全部";
  @State private checkInDate: string = "2026-06-15";
  @State private checkOutDate: string = "2026-06-16";
  @StorageLink('orderList') orderList: OrderItem[] = [];
  @State private isLogin: boolean = false;
  @State private userName: string = '';
  private loginController: CustomDialogController | null = null;

  private levelList: string[] = ["全部", "经济型", "舒适型", "高档型", "豪华型"];
  private tabList: TabItem[] = [
    { icon: "🏠", name: "首页" },
    { icon: "📋", name: "订单" },
    { icon: "👤", name: "我的" }
  ];
  private menuList: MenuItem[] = [
    { icon: "📋", name: "我的订单", url: "pages/OrderList" },
    { icon: "❤️", name: "我的收藏", url: "pages/Favorite" },
    { icon: "📍", name: "地址管理", url: "pages/AddressManage" },
    { icon: "⚙️", name: "系统设置", url: "pages/Setting" },
    { icon: "❓", name: "帮助中心", url: "pages/HelpCenter" }
  ];

  // 4家酒店全部使用本地封面图片
  private hotelList: Hotel[] = [
    {
      id: 1, name: "城市快捷酒店", image: $r("app.media.hotel1"),
      level: "经济型", rating: 4.2, reviews: 856, location: "火车站旁", price: 199,
      tags: ["免费停车", "24小时前台"]
    },
    {
      id: 2, name: "城市中心精品酒店", image: $r("app.media.hotel2"),
      level: "舒适型", rating: 4.8, reviews: 1256, location: "市中心商业区", price: 399,
      tags: ["免费早餐", "免费停车", "健身房"]
    },
    {
      id: 3, name: "星宸国际大酒店", image: $r("app.media.hotel3"),
      level: "高档型", rating: 4.7, reviews: 2108, location: "CBD商务中心", price: 699,
      tags: ["行政酒廊", "恒温泳池", "商务中心"]
    },
    {
      id: 4, name: "云端海景度假酒店", image: $r("app.media.hotel4"),
      level: "豪华型", rating: 4.9, reviews: 986, location: "海滨度假区", price: 1299,
      tags: ["私人海滩", "SPA水疗", "米其林餐厅"]
    }
  ];

  private openLoginDialog(): void {
    try {
      this.loginController = new CustomDialogController({
        builder: LoginDialog({ onLoginSuccess: (name: string) => { this.userName = name; this.isLogin = true; } }),
        autoCancel: true, alignment: DialogAlignment.Center
      });
      this.loginController.open();
    } catch (e) {}
  }

  private logout(): void {
    try {
      AlertDialog.show({
        title: "提示", message: "确定要退出登录吗？",
        primaryButton: { value: "取消", action: () => {} },
        secondaryButton: { value: "退出", fontColor: Color.Red, action: () => { this.isLogin = false; this.userName = ''; } }
      });
    } catch (e) {}
  }

  private delOrder(orderId: string): void {
    try {
      AlertDialog.show({
        title: "提示", message: "确定要删除这条订单吗？",
        primaryButton: { value: "取消", action: () => {} },
        secondaryButton: {
          value: "删除", fontColor: Color.Red,
          action: () => {
            const index = this.orderList.findIndex((item: OrderItem) => item.id === orderId);
            if (index === -1) return;
            this.orderList.splice(index, 1);
            try { AppStorage.setOrCreate('orderList', this.orderList); } catch (e) {}
          }
        }
      });
    } catch (e) {}
  }

  private onMenuClick(item: MenuItem): void {
    if (item.url.trim() !== '') {
      try {
        router.pushUrl({ url: item.url });
      } catch (e) {
        console.error("页面跳转失败");
      }
    } else {
      try {
        AlertDialog.show({ message: `${item.name}功能开发中`, confirm: { value: "知道了", action: () => {} } });
      } catch (e) {}
    }
  }

  private getFilteredHotels(): Hotel[] {
    return this.hotelList.filter((item: Hotel) => {
      const matchLevel = this.selectedLevel === "全部" || item.level === this.selectedLevel;
      const matchSearch = this.searchKeyword.trim() === "" || item.name.includes(this.searchKeyword) || item.location.includes(this.searchKeyword);
      return matchLevel && matchSearch;
    });
  }

  private openDatePicker(type: "in" | "out"): void {
    try {
      const initDate = new Date(type === "in" ? this.checkInDate : this.checkOutDate);
      DatePickerDialog.show({
        start: new Date("2025-01-01"), end: new Date("2026-12-31"), selected: initDate,
        onAccept: (value: DatePickerResult) => {
          const year = value.year ?? 2025;
          const month = (value.month ?? 0) + 1;
          const day = value.day ?? 1;
          const dateStr = `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
          type === "in" ? this.checkInDate = dateStr : this.checkOutDate = dateStr;
        }
      });
    } catch (e) {}
  }

  private goToDetail(hotel: Hotel): void {
    try {
      router.pushUrl({
        url: "pages/HotelDetail",
        params: { hotelId: hotel.id, checkInDate: this.checkInDate, checkOutDate: this.checkOutDate }
      });
    } catch (e) {}
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentTab }) {
        TabContent() {
          Column() {
            TextInput({ placeholder: "搜索酒店/目的地" })
              .width('90%').height(40).borderRadius(20).backgroundColor(Color.White)
              .padding({ left: 15, right: 15 }).margin({ top: 20, bottom: 15 })
              .onChange((val: string) => { this.searchKeyword = val; });

            Row() {
              Column() { Text("入住").fontSize(12).opacity(0.6); Text(this.checkInDate).fontSize(16); }
              .layoutWeight(1).onClick(() => this.openDatePicker("in"));
              Text("→").fontSize(20).margin({ left: 10, right: 10 });
              Column() { Text("离店").fontSize(12).opacity(0.6); Text(this.checkOutDate).fontSize(16); }
              .layoutWeight(1).onClick(() => this.openDatePicker("out"));
            }.width('90%').padding(15).backgroundColor(Color.White).borderRadius(10).margin({ bottom: 15 });

            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.levelList, (level: string) => {
                  Text(level)
                    .fontSize(14).padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .backgroundColor(this.selectedLevel === level ? '#2F80ED' : Color.White)
                    .fontColor(this.selectedLevel === level ? Color.White : Color.Black)
                    .borderRadius(16)
                    .onClick(() => { this.selectedLevel = level; });
                }, (level: string) => level)
              }.padding({ left: 15, right: 15 });
            }.width('100%').margin({ bottom: 15 });

            List({ space: 15 }) {
              ForEach(this.getFilteredHotels(), (hotel: Hotel) => {
                ListItem() {
                  Column() {
                    Image(hotel.image).width('100%').height(180).borderRadius(12).objectFit(ImageFit.Cover);
                    Column() {
                      Text(hotel.name).fontSize(20).fontWeight(FontWeight.Bold).width('100%');
                      Row() {
                        Text(`⭐ ${hotel.rating}`).fontSize(14).fontColor('#FF9800');
                        Text(` · ${hotel.reviews}条评价 · ${hotel.location}`).fontSize(12).opacity(0.6);
                      }.margin({ top: 5, bottom: 10 });
                      Row({ space: 8 }) {
                        ForEach(hotel.tags, (tag: string) => {
                          Text(tag).fontSize(12).padding({ left: 8, right: 8, top: 3, bottom: 3 })
                            .backgroundColor('#E3F2FD').fontColor('#1976D2').borderRadius(4);
                        }, (tag: string) => tag)
                      }.margin({ bottom: 10 });
                      Row() {
                        Text(`¥${hotel.price}`).fontSize(22).fontWeight(FontWeight.Bold).fontColor('#FF6000');
                        Text("/晚起").fontSize(14).opacity(0.6);
                        Blank();
                        Button("查看详情").backgroundColor('#2F80ED').fontColor(Color.White).borderRadius(20)
                          .onClick(() => this.goToDetail(hotel));
                      }.width('100%');
                    }.width('100%').padding(15);
                  }.width('95%').backgroundColor(Color.White).borderRadius(12);
                }
              }, (hotel: Hotel) => hotel.id.toString())
            }.width('100%').height('100%').layoutWeight(1);
          }.width('100%').height('100%').backgroundColor('#F5F7FA');
        }.tabBar(this.tabBuilder(0));

        TabContent() {
          Column() {
            Text("我的订单").fontSize(22).fontWeight(FontWeight.Bold)
              .width('100%').textAlign(TextAlign.Center).padding({ top: 20, bottom: 20 });
            if (this.orderList.length > 0) {
              List({ space: 15 }) {
                ForEach(this.orderList, (order: OrderItem) => {
                  ListItem() {
                    Column() {
                      Row() {
                        Text(order.hotelName).fontSize(18).layoutWeight(1);
                        Text(order.status).fontSize(14)
                          .fontColor(order.status === "待支付" ? '#FF6000' : '#4CAF50');
                      }.width('100%');
                      Text(order.roomName).fontSize(14).opacity(0.6).margin({ top: 5 });
                      Text(`${order.checkInDate} 至 ${order.checkOutDate}`).fontSize(14).opacity(0.6).margin({ top: 3 });
                      Row() {
                        Text(`总计：¥${order.price}`).fontSize(16).fontWeight(FontWeight.Bold).layoutWeight(1);
                        Button("删除").width(70).height(32).backgroundColor(Color.Red)
                          .fontColor(Color.White).borderRadius(16).margin({ right: 10 })
                          .onClick(() => { this.delOrder(order.id); });
                        if (order.status === "待支付") {
                          Button("去支付").width(80).height(32).backgroundColor('#2F80ED')
                            .fontColor(Color.White).borderRadius(16).onClick(() => {});
                        }
                      }.width('100%').margin({ top: 10 });
                    }.width('95%').padding(15).backgroundColor(Color.White).borderRadius(12);
                  }
                }, (order: OrderItem) => order.id)
              }.width('100%').height('100%').layoutWeight(1);
            } else {
              Column() {
                Text("暂无订单").fontSize(16).fontColor('#999');
                Text("去首页预订酒店吧").fontSize(14).fontColor('#BBB').margin({ top: 8 });
              }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center);
            }
          }.width('100%').height('100%').backgroundColor('#F5F7FA');
        }.tabBar(this.tabBuilder(1));

        TabContent() {
          Column() {
            Column() {
              Text("👤").fontSize(60).margin({ bottom: 10 });
              if (this.isLogin) {
                Text(this.userName).fontSize(20).fontWeight(FontWeight.Medium);
                Button("退出登录").width(100).height(32).backgroundColor('#EEEEEE').fontColor('#666666')
                  .margin({ top: 10 }).onClick(() => { this.logout(); });
              } else {
                Text("游客用户").fontSize(20);
                Text("点击登录").fontSize(14).fontColor('#2F80ED').margin({ top: 5 })
                  .onClick(() => { this.openLoginDialog(); });
              }
            }.width('100%').padding({ top: 40, bottom: 30 }).alignItems(HorizontalAlign.Center);

            List({ space: 1 }) {
              ForEach(this.menuList, (item: MenuItem) => {
                ListItem() {
                  Row() {
                    Text(item.icon).fontSize(20).margin({ right: 15 });
                    Text(item.name).fontSize(16).layoutWeight(1);
                    Text(">").fontSize(16).opacity(0.4);
                  }.width('100%').padding({ left: 20, right: 20, top: 15, bottom: 15 })
                  .backgroundColor(Color.White).onClick(() => { this.onMenuClick(item); });
                }
              }, (item: MenuItem) => item.name)
            }.width('100%').height('100%').layoutWeight(1);
          }.width('100%').height('100%').backgroundColor('#F5F7FA');
        }.tabBar(this.tabBuilder(2));
      }
      .barMode(BarMode.Fixed).barBackgroundColor(Color.White)
      .onChange((index: number) => { this.currentTab = index; })
      .layoutWeight(1);
    }.width('100%').height('100%');
  }

  @Builder
  private tabBuilder(index: number) {
    Column() {
      Text(this.tabList[index].icon).fontSize(22);
      Text(this.tabList[index].name).fontSize(12)
        .fontColor(this.currentTab === index ? '#2F80ED' : '#999999');
    }.width('100%').height(56).justifyContent(FlexAlign.Center);
  }
}