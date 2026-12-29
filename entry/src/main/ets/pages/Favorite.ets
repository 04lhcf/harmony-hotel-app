import router from '@ohos.router';

interface Hotel {
  id: number;
  name: string;
  image: Resource | string;
  level: string;
  rating: number;
  location: string;
  price: number;
}

@Entry
@Component
struct Favorite {
  // 模拟收藏数据，可后续对接全局收藏状态
  @State favoriteList: Hotel[] = [
    {
      id: 2, name: "城市中心精品酒店", image: $r("app.media.hotel2"),
      level: "舒适型", rating: 4.8, location: "市中心商业区", price: 399
    }
  ];

  private cancelFavorite(hotelId: number): void {
    try {
      AlertDialog.show({
        title: "提示",
        message: "确定取消收藏该酒店吗？",
        primaryButton: { value: "取消", action: () => {} },
        secondaryButton: {
          value: "取消收藏",
          fontColor: Color.Red,
          action: () => {
            const index = this.favoriteList.findIndex((item: Hotel) => item.id === hotelId);
            if (index === -1) return;
            this.favoriteList.splice(index, 1);
          }
        }
      });
    } catch (e) {}
  }

  build() {
    Column() {
      Row() {
        Text("←").fontSize(20).onClick(() => { try { router.back(); } catch (e) {} });
        Text("我的收藏").fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center);
        Text("  ").width(20);
      }.width('100%').height(56).padding({ left: 15, right: 15 }).backgroundColor(Color.White);

      if (this.favoriteList.length > 0) {
        List({ space: 15 }) {
          ForEach(this.favoriteList, (hotel: Hotel) => {
            ListItem() {
              Row() {
                Image(hotel.image).width(100).height(80).borderRadius(8).objectFit(ImageFit.Cover).flexShrink(0);
                Column() {
                  Text(hotel.name).fontSize(16).fontWeight(FontWeight.Medium).width('100%');
                  Text(`⭐ ${hotel.rating} · ${hotel.location}`).fontSize(12).opacity(0.6).margin({ top: 4 });
                  Text(`¥${hotel.price}/晚起`).fontSize(16).fontColor('#FF6000').fontWeight(FontWeight.Bold).margin({ top: 4 });
                }.layoutWeight(1).margin({ left: 12 });
                Text("❤️").fontSize(20).onClick(() => { this.cancelFavorite(hotel.id); });
              }
              .width('95%').padding(12).backgroundColor(Color.White).borderRadius(12);
            }
          }, (hotel: Hotel) => hotel.id.toString())
        }
        .width('100%')
        .height('100%')
        .layoutWeight(1)
        .padding({ top: 15 });
      } else {
        Column() {
          Text("暂无收藏").fontSize(16).fontColor('#999');
          Text("快去收藏心仪的酒店吧").fontSize(14).fontColor('#BBB').margin({ top: 8 });
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center);
      }
    }.width('100%').height('100%').backgroundColor('#F5F7FA');
  }
}