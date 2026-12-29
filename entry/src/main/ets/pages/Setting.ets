import router from '@ohos.router';

interface SettingItem {
  name: string;
  desc?: string;
  type: "item" | "switch";
}

interface SettingGroup {
  title: string;
  list: SettingItem[];
}

@Entry
@Component
struct Setting {
  private settingGroups: SettingGroup[] = [
    {
      title: "账号设置",
      list: [
        { name: "修改密码", type: "item" },
        { name: "绑定手机号", desc: "138****8888", type: "item" }
      ]
    },
    {
      title: "通用设置",
      list: [
        { name: "消息通知", type: "switch" },
        { name: "深色模式", type: "switch" },
        { name: "清除缓存", desc: "12.5MB", type: "item" }
      ]
    },
    {
      title: "关于",
      list: [
        { name: "关于我们", type: "item" },
        { name: "用户协议", type: "item" },
        { name: "隐私政策", type: "item" },
        { name: "版本号", desc: "v1.0.0", type: "item" }
      ]
    }
  ];

  @State switchStates: Record<string, boolean> = {
    "消息通知": true,
    "深色模式": false
  };

  private onItemClick(item: SettingItem): void {
    try {
      AlertDialog.show({
        message: `${item.name}功能开发中`,
        confirm: { value: "知道了", action: () => {} }
      });
    } catch (e) {}
  }

  build() {
    Column() {
      Row() {
        Text("←").fontSize(20).onClick(() => { try { router.back(); } catch (e) {} });
        Text("系统设置").fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center);
        Text("  ").width(20);
      }.width('100%').height(56).padding({ left: 15, right: 15 }).backgroundColor(Color.White);

      Scroll() {
        Column({ space: 20 }) {
          ForEach(this.settingGroups, (group: SettingGroup) => {
            Column() {
              Text(group.title).fontSize(14).fontColor('#666').padding({ left: 20, bottom: 8 }).width('100%');
              Column({ space: 1 }) {
                ForEach(group.list, (item: SettingItem) => {
                  Row() {
                    Text(item.name).fontSize(16).layoutWeight(1);
                    if (item.desc) {
                      Text(item.desc).fontSize(14).fontColor('#999').margin({ right: 10 });
                    }
                    if (item.type === 'switch') {
                      Toggle({ type: ToggleType.Switch, isOn: this.switchStates[item.name] })
                        .selectedColor('#2F80ED')
                        .onChange((isOn: boolean) => { this.switchStates[item.name] = isOn; });
                    } else {
                      Text(">").fontSize(16).opacity(0.4);
                    }
                  }
                  .width('100%')
                  .padding({ left: 20, right: 20, top: 14, bottom: 14 })
                  .backgroundColor(Color.White)
                  .onClick(() => {
                    if (item.type === 'item') this.onItemClick(item);
                  });
                }, (item: SettingItem) => item.name)
              }.borderRadius(8);
            }.width('100%');
          }, (group: SettingGroup) => group.title)

          Button("退出登录")
            .width('90%').height(44).backgroundColor(Color.White)
            .fontColor(Color.Red).borderRadius(22).margin({ top: 20 })
            .onClick(() => {
              try {
                AlertDialog.show({
                  title: "提示",
                  message: "确定退出登录吗？",
                  primaryButton: { value: "取消", action: () => {} },
                  secondaryButton: {
                    value: "退出", fontColor: Color.Red,
                    action: () => { try { router.back(); } catch (e) {} }
                  }
                });
              } catch (e) {}
            });
        }.width('100%').padding({ top: 15, bottom: 30 });
      }.layoutWeight(1);
    }.width('100%').height('100%').backgroundColor('#F5F7FA');
  }
}