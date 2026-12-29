import router from '@ohos.router';

interface FaqItem {
  id: number;
  question: string;
  answer: string;
  isOpen: boolean;
}

@Entry
@Component
struct HelpCenter {
  @State faqList: FaqItem[] = [
    {
      id: 1,
      question: "如何预订酒店？",
      answer: "在首页选择心仪的酒店，点击查看详情，选择对应房型后点击预订，填写入住人信息并提交即可生成订单。",
      isOpen: false
    },
    {
      id: 2,
      question: "预订后可以取消吗？",
      answer: "待支付状态的订单可直接删除取消；已支付订单需根据酒店取消政策操作，部分房型支持入住前免费取消。",
      isOpen: false
    },
    {
      id: 3,
      question: "入住日期可以修改吗？",
      answer: "提交预订前可在详情页自由选择入住与离店日期；提交后如需修改请联系酒店前台或客服处理。",
      isOpen: false
    },
    {
      id: 4,
      question: "如何查看我的订单？",
      answer: "点击底部「订单」标签，或进入「我的」页面点击「我的订单」，即可查看全部预订记录。",
      isOpen: false
    },
    {
      id: 5,
      question: "忘记密码怎么办？",
      answer: "可在登录页点击「忘记密码」，通过绑定手机号验证后重置密码；也可联系人工客服协助处理。",
      isOpen: false
    },
    {
      id: 6,
      question: "联系客服",
      answer: "客服电话：400-888-8888，服务时间：每日 9:00 - 21:00。",
      isOpen: false
    }
  ];

  private toggleFaq(id: number): void {
    const index = this.faqList.findIndex((item: FaqItem) => item.id === id);
    if (index === -1) return;
    this.faqList[index].isOpen = !this.faqList[index].isOpen;
  }

  build() {
    Column() {
      Row() {
        Text("←").fontSize(20).onClick(() => { try { router.back(); } catch (e) {} });
        Text("帮助中心").fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center);
        Text("  ").width(20);
      }.width('100%').height(56).padding({ left: 15, right: 15 }).backgroundColor(Color.White);

      List({ space: 1 }) {
        ForEach(this.faqList, (item: FaqItem) => {
          ListItem() {
            Column() {
              Row() {
                Text(item.question).fontSize(16).layoutWeight(1);
                Text(item.isOpen ? "∧" : "∨").fontSize(18).opacity(0.5);
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 16, bottom: 16 })
              .onClick(() => { this.toggleFaq(item.id); });

              if (item.isOpen) {
                Text(item.answer)
                  .fontSize(14).lineHeight(22).opacity(0.7)
                  .width('100%')
                  .padding({ left: 20, right: 20, bottom: 16 });
              }
            }
            .width('100%')
            .backgroundColor(Color.White);
          }
        }, (item: FaqItem) => item.id.toString())
      }
      .width('100%')
      .layoutWeight(1)
      .margin({ top: 15 });
    }.width('100%').height('100%').backgroundColor('#F5F7FA');
  }
}