import router from '@ohos.router';

interface Room {
  id: number;
  name: string;
  image: Resource;
  bedType: string;
  size: string;
  breakfast: string;
  price: number;
  available: number;
}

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
  description: string;
  rooms: Room[];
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

@CustomDialog
struct BookingDialog {
  hotelName: string = '';
  roomName: string = '';
  checkInDate: string = '';
  checkOutDate: string = '';
  totalPrice: number = 0;
  stayDays: number = 0;
  controller: CustomDialogController = new CustomDialogController({ builder: {} });
  onConfirm: (name: string, phone: string) => void = () => {};
  @State innerName: string = '';
  @State innerPhone: string = '';

  build() {
    Column({ space: 15 }) {
      Text("确认预订").fontSize(22).fontWeight(FontWeight.Bold).width('100%');
      Text(`入住：${this.checkInDate}  离店：${this.checkOutDate}`).fontSize(14).opacity(0.7).width('100%');
      Text(`共${this.stayDays}晚  总计：¥${this.totalPrice}`).fontSize(16).fontWeight(FontWeight.Bold).width('100%');
      TextInput({ placeholder: "请输入入住人姓名", text: this.innerName })
        .width('100%').height(45).onChange((val: string) => { this.innerName = val; });
      TextInput({ placeholder: "请输入联系电话", text: this.innerPhone })
        .width('100%').height(45).type(InputType.PhoneNumber)
        .onChange((val: string) => { this.innerPhone = val; });
      Row({ space: 15 }) {
        Button("取消").layoutWeight(1).height(45).backgroundColor('#EEEEEE').fontColor('#333333')
          .onClick(() => { this.controller.close(); });
        Button("确认预订").layoutWeight(1).height(45).backgroundColor('#2F80ED').fontColor(Color.White)
          .onClick(() => {
            this.onConfirm(this.innerName, this.innerPhone);
            this.controller.close();
          });
      }.width('100%').margin({ top: 5 });
    }.width('85%').padding(25).backgroundColor(Color.White).borderRadius(15);
  }
}

@Entry
@Component
struct HotelDetail {
  @State hotel: Hotel | null = null;
  @State checkInDate: string = "2026-06-15";
  @State checkOutDate: string = "2026-06-16";
  @State selectedRoom: Room | null = null;
  @StorageLink('orderList') orderList: OrderItem[] = [];
  private dialogController: CustomDialogController | null = null;

  // 4家酒店完整数据，封面+所有房型全部使用本地图片
  private hotelDataList: Hotel[] = [
    {
      id: 1, name: "城市快捷酒店", image: $r("app.media.hotel1"),
      level: "经济型", rating: 4.2, reviews: 856, location: "火车站旁", price: 199,
      tags: ["免费停车", "24小时前台"],
      description: "酒店环境整洁，设施齐全，地理位置优越，出行便利，是短途出行的高性价比之选。",
      rooms: [
        { id: 101, name: "标准单人房", image: $r("app.media.room1_1"), bedType: "单人床", size: "25㎡", breakfast: "含单早", price: 199, available: 12 },
        { id: 102, name: "标准大床房", image: $r("app.media.room1_2"), bedType: "1.5米大床", size: "20㎡", breakfast: "不含早", price: 219, available: 8 },
        { id: 103, name: "标准双床房", image: $r("app.media.room1_3"), bedType: "1.2米双床", size: "22㎡", breakfast: "不含早", price: 239, available: 6 }
      ]
    },
    {
      id: 2, name: "城市中心精品酒店", image: $r("app.media.hotel2"),
      level: "舒适型", rating: 4.8, reviews: 1256, location: "市中心商业区", price: 399,
      tags: ["免费早餐", "免费停车", "健身房"],
      description: "酒店位于城市核心商圈，配套设施完善，提供优质服务与舒适入住体验，适合商务与休闲出行。",
      rooms: [
        { id: 201, name: "豪华大床房", image: $r("app.media.room2_1"), bedType: "1.8米大床", size: "35㎡", breakfast: "含双早", price: 399, available: 8 },
        { id: 202, name: "商务套房", image: $r("app.media.room2_2"), bedType: "大床", size: "50㎡", breakfast: "含双早", price: 599, available: 5 },
        { id: 203, name: "观景套房", image: $r("app.media.room2_3"), bedType: "超大床", size: "65㎡", breakfast: "含双早", price: 899, available: 2 }
      ]
    },
    {
      id: 3, name: "星宸国际大酒店", image: $r("app.media.hotel3"),
      level: "高档型", rating: 4.7, reviews: 2108, location: "CBD商务中心", price: 699,
      tags: ["行政酒廊", "恒温泳池", "商务中心"],
      description: "五星级标准商务酒店，配备完善的会议与休闲设施，专业管家服务，是商务出行的优选。",
      rooms: [
        { id: 301, name: "高级大床房", image: $r("app.media.room3_1"), bedType: "1.8米大床", size: "42㎡", breakfast: "含双早", price: 699, available: 10 },
        { id: 302, name: "行政套房", image: $r("app.media.room3_2"), bedType: "大床", size: "60㎡", breakfast: "含行政早", price: 999, available: 4 },
        { id: 303, name: "总统套房", image: $r("app.media.room3_3"), bedType: "超大床", size: "120㎡", breakfast: "含双早", price: 1899, available: 1 }
      ]
    },
    {
      id: 4, name: "云端海景度假酒店", image: $r("app.media.hotel4"),
      level: "豪华型", rating: 4.9, reviews: 986, location: "海滨度假区", price: 1299,
      tags: ["私人海滩", "SPA水疗", "米其林餐厅"],
      description: "一线海景豪华度假酒店，独享私人海滩，配备高端SPA与星级餐厅，打造极致度假体验。",
      rooms: [
        { id: 401, name: "海景大床房", image: $r("app.media.room4_1"), bedType: "2米大床", size: "55㎡", breakfast: "含双早", price: 1299, available: 8 },
        { id: 402, name: "泳池别墅", image: $r("app.media.room4_2"), bedType: "大床", size: "150㎡", breakfast: "含私人早餐", price: 2899, available: 3 },
        { id: 403, name: "总统海景别墅", image: $r("app.media.room4_3"), bedType: "超大床", size: "300㎡", breakfast: "专属管家早餐", price: 5899, available: 1 }
      ]
    }
  ];

