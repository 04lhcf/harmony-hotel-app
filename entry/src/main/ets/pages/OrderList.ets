import router from '@ohos.router';

interface OrderItem {
  id: string;
  hotelName: string;
  roomName: string;
  checkInDate: string;
  checkOutDate: string;
  price: number;
  status: string;
}

@Entry
@Component
struct OrderList {
  @StorageLink('orderList') orderList: OrderItem[] = [];

  private delOrder(orderId: string): void {
    try {
      AlertDialog.show({
        title: "提示",
        message: "确定要删除这条订单吗？",
        primaryButton: { value: "取消", action: () => {} },
        secondaryButton: {
          value: "删除",
          fontColor: Color.Red,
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

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text("←").fontSize(20).onClick(() => { try { router.back(); } catch (e) {} });
        Text("我的订单").fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center);
        Text("  ").width(20);
      }.width('100%').height(56).padding({ left: 15, right: 15 }).backgroundColor(Color.White);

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
        }
        .width('100%')
        .height('100%')
        .layoutWeight(1)
        .padding({ top: 15 });
      } else {
        Column() {
          Text("暂无订单").fontSize(16).fontColor('#999');
          Text("去首页预订酒店吧").fontSize(14).fontColor('#BBB').margin({ top: 8 });
          Button("去预订").backgroundColor('#2F80ED').fontColor(Color.White).margin({ top: 20 })
            .onClick(() => { try { router.back(); } catch (e) {} });
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center);
      }
    }.width('100%').height('100%').backgroundColor('#F5F7FA');
  }
}