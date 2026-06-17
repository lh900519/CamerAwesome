# ios-photo-exif-preservation Specification

## Purpose
TBD - created by archiving change preserve-ios-photo-exif. Update Purpose after archive.
## Requirements
### Requirement: Preserve original iOS capture metadata
iOS 拍照管线 SHALL 在 CamerAwesome 处理拍摄图片后，将相机提供的 metadata 保留在已保存的 JPEG 文件中。

#### Scenario: Saved photo keeps camera EXIF fields
- **WHEN** iOS 拍照产生的原始 metadata 包含曝光时间、ISO、镜头型号、焦距或光圈等 EXIF 字段
- **THEN** 保存到请求输出路径的 JPEG MUST 包含这些原始字段，除非 CamerAwesome 有意覆盖同一个字段

#### Scenario: Saved photo keeps non-EXIF metadata dictionaries
- **WHEN** iOS 拍照产生原始 TIFF、GPS 或其他 ImageIO metadata 字典
- **THEN** 保存到请求输出路径的 JPEG MUST 保留这些字典中的无关 key

### Requirement: Preserve CamerAwesome image processing behavior
iOS 拍照管线 SHALL 在保留原始 metadata 的同时，保留现有方向、镜像、裁剪、输出路径和回调行为。

#### Scenario: Processed image metadata is written after image transformation
- **WHEN** CamerAwesome 在保存 iOS 照片前应用方向、前置摄像头镜像或宽高比裁剪
- **THEN** 保存的 JPEG MUST 同时包含处理后的图片像素和合并后的 metadata

#### Scenario: Public API remains unchanged
- **WHEN** 应用使用现有 CamerAwesome API 在 iOS 上拍照
- **THEN** 应用 MUST NOT 为了保留原始 metadata 而传入额外参数

### Requirement: Merge plugin metadata with original metadata
iOS 拍照管线 SHALL 将 CamerAwesome 生成的 metadata 合并到原始 metadata 中，且不替换无关的原始字段。

#### Scenario: Plugin metadata overrides matching fields
- **WHEN** CamerAwesome 写入的 metadata 字段也存在于原始拍摄 metadata 中
- **THEN** 保存的 JPEG 中该字段 MUST 使用 CamerAwesome 生成的值

#### Scenario: Optional GPS remains controlled by saveGPSLocation
- **WHEN** `saveGPSLocation` 已启用且位置 metadata 可用
- **THEN** 保存的 JPEG MUST 包含 CamerAwesome GPS metadata，同时保留无关的原始 GPS 字段

#### Scenario: Initial GPS preference is applied during iOS setup
- **WHEN** 应用通过 `SaveConfig.photo` 传入 `ExifPreferences(saveGPSLocation: true)` 并初始化 iOS camera
- **THEN** native preview MUST 在首次拍照前启用 GPS 写入偏好，且不要求用户额外点击位置按钮

#### Scenario: GPS metadata uses active location controller
- **WHEN** iOS 定位授权已通过且 preview 的定位控制器已有最新 location
- **THEN** 拍照保存 JPEG 时 MUST 使用该 location 写入 CamerAwesome GPS metadata

#### Scenario: GPS is not added when disabled
- **WHEN** `saveGPSLocation` 已禁用
- **THEN** 保存的 JPEG MUST NOT 仅因为 EXIF 保留逻辑而新增 CamerAwesome GPS 位置字段