  private getStayDays(): number {
    const inTime = new Date(this.checkInDate).getTime();
    const outTime = new Date(this.checkOutDate).getTime();
    const diff = Math.ceil((outTime - inTime) / (1000 * 3600 * 24));
    return Math.max(1, diff);
  }

  private getTotalPrice(): number {
    if (!this.selectedRoom) return 0;
    return this.selectedRoom.price * this.getStayDays();
  }

  selectCheckInDate(): void {
    try {
      DatePickerDialog.show({
        start: new Date("2020-01-01"), end: new Date("2030-12-31"),
        selected: new Date(this.checkInDate),
        onAccept: (value: DatePickerResult) => {
          const year = value.year ?? 2026;
          const month = (value.month ?? 0) + 1;
          const day = value.day ?? 1;
          this.checkInDate = `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
        }
      });
    } catch (e) {}
  }

  selectCheckOutDate(): void {
    try {
      DatePickerDialog.show({
        start: new Date("2020-01-01"), end: new Date("2030-12-31"),
        selected: new Date(this.checkOutDate),
        onAccept: (value: DatePickerResult) => {
          const year = value.year ?? 2026;
          const month = (value.month ?? 0) + 1;
          const day = value.day ?? 1;
          this.checkOutDate = `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
        }
      });
    } catch (e) {}
  }

  aboutToAppear(): void {
    try {
      const params = router.getParams() as Record<string, number | string>;
      if (params && params.hotelId) {
        const hotelId = params.hotelId as number;
        const target = this.hotelDataList.find((item: Hotel) => item.id === hotelId);
        if (target) this.hotel = target;
        this.checkInDate = (params.checkInDate as string) || "2026-06-15";
        this.checkOutDate = (params.checkOutDate as string) || "2026-06-16";
      }
    } catch (e) {}
  }

  private openBookingDialog(room: Room): void {
    this.selectedRoom = room;
    try {
      this.dialogController = new CustomDialogController({
        builder: BookingDialog({
          hotelName: this.hotel?.name || '', roomName: room.name,
          checkInDate: this.checkInDate, checkOutDate: this.checkOutDate,
          totalPrice: this.getTotalPrice(), stayDays: this.getStayDays(),
          onConfirm: (name: string, phone: string) => { this.submitBooking(name, phone); }
        }),
        autoCancel: true, alignment: DialogAlignment.Center
      });
      this.dialogController.open();
    } catch (e) {}
  }

