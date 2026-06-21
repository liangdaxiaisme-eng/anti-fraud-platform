import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import { API_BASE_URL } from '../common/Config';

interface Category {
  id: number;
  name: string;
}

interface ContentBody {
  title: string;
  summary: string;
  content: string;
  coverImage: string;
  categoryId: number;
  contentType: number;
  professionTags: string;
}

@Entry
@Component
struct AdminContentEditPage {
  @State title: string = ''
  @State summary: string = ''
  @State content: string = ''
  @State coverImage: string = ''
  @State contentType: number = 0
  @State professionTags: string = ''
  @State categoryId: number = 0
  @State categories: Category[] = []
  @State isLoading: boolean = false
  @State isUploading: boolean = false
  @State isEditing: boolean = false
  private editId: number = 0

  aboutToAppear() {
    let params = router.getParams() as Record<string, Object>;
    if (params && params['id']) {
      this.editId = params['id'] as number;
      this.isEditing = true;
      this.loadContent()
    }
    this.loadCategories()
  }

  async loadContent() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/content/detail/' + this.editId,
        { method: http.RequestMethod.GET, connectTimeout: 5000 } as http.HttpRequestOptions
      )
      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.title = data['title'] as string || ''
          this.summary = data['summary'] as string || ''
          this.content = data['content'] as string || ''
          this.coverImage = data['coverImage'] as string || ''
          this.contentType = data['contentType'] as number || 0
          this.professionTags = data['professionTags'] as string || ''
          this.categoryId = data['categoryId'] as number || 0
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showMsg('加载失败')
    }
  }

  async loadCategories() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/content/category/list',
        { method: http.RequestMethod.GET, connectTimeout: 5000 } as http.HttpRequestOptions
      )
      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.categories = result['data'] as Category[];
          if (this.categories.length > 0 && this.categoryId === 0) {
            this.categoryId = this.categories[0].id
          }
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showMsg('加载分类失败')
    }
  }

  async selectAndUploadImage() {
    try {
      let photoPicker = new picker.PhotoViewPicker()
      let result = await photoPicker.select({ maxSelectNumber: 1 })

      if (result && result.photoUris && result.photoUris.length > 0) {
        let uri = result.photoUris[0]
        this.isUploading = true
        this.showMsg('正在上传...')

        let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
        let token = await prefs.get('token', '') as string

        let httpRequest = http.createHttp()
        let uploadUrl = API_BASE_URL + '/upload/image'

        let uploadOptions: http.HttpRequestOptions = {
          method: http.RequestMethod.POST,
          header: {
            'Authorization': 'Bearer ' + token
          },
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
            this.coverImage = res['data'] as string
            this.showMsg('上传成功')
          } else {
            this.showMsg('上传失败: ' + (res['message'] as string))
          }
        } else {
          this.showMsg('上传请求失败，状态码: ' + response.responseCode)
        }
        httpRequest.destroy()
      }
    } catch (err) {
      this.showMsg('选择图片失败')
    } finally {
      this.isUploading = false
    }
  }

  async save() {
    if (!this.title || !this.content) {
      this.showMsg('标题和正文不能为空')
      return
    }
    this.isLoading = true
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string

      let body: ContentBody = {
        title: this.title,
        summary: this.summary,
        content: this.content,
        coverImage: this.coverImage,
        categoryId: this.categoryId,
        contentType: this.contentType,
        professionTags: this.professionTags
      }

      let httpRequest = http.createHttp()
      let url = this.isEditing
        ? API_BASE_URL + '/admin/content/' + this.editId
        : API_BASE_URL + '/admin/content/publish'
      let method = this.isEditing ? http.RequestMethod.PUT : http.RequestMethod.POST

      let options: http.HttpRequestOptions = {
        method: method,
        header: { 'Authorization': 'Bearer ' + token, 'Content-Type': 'application/json' } as Record<string, string>,
        extraData: JSON.stringify(body),
        connectTimeout: 5000
      }

      let response = await httpRequest.request(url, options)

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showMsg(this.isEditing ? '更新成功' : '发布成功')
          router.back()
        } else {
          this.showMsg('发布失败: ' + (result['message'] as string))
        }
      } else {
        this.showMsg('请求失败，状态码: ' + response.responseCode)
      }
      httpRequest.destroy()
    } catch (err) {
      this.showMsg('保存失败')
    } finally {
      this.isLoading = false
    }
  }

  showMsg(message: string): void {
    try {
      promptAction.showToast({ message: message, duration: 3000, bottom: 100 })
    } catch (e) {}
  }

  @Builder FormLabel(text: string, required: boolean) {
    Row() {
      if (required) {
        Text('*').fontSize(14).fontColor('#FF4D4F').margin({ right: 4 })
      }
      Text(text).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333333')
    }
    .width('100%')
    .margin({ bottom: 8 })
  }

  build() {
    Column() {
      // 状态栏占位
      Row().width('100%').height(40).backgroundColor('#FFFFFF')

      // 头部导航
      Row() {
        Image($r('app.media.back'))
          .width(24).height(24)
          .onClick(() => router.back())

        Text(this.isEditing ? '编辑资讯' : '发布资讯')
          .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
          .margin({ left: 16 })

        Blank()

        Text(this.isLoading ? '保存中...' : '保存')
          .fontSize(15).fontColor(this.isLoading ? '#B0B8C8' : '#2F54EB')
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            if (!this.isLoading) {
              this.save()
            }
          })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      // 分割线
      Divider().color('#F0F2F5').strokeWidth(1)

      // 表单内容
      Scroll() {
        Column() {
          // 标题
          Column() {
            this.FormLabel('资讯标题', true)
            TextInput({ placeholder: '请输入资讯标题', text: this.title })
              .width('100%')
              .height(44)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => this.title = v)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })

          // 分类
          Column() {
            this.FormLabel('所属分类', true)
            Column({ space: 8 }) {
              Row({ space: 6 }) {
                ForEach(this.categories.slice(0, 3), (cat: Category) => {
                  Text(cat.name)
                    .fontSize(12)
                    .fontColor(this.categoryId === cat.id ? '#FFFFFF' : '#666666')
                    .backgroundColor(this.categoryId === cat.id ? '#2F54EB' : '#F0F2F5')
                    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                    .borderRadius(14)
                    .layoutWeight(1)
                    .textAlign(TextAlign.Center)
                    .onClick(() => { this.categoryId = cat.id })
                })
              }
              .width('100%')

              if (this.categories.length > 3) {
                Row({ space: 6 }) {
                  ForEach(this.categories.slice(3, 6), (cat: Category) => {
                    Text(cat.name)
                      .fontSize(12)
                      .fontColor(this.categoryId === cat.id ? '#FFFFFF' : '#666666')
                      .backgroundColor(this.categoryId === cat.id ? '#2F54EB' : '#F0F2F5')
                      .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                      .borderRadius(14)
                      .layoutWeight(1)
                      .textAlign(TextAlign.Center)
                      .onClick(() => { this.categoryId = cat.id })
                  })
                }
                .width('100%')
              }

              if (this.categories.length > 6) {
                Row({ space: 6 }) {
                  ForEach(this.categories.slice(6), (cat: Category) => {
                    Text(cat.name)
                      .fontSize(12)
                      .fontColor(this.categoryId === cat.id ? '#FFFFFF' : '#666666')
                      .backgroundColor(this.categoryId === cat.id ? '#2F54EB' : '#F0F2F5')
                      .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                      .borderRadius(14)
                      .layoutWeight(1)
                      .textAlign(TextAlign.Center)
                      .onClick(() => { this.categoryId = cat.id })
                  })
                }
                .width('100%')
              }
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20 })

          // 内容类型
          Column() {
            this.FormLabel('内容类型', false)
            Row({ space: 12 }) {
              this.TypeButton('案例', 0)
              this.TypeButton('科普', 1)
              this.TypeButton('公告', 2)
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20 })

          // 摘要
          Column() {
            this.FormLabel('内容摘要', false)
            TextArea({ placeholder: '简要描述内容（选填）', text: this.summary })
              .width('100%')
              .height(80)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .onChange((v: string) => this.summary = v)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20 })

          // 职业标签
          Column() {
            this.FormLabel('职业标签', false)
            Text('用逗号分隔，如：学生,教师,财务')
              .fontSize(12).fontColor('#999999')
              .margin({ bottom: 8 })
            TextInput({ placeholder: '学生,教师,财务,公务员...', text: this.professionTags })
              .width('100%')
              .height(44)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => this.professionTags = v)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20 })

          // 封面图
          Column() {
            this.FormLabel('封面图片', false)

            // 图片预览
            if (this.coverImage) {
              Stack({ alignContent: Alignment.TopEnd }) {
                Image(this.coverImage)
                  .width('100%')
                  .height(160)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .backgroundColor('#F7F8FA')

                Text('删除')
                  .fontSize(12)
                  .fontColor('#FFFFFF')
                  .backgroundColor('rgba(0,0,0,0.5)')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .borderRadius(4)
                  .margin({ top: 8, right: 8 })
                  .onClick(() => { this.coverImage = '' })
              }
              .width('100%')
              .margin({ bottom: 8 })
            }

            // 上传按钮
            Row() {
              Text(this.isUploading ? '上传中...' : '从相册选择')
                .fontSize(14)
                .fontColor('#2F54EB')
                .fontWeight(FontWeight.Medium)
            }
            .width('100%')
            .height(44)
            .backgroundColor('#F0F5FF')
            .borderRadius(8)
            .justifyContent(FlexAlign.Center)
            .border({ width: 1, color: '#2F54EB', style: BorderStyle.Dashed })
            .onClick(() => {
              if (!this.isUploading) {
                this.selectAndUploadImage()
              }
            })

            // 手动输入URL
            TextInput({ placeholder: '或手动输入封面图片URL', text: this.coverImage })
              .width('100%')
              .height(44)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .margin({ top: 8 })
              .onChange((v: string) => this.coverImage = v)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20 })

          // 正文
          Column() {
            this.FormLabel('正文内容', true)
            TextArea({ placeholder: '请输入正文内容...', text: this.content })
              .width('100%')
              .height(200)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .onChange((v: string) => this.content = v)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20, bottom: 40 })
        }
      }
      .layoutWeight(1)
      .backgroundColor('#FFFFFF')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }

  @Builder TypeButton(label: string, type: number) {
    Text(label)
      .fontSize(13)
      .fontColor(this.contentType === type ? '#FFFFFF' : '#666666')
      .backgroundColor(this.contentType === type ? '#2F54EB' : '#F0F2F5')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(16)
      .onClick(() => { this.contentType = type })
  }
}
