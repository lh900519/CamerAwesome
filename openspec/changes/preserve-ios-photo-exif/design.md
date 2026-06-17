## Context

iOS 图片控制器从 `AVCapturePhotoOutput` 接收 JPEG 数据，通过 `UIImage` 应用方向、镜像和宽高比裁剪，然后用 `UIImageJPEGRepresentation` 序列化成新的 JPEG。最后一步会用一个较小的 `ExifContainer` 调用 `addExif:`，只把插件生成的 metadata 写入新图片。

由于图片被重新编码，相机管线生成的 metadata 不会自动保留下来。实现需要保留拍摄照片中的 metadata，同时仍允许 CamerAwesome 更新自己管理的字段，例如日期和可选 GPS metadata。

## Goals / Non-Goals

**Goals:**
- iOS 拍照处理后保存的 JPEG 文件中保留相机原始 metadata。
- 保持当前方向、镜像、宽高比裁剪、文件路径和回调行为不变。
- 允许插件生成的 metadata 覆盖或新增指定字段，但不替换无关的原始 EXIF/TIFF/GPS 数据。
- 尽量将变更限制在 iOS 原生拍照和 metadata 辅助代码内。

**Non-Goals:**
- 不新增用于选择 metadata 字段的 Dart API。
- 不改变 Android、web 或预览行为。
- 不处理非 JPEG 容器格式的保留问题。
- 不承诺保留 iOS 本身没有暴露给本次拍摄流程的 metadata。

## Decisions

1. 在重建 JPEG 数据前获取原始 metadata。

   使用原生拍摄结果中可用的 metadata，例如现代 delegate 路径上的 `AVCapturePhoto.metadata`，或在现有 sample-buffer 路径上通过 ImageIO 从原始 JPEG 数据读取 metadata。这样 metadata 的来源更接近相机输出，而不是依赖经过 `UIImage` 转换后仍幸存的 metadata。

   考虑过的替代方案：直接写入原始 JPEG 字节。这可以保留 metadata，但会绕过现有方向、镜像和裁剪行为，因此不合适。

2. 写入最终 JPEG 前深度合并 metadata 字典。

   以原始 metadata 字典为基础，递归合并来自 `ExifContainer` 的插件生成 metadata。`kCGImagePropertyExifDictionary`、`kCGImagePropertyTIFFDictionary` 和 `kCGImagePropertyGPSDictionary` 等嵌套字典必须保留无关 key，同时允许插件明确写入的值优先。

   考虑过的替代方案：继续只用 `ExifContainer` 调用现有 `addExif:` 方法。这就是当前行为，会过度替换 metadata 字典。

3. 在最终图片处理完成后通过 ImageIO 写入 metadata。

   继续生成处理后的 JPEG 图片数据，然后使用 `CGImageSource` 和 `CGImageDestinationAddImageFromSource` 搭配合并后的 metadata 写入。这样可以保留当前图片转换流程，并在最终序列化边界恢复 metadata。

   考虑过的替代方案：在创建 `UIImage` 前附加 metadata。这个方案较脆弱，因为后续 `UIImageJPEGRepresentation` 仍可能再次丢弃 metadata。

4. 保持 metadata 合并逻辑可复用。

   在 `NSData+Exif` 附近增加或更新 helper 方法，或增加一个小的 Objective-C 工具，避免 controller 自己承担字典合并细节。controller 应只负责收集原始 metadata 和插件 metadata，然后交给 helper 处理。

5. iOS setup 阶段必须应用初始 EXIF 偏好。

   `SaveConfig.photo(exifPreferences: ExifPreferences(saveGPSLocation: true))` 会在初始化时通过 Pigeon 传到 `setupCameraSensors`。iOS native preview 创建完成后必须立即调用 `setExifPreferencesGPSLocation`，把初始 `saveGPSLocation` 写入 `SingleCameraPreview` 或 `MultiCameraPreview` 的 `_saveGPSLocation`，否则只有后续显式调用 `setExifPreferences` 或点击位置按钮才会生效。

   考虑过的替代方案：只依赖 Dart 侧 `PhotoCameraState.shouldSaveGpsLocation`。这无法覆盖用户只在 `SaveConfig.photo` 中声明初始偏好的常见用法，因此不合适。

6. iOS GPS 写入复用 preview 的定位控制器。

   授权通过后由 `LocationController` 启动定位更新，拍照时将 `_locationController.locationManager.location` 传给 `CameraPictureController`。`CameraPictureController` 只使用传入的 location 写 GPS EXIF，不再临时创建新的 `CLLocationManager` 后立即读取位置。

   考虑过的替代方案：在拍照控制器内部新建 `CLLocationManager`。这通常还没有定位缓存，容易导致 `saveGPSLocation: true` 但 GPS EXIF 为空。

## Risks / Trade-offs

- 原始 metadata 可能包含处理前图片的方向或尺寸信息 -> 更新或校验 CamerAwesome 已经控制的方向相关字段，避免消费者拿到互相矛盾的方向 metadata。
- iOS delegate API 会随系统版本不同而不同 -> 实现完成前需要覆盖现有 deprecated sample-buffer 方法，以及项目中存在的任何现代拍摄路径。
- 部分 metadata key 可能不适合原样写回 -> 依赖 ImageIO finalization 结果，并避免仅因为可选 metadata 无法写入就让一次成功拍照失败。
- iOS 定位授权刚通过后可能还没有第一条 location -> setup 阶段启动定位更新，并建议真机验证时在授权后等待短暂时间再拍照。
- 真实 EXIF 的测试可能依赖设备 -> 为字典合并增加聚焦的 unit/helper 覆盖，并对 iOS 拍照输出做手动或集成验证。