  private submitBooking(name: string, phone: string): void {
    if (name.trim() === '' || phone.trim() === '') {
      try { AlertDialog.show({ message: "请填写完整入住人信息", confirm: { value: "知道了", action: () => {} } }); } catch (e) {}
      return;
    }
    if (!this.selectedRoom || !this.hotel) return;

    const newOrder: OrderItem = {
      id: "ORD" + Date.now().toString(),
      hotelName: this.hotel.name, roomName: this.selectedRoom.name,
      checkInDate: this.checkInDate, checkOutDate: this.checkOutDate,
      price: this.getTotalPrice(), status: "待支付"
    };
    this.orderList.unshift(newOrder);

    try {
      AlertDialog.show({
        message: `预订成功！共${this.getStayDays()}晚，总计¥${this.getTotalPrice()}`,
        confirm: { value: "查看订单", action: () => { router.back(); } }
      });
    } catch (e) {}
  }

  build() {
    Column() {
      if (this.hotel) {
        Image(this.hotel.image).width('100%').height(250).objectFit(ImageFit.Cover);

        Scroll() {
          Column() {
            Column() {
              Text(this.hotel.name).fontSize(24).fontWeight(FontWeight.Bold).width('100%');
              Row() {
                Text(`⭐ ${this.hotel.rating}`).fontSize(16).fontColor('#FF9800').fontWeight(FontWeight.Bold);
                Text(` · ${this.hotel.reviews}条评价`).fontSize(14).opacity(0.6);
              }.margin({ top: 8, bottom: 12 });
              Text(`📍 ${this.hotel.location}`).fontSize(14).opacity(0.6).width('100%');
              Text(this.hotel.description)
                .fontSize(14).lineHeight(22).opacity(0.8).width('100%').margin({ top: 12 });
            }.width('100%').padding(20);

            Row() {
              Column() {
                Text("入住日期").fontSize(12).opacity(0.6);
                Text(this.checkInDate).fontSize(16).fontWeight(FontWeight.Medium).margin({ top: 4 })
                  .onClick(() => this.selectCheckInDate());
              }.layoutWeight(1).alignItems(HorizontalAlign.Center);
              Text("→").fontSize(24).margin({ left: 10, right: 10 });
              Column() {
                Text("离店日期").fontSize(12).opacity(0.6);
                Text(this.checkOutDate).fontSize(16).fontWeight(FontWeight.Medium).margin({ top: 4 })
                  .onClick(() => this.selectCheckOutDate());
              }.layoutWeight(1).alignItems(HorizontalAlign.Center);
            }.width('90%').padding(20).backgroundColor(Color.White).borderRadius(12).margin({ bottom: 15 });

            Column() {
              Text("可选房型").fontSize(20).fontWeight(FontWeight.Bold).width('100%').margin({ bottom: 15 });

              List({ space: 15 }) {
                ForEach(this.hotel.rooms, (room: Room) => {
                  ListItem() {
                    Row({ space: 12 }) {
                      // 左侧房型本地图片
                      Image(room.image)
                        .width(120).height(90).borderRadius(8).objectFit(ImageFit.Cover)
                        .flexShrink(0);

                      Column() {
                        Text(room.name).fontSize(18).fontWeight(FontWeight.Medium).width('100%');
                        Text(`${room.bedType} · ${room.size} · ${room.breakfast}`)
                          .fontSize(12).opacity(0.6).margin({ top: 5, bottom: 5 });
                        Text(`剩余${room.available}间`).fontSize(12).fontColor('#F44336');
                      }.layoutWeight(1);

                      Column() {
                        Text(`¥${room.price}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#FF6000');
                        Text("/晚").fontSize(12).opacity(0.6);
                        Button("预订")
                          .width(80).height(36).backgroundColor('#2F80ED').fontColor(Color.White)
                          .borderRadius(18).margin({ top: 10 })
                          .onClick(() => { this.openBookingDialog(room); });
                      }.alignItems(HorizontalAlign.End).flexShrink(0);
                    }
                    .width('100%').padding(10).backgroundColor('#F9F9F9').borderRadius(8);
                  }
                }, (room: Room) => room.id.toString())
              }.width('100%').height(400);
            }.width('100%').padding(20);
          }.width('100%');
        }.layoutWeight(1);
      } else {
        Column() {
          Text("酒店信息加载失败").fontSize(16).opacity(0.6);
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center);
      }
    }.width('100%').height('100%').backgroundColor(Color.White);
  }
}