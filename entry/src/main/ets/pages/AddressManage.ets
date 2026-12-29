import router from '@ohos.router';

interface AddressItem {
  id: number;
  name: string;
  phone: string;
  address: string;
  isDefault: boolean;
}

@CustomDialog
struct AddAddressDialog {
  controller: CustomDialogController = new CustomDialogController({ builder: {} });
  onSave: (name: string, phone: string, address: string) => void = () => {};
  @State name: string = '';
  @State phone: string = '';
  @State address: string = '';

  build() {
    Column({ space: 15 }) {
      Text("新增地址").fontSize(20).fontWeight(FontWeight.Bold).width('100%');
      TextInput({ placeholder: "收货人姓名", text: this.name })
        .width('100%').height(42).onChange((val: string) => { this.name = val; });
      TextInput({ placeholder: "联系电话", text: this.phone })
        .width('100%').height(42).type(InputType.PhoneNumber)
        .onChange((val: string) => { this.phone = val; });
      TextInput({ placeholder: "详细地址", text: this.address })
        .width('100%').height(42).onChange((val: string) => { this.address = val; });
      Row({ space: 15 }) {
        Button("取消").layoutWeight(1).height(40).backgroundColor('#EEEEEE').fontColor('#333')
          .onClick(() => { this.controller.close(); });
        Button("保存").layoutWeight(1).height(40).backgroundColor('#2F80ED').fontColor(Color.White)
          .onClick(() => {
            this.onSave(this.name, this.phone, this.address);
            this.controller.close();
          });
      }.width('100%');
    }.width('85%').padding(20).backgroundColor(Color.White).borderRadius(12);
  }
}

@Entry
@Component
struct AddressManage {
  @State addressList: AddressItem[] = [
    { id: 1, name: "张三", phone: "138****8888", address: "吉林省长春市南关区XX小区1号楼", isDefault: true },
    { id: 2, name: "李四", phone: "139****9999", address: "吉林省长春市朝阳区XX大厦B座", isDefault: false }
  ];
  private addDialogController: CustomDialogController | null = null;

  private delAddress(id: number): void {
    try {
      AlertDialog.show({
        title: "提示",
        message: "确定删除该地址吗？",
        primaryButton: { value: "取消", action: () => {} },
        secondaryButton: {
          value: "删除", fontColor: Color.Red,
          action: () => {
            const index = this.addressList.findIndex((item: AddressItem) => item.id === id);
            if (index === -1) return;
            this.addressList.splice(index, 1);
          }
        }
      });
    } catch (e) {}
  }

  private openAddDialog(): void {
    try {
      this.addDialogController = new CustomDialogController({
        builder: AddAddressDialog({
          onSave: (name: string, phone: string, address: string) => {
            if (name.trim() === '' || phone.trim() === '' || address.trim() === '') return;
            const newAddress: AddressItem = {
              id: Date.now(),
              name: name,
              phone: phone,
              address: address,
              isDefault: this.addressList.length === 0
            };
            this.addressList.push(newAddress);
          }
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center
      });
      this.addDialogController.open();
    } catch (e) {}
  }

  build() {
    Column() {
      Row() {
        Text("←").fontSize(20).onClick(() => { try { router.back(); } catch (e) {} });
        Text("地址管理").fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center);
        Text("新增").fontSize(16).fontColor('#2F80ED').onClick(() => { this.openAddDialog(); });
      }.width('100%').height(56).padding({ left: 15, right: 15 }).backgroundColor(Color.White);

      List({ space: 12 }) {
        ForEach(this.addressList, (item: AddressItem) => {
          ListItem() {
            Column() {
              Row() {
                Text(item.name).fontSize(16).fontWeight(FontWeight.Medium);
                Text(item.phone).fontSize(14).opacity(0.6).margin({ left: 15 });
                if (item.isDefault) {
                  Text("默认").fontSize(12).padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .backgroundColor('#E3F2FD').fontColor('#1976D2').borderRadius(4).margin({ left: 10 });
                }
                Blank();
                Text("删除").fontSize(14).fontColor(Color.Red).onClick(() => { this.delAddress(item.id); });
              }.width('100%');
              Text(item.address).fontSize(14).opacity(0.7).width('100%').margin({ top: 6 });
            }
            .width('95%').padding(15).backgroundColor(Color.White).borderRadius(10);
          }
        }, (item: AddressItem) => item.id.toString())
      }
      .width('100%')
      .height('100%')
      .layoutWeight(1)
      .padding({ top: 15 });
    }.width('100%').height('100%').backgroundColor('#F5F7FA');
  }
}