import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'gift_model.dart';

/// 礼物特效覆盖层
/// 负责渲染全屏礼物动画以及相关文案特效
class GiftEffectOverlay extends StatelessWidget {
  /// 动画控制器，由 GiftManager 传入
  final AnimationController controller;
  /// 当前播放的礼物数据
  final QueuedGift currentGift;

  const GiftEffectOverlay({
    super.key,
    required this.controller,
    required this.currentGift,
  });

  @override
  Widget build(BuildContext context) {
    final model = currentGift.model;
    
    // IgnorePointer 确保礼物动画层不拦截下层（聊天层）的触摸事件
    return IgnorePointer(
      ignoring: true,
      child: RepaintBoundary( // 性能优化：为频繁重绘的动画层创建独立的绘制边界
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            // 1. 计算当前帧索引
            // 使用 floor() 向下取整，clamp 确保索引不越界
            int currentFrame = (controller.value * model.frameCount).floor();
            if (currentFrame >= model.frameCount) {
              currentFrame = model.frameCount - 1;
            }

            // 2. 构建资源标识 (使用 model 配置的 padding，如 00000.png)
            String suffix = currentFrame.toString().padLeft(model.framePadding, '0');
            String path = '${model.resourcePath}$suffix.${model.fileExt}';

            // 3. 构建基础图片 Widget
            Widget image;
            if (model.sourceType == GiftSourceType.network) {
               image = CachedNetworkImage(
                 imageUrl: path,
                 fit: BoxFit.contain,
                 // 网络图片可能加载失败或较慢，可以提供 placeholder
                 placeholder: (context, url) => const SizedBox.shrink(),
                 errorWidget: (context, url, error) => const SizedBox.shrink(),
                 // 避免闪烁
                 fadeInDuration: Duration.zero,
                 fadeOutDuration: Duration.zero, 
               );
            } else {
               image = Image.asset(
                path,
                gaplessPlayback: true, // 避免帧切换时的闪烁
                fit: BoxFit.contain,   // 保持比例缩放
                errorBuilder: (context, error, stackTrace) {
                   return const Center(child: Text('Image load failed'));
                },
              );
            }

            // 4. (可选) 应用颜色滤镜特效
            // 例如给不同等级的礼物叠加不同的光效
            if (model.color != null) {
              image = ColorFiltered(
                colorFilter: ColorFilter.mode(
                  model.color!.withValues(alpha: 0.5), 
                  BlendMode.srcATop,
                ),
                child: image,
              );
            }

            // 5. 组合最终效果
            return Stack(
              alignment: Alignment.center,
              children: [
                Center(child: image),
                // 示例文案特效
                Positioned(
                  bottom: 50,
                  child: Text(
                    currentGift.model.name,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(blurRadius: 10, color: Colors.black),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
