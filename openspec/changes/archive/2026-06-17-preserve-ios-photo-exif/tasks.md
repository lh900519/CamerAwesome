## 1. Metadata 来源

- [x] 1.1 识别 `CameraPictureController` 使用的所有 iOS 拍照 delegate 路径，并确认原始拍摄 metadata 可从哪里获取。
- [x] 1.2 在任何 `UIImage` 转换或重新编码前，从拍摄照片或原始 JPEG 数据中提取原始 metadata。
- [x] 1.3 当 metadata 不可用或无法读取时，确保提取逻辑可以平稳返回空字典。

## 2. Metadata 合并和写入 Helper

- [x] 2.1 增加可复用 helper，用于递归合并原始 metadata 和 CamerAwesome 生成的 metadata。
- [x] 2.2 确保嵌套的 EXIF、TIFF 和 GPS 字典会保留无关的原始 key，并让插件生成的值覆盖同名 key。
- [x] 2.3 增加或更新 `NSData+Exif` API，通过 ImageIO 将合并后的 metadata 写入处理后的 JPEG 数据。
- [x] 2.4 保留现有错误容忍行为：除非图片数据无法写入，否则 metadata 写入问题不应导致一次成功拍照失败。

## 3. iOS 拍照集成

- [x] 3.1 更新 `CameraPictureController`，在方向、镜像和裁剪处理后，将原始 metadata 与 `ExifContainer` metadata 传入合并/写入 helper。
- [x] 3.2 保持现有输出路径、完成回调、宽高比和前置摄像头镜像行为不变。
- [x] 3.3 保持 `saveGPSLocation` 语义不变：仅在启用且位置数据可用时新增 CamerAwesome GPS metadata。
- [x] 3.4 检查方向相关 metadata 字段，避免保存的 JPEG 包含与处理后图片方向矛盾的值。
- [x] 3.5 在 iOS `setupCameraSensors` 创建 preview 后立即应用初始 `exifPreferences.saveGPSLocation`，确保 `SaveConfig.photo` 中的配置首次拍照即生效。
- [x] 3.6 授权通过后启动 `LocationController` 定位更新，并在拍照时把 preview 持有的最新 location 传入 `CameraPictureController`。

## 4. 验证

- [x] 4.1 为递归 metadata 合并行为增加聚焦的 Objective-C unit/helper 测试，包括嵌套 EXIF/TIFF/GPS 字典。
- [x] 4.2 验证 iOS 拍照输出在保存后仍保留代表性的原始 EXIF 字段，例如 ISO、曝光时间、焦距和镜头 metadata。
- [x] 4.3 分别验证 `saveGPSLocation` 启用和禁用时的 GPS 行为符合预期，包括仅通过 `SaveConfig.photo(exifPreferences: ExifPreferences(saveGPSLocation: true))` 设置初始值的场景。
- [x] 4.4 运行仓库中可用的相关 Flutter/iOS analysis 或测试，并记录任何环境限制。
