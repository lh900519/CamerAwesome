## Why

iOS 拍照当前会在方向和宽高比处理后重新生成 JPEG 数据，然后只写入插件生成的 EXIF 字段。这会导致相机原始 metadata 丢失，例如镜头、曝光、ISO、焦距，以及调用方期望保留在已保存图片中的其他 EXIF/TIFF/GPS 字段。

## What Changes

- iOS 保存拍摄照片时，保留来自 `AVCapturePhotoOutput` 的原始 metadata。
- 合并插件管理的 metadata，例如创建时间、方向/镜像信息和可选 GPS 数据，同时不丢弃相机提供的 EXIF 信息。
- 修复 iOS 初始 `ExifPreferences(saveGPSLocation: true)` 未应用到 native preview 的问题，确保不依赖用户再次点击位置按钮。
- iOS 拍照写入 GPS 时复用 preview 持有的定位控制器和最新 location，避免临时创建 `CLLocationManager` 后立即取不到定位。
- 保持现有拍摄 API 和输出路径行为不变。
- 本次变更不新增公开 Dart API。

## Capabilities

### New Capabilities
- `ios-photo-exif-preservation`: iOS 保存的拍摄文件在应用 CamerAwesome 的方向、裁剪、镜像和可选 GPS 行为后，仍保留相机原始 metadata。

### Modified Capabilities

## Impact

- 影响 iOS 原生拍照代码，主要是 `ios/camerawesome/Sources/camerawesome/Controllers/Picture/CameraPictureController.m`。
- 影响 iOS preview 初始化和拍照链路，包括 `CamerawesomePlugin.m`、`SingleCameraPreview.m`、`MultiCameraPreview.m` 和 `LocationController.m`。
- 如果需要集中处理 metadata 合并，可能影响 `ExifContainer` 和 `NSData+Exif` 等 EXIF 辅助代码。
- 需要针对 iOS 验证已保存 JPEG 的 metadata 在拍照处理流程后仍然存在。
- 预计不涉及 Dart API、platform channel、依赖、Android 或 web 变更。
