import 'package:flutter/material.dart';

enum GiftSourceType {
  /// 本地资源 assets
  local,
  /// 网络资源 url
  network,
}

/// 礼物基础数据模型
class GiftModel {
  /// 礼物名称
  final String name;
  /// 礼物特效颜色滤镜(仅演示用)
  final Color? color;
  /// 礼物图标
  final IconData icon;
  /// 是否为插队礼物
  /// true: 立即播放，暂停当前礼物
  /// false: 加入队列尾部，等待播放
  final bool isInterrupt;
  
  /// 资源类型
  final GiftSourceType sourceType;
  
  /// 资源路径
  /// local: 'assets/gift/demo_'
  /// network: 'https://example.com/gift/frame_'
  /// 会自动在末尾追加 00000.png 格式的后缀
  final String resourcePath;
  
  /// 序列帧总数
  final int frameCount;
  
  /// 播放帧率
  final int fps;

  /// 文件扩展名 (默认 .png)
  final String fileExt;

  /// 序列帧数字位数补零长度 (默认 5，即 00000)
  final int framePadding;

  GiftModel({
    required this.name,
    this.color,
    required this.icon,
    this.isInterrupt = false,
    this.sourceType = GiftSourceType.local,
    // 默认配置，实际应从后端获取
    this.resourcePath = 'assets/gift/kling_20260126_图生视频_主体轮船放大缩小_有_4622_0_',
    this.frameCount = 121,
    this.fps = 24,
    this.fileExt = 'png',
    this.framePadding = 5,
  });
}

/// 队列中的礼物包装类
/// 用于记录播放状态
class QueuedGift {
  final GiftModel model;
  
  /// 断点续播进度 (0.0 到 1.0)
  /// 当礼物被插队暂停时，记录当前播放进度
  double resumeFrom; 

  QueuedGift(this.model, {this.resumeFrom = 0.0});
}
