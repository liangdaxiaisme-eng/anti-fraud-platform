import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';
import picker from '@ohos.file.picker';
import { API_BASE_URL } from '../common/Config';

interface CategoryItem {
  id: number;
  name: string;
  icon: string;
  sortOrder: number;
}

interface CategoryForm {
  name: string;
  icon: string;
  sortOrder: number;
}

@Entry
@Component
struct AdminCategoryListPage {
  @State list: CategoryItem[] = []
  @State isLoading: boolean = true
  @State showDialog: boolean = false
  @State isEditing: boolean = false
  @State isUploading: boolean = false
  @State editId: number = 0
  @State formName: string = ''
  @State formIcon: string = ''
  @State formSortOrder: number = 0
  @State token: string = ''

  async aboutToAppear() {
    await this.loadToken()
    this.loadData()
  }

  async loadToken() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      this.token = await prefs.get('token', '') as string
      console.info('token获取结果: ' + (this.token ? '长度=' + this.token.length : '空'))
    } catch (e) {
      console.error('loadToken异常: ' + JSON.stringify(e))
    }
  }

  async loadData() {
    this.isLoading = true
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/admin/category/list',
        { method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + this.token } }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.list = result['data'] as CategoryItem[];
        } else {
          this.showToast('加载失败: ' + (result['message'] as string))
        }
      } else {
        this.showToast('请求失败，状态码: ' + response.responseCode)
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('数据加载异常')
    } finally {
      this.isLoading = false
    }
  }

  resetForm() {
    this.isEditing = false
    this.editId = 0
    this.formName = ''
    this.formIcon = ''
    this.formSortOrder = 0
  }

  openCreate() {
    this.resetForm()
    this.showDialog = true
  }

  openEdit(item: CategoryItem) {
    this.isEditing = true
    this.editId = item.id
    this.formName = item.name
    this.formIcon = item.icon || ''
    this.formSortOrder = item.sortOrder || 0
    this.showDialog = true
  }

  async selectAndUploadIcon() {
    try {
      let photoPicker = new picker.PhotoViewPicker()
      let result = await photoPicker.select({ maxSelectNumber: 1 })

      if (result && result.photoUris && result.photoUris.length > 0) {
        let uri = result.photoUris[0]
        this.isUploading = true
        this.showMsg('正在上传...')

        let httpRequest = http.createHttp()
        let uploadUrl = API_BASE_URL + '/upload/image'

        let uploadOptions: http.HttpRequestOptions = {
          method: http.RequestMethod.POST,
          header: { 'Authorization': 'Bearer ' + this.token },
          multiFormDataList: [
            {
              name: 'file',
              data: uri,
              contentType: 'image/jpeg'
            }
          ],
          connectTimeout: 30000,
          readTimeout: 30000
        }

        let response = await httpRequest.request(uploadUrl, uploadOptions)

        if (response.responseCode === 200) {
          let res = JSON.parse(response.result as string) as Record<string, Object>;
          if (res['code'] as number === 200) {
            this.formIcon = res['data'] as string
            this.showMsg('上传成功')
          } else {
            this.showMsg('上传失败: ' + (res['message'] as string))
          }
        } else {
          this.showMsg('上传请求失败')
        }
        httpRequest.destroy()
      }
    } catch (err) {
      this.showMsg('选择图片失败')
    } finally {
      this.isUploading = false
    }
  }

  async saveCategory() {
    if (!this.formName.trim()) {
      this.showToast('分类名称不能为空')
      return
    }

    try {
      let body: CategoryForm = {
        name: this.formName,
        icon: this.formIcon,
        sortOrder: this.formSortOrder
      }

      let httpRequest = http.createHttp()
      let url = this.isEditing
        ? API_BASE_URL + '/admin/category/' + this.editId
        : API_BASE_URL + '/admin/category'
      let method = this.isEditing ? http.RequestMethod.PUT : http.RequestMethod.POST

      let response = await httpRequest.request(url, {
        method: method,
        header: { 'Authorization': 'Bearer ' + this.token, 'Content-Type': 'application/json' },
        extraData: JSON.stringify(body)
      })

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast(this.isEditing ? '更新成功' : '新增成功')
          this.showDialog = false
          this.loadData()
        } else {
          this.showToast(result['message'] as string)
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('操作失败')
    }
  }

  async deleteCategory(id: number) {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/admin/category/' + id,
        {
          method: http.RequestMethod.DELETE,
          header: { 'Authorization': 'Bearer ' + this.token }
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast('删除成功')
          this.loadData()
        } else {
          this.showToast(result['message'] as string)
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('删除失败')
    }
  }

  showToast(message: string): void {
    try { promptAction.showToast({ message: message, duration: 2000, bottom: 100 }) } catch (e) {}
  }

  showMsg(message: string): void {
    try { promptAction.showToast({ message: message, duration: 3000, bottom: 100 }) } catch (e) {}
  }

  build() {
    Column() {
      // 状态栏占位
      Row().width('100%').height(40).backgroundColor('#FFFFFF')

      // 头部导航
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
          Text('分类管理').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
        }
        Text('新增分类')
          .fontSize(14).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
          .backgroundColor('#52C41A').padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(16)
          .onClick(() => this.openCreate())
      }
      .width('100%').height(50).padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween).backgroundColor('#FFFFFF')

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.list.length === 0) {
        Column({ space: 16 }) {
          Text('暂无分类数据').fontSize(15).fontColor('#8C939D')
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.list, (item: CategoryItem) => {
            ListItem() {
              Row({ space: 16 }) {
                Image(item.icon)
                  .width(40).height(40).borderRadius(20)
                  .backgroundColor('#F0F2F5')
                  .alt($r('app.media.logo'))

                Column({ space: 4 }) {
                  Text(item.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
                  Text('排序权重: ' + item.sortOrder).fontSize(12).fontColor('#8C939D')
                }
                .layoutWeight(1).alignItems(HorizontalAlign.Start)

                Row({ space: 16 }) {
                  Text('编辑').fontSize(14).fontColor('#1890FF')
                    .onClick(() => this.openEdit(item))
                  Text('删除').fontSize(14).fontColor('#FF4D4F')
                    .onClick(() => this.deleteCategory(item.id))
                }
              }
              .width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(12)
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
            }
            .padding({ left: 16, right: 16 })
          })
        }
        .padding({ top: 16, bottom: 40 }).layoutWeight(1)
      }

      // 编辑弹窗
      if (this.showDialog) {
        Column() {
          // 状态栏占位
          Row().width('100%').height(40).backgroundColor('#FFFFFF')

          // 弹窗头部
          Row() {
            Text('取消').fontSize(15).fontColor('#8C939D')
              .onClick(() => { this.showDialog = false })
            Text(this.isEditing ? '编辑分类' : '新增分类')
              .fontSize(17).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
            Text('保存').fontSize(15).fontColor('#2F54EB').fontWeight(FontWeight.Medium)
              .onClick(() => this.saveCategory())
          }
          .width('100%').height(50).padding({ left: 20, right: 20 })
          .justifyContent(FlexAlign.SpaceBetween).backgroundColor('#FFFFFF')

          Divider().color('#F0F2F5').strokeWidth(1)

          // 表单内容
          Scroll() {
            Column({ space: 20 }) {
              // 分类名称
              Column({ space: 8 }) {
                Text('分类名称 *').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
                TextInput({ placeholder: '请输入分类名称', text: this.formName })
                  .width('100%').height(44).backgroundColor('#F7F8FA').borderRadius(8).padding({ left: 12 })
                  .onChange((v: string) => this.formName = v)
              }
              .width('100%')

              // 分类图标
              Column({ space: 8 }) {
                Text('分类图标').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')

                // 图标预览
                if (this.formIcon) {
                  Stack({ alignContent: Alignment.TopEnd }) {
                    Image(this.formIcon)
                      .width(80).height(80)
                      .borderRadius(40)
                      .backgroundColor('#F7F8FA')

                    Text('X')
                      .fontSize(12).fontColor('#FFFFFF')
                      .backgroundColor('rgba(0,0,0,0.5)')
                      .width(20).height(20).borderRadius(10)
                      .textAlign(TextAlign.Center)
                      .margin({ top: 2, right: 2 })
                      .onClick(() => { this.formIcon = '' })
                  }
                  .margin({ bottom: 8 })
                }

                // 上传按钮
                Row() {
                  Text(this.isUploading ? '上传中...' : '从相册选择图标')
                    .fontSize(14).fontColor('#2F54EB').fontWeight(FontWeight.Medium)
                }
                .width('100%').height(44)
                .backgroundColor('#F0F5FF')
                .borderRadius(8)
                .justifyContent(FlexAlign.Center)
                .border({ width: 1, color: '#2F54EB', style: BorderStyle.Dashed })
                .onClick(() => {
                  if (!this.isUploading) {
                    this.selectAndUploadIcon()
                  }
                })

                // 手动输入URL
                TextInput({ placeholder: '或手动输入图标URL', text: this.formIcon })
                  .width('100%').height(44)
                  .backgroundColor('#F7F8FA').borderRadius(8).padding({ left: 12 })
                  .margin({ top: 8 })
                  .onChange((v: string) => this.formIcon = v)
              }
              .width('100%')

              // 排序权重
              Column({ space: 8 }) {
                Text('排序权重').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
                Text('数字越小越靠前').fontSize(12).fontColor('#999999')
                TextInput({ placeholder: '0', text: this.formSortOrder.toString() })
                  .width('100%').height(44).backgroundColor('#F7F8FA').borderRadius(8).padding({ left: 12 })
                  .onChange((v: string) => {
                    let num = parseInt(v)
                    this.formSortOrder = isNaN(num) ? 0 : num
                  })
              }
              .width('100%')
            }
            .padding(20)
          }
          .layoutWeight(1).backgroundColor('#FFFFFF')
        }
        .width('100%').height('100%').backgroundColor('#FFFFFF')
        .position({ x: 0, y: 0 })
        .zIndex(100)
      }
    }
    .width('100%').height('100%').backgroundColor('#F7F8FA')
  }
}
