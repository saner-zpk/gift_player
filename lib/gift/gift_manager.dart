import 'package:flutter/material.dart';
import 'gift_model.dart';
import 'gift_animation_pool.dart';

/// 礼物播放管理器
/// 负责维护礼物队列、插队逻辑以及动画控制器的状态
class GiftManager extends ChangeNotifier {
  // 内部状态
  final List<QueuedGift> _queue = [];
  QueuedGift? _currentGift;
  late AnimationController _controller;
  
  // 依赖
  final AnimationControllerPool _pool = AnimationControllerPool();

  // Getters
  QueuedGift? get currentGift => _currentGift;
  AnimationController get controller => _controller;

  // ================= 状态管理 =================

  /// 初始化管理器
  /// [vsync] 提供垂直同步信号，通常传入页面的 TickerProvider
  void init(TickerProvider vsync) {
    // 初始化一个默认时长的控制器，实际时长会在播放时动态调整
    // 使用对象池获取控制器，避免频繁创建销毁带来的性能开销
    _controller = _pool.acquireController(vsync, duration: const Duration(seconds: 1));
    
    // 监听动画完成状态
    _controller.addStatusListener(_onAnimationStatus);
  }

  /// 动画状态回调
  /// 当动画播放完成时，自动播放队列中的下一个礼物
  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _controller.reset();
      _playNext();
    }
  }

  // ================= 核心业务逻辑 =================

  /// 发送礼物接口
  /// [gift] 礼物数据模型
  /// [onSendCallback] 可选回调，例如用于更新聊天列表的 UI 消息
  void sendGift(GiftModel gift, {VoidCallback? onSendCallback}) {
    // 将礼物模型包装为带状态的队列对象
    final queuedGift = QueuedGift(gift);

    // 触发外部业务逻辑（如发消息、扣费等）
    onSendCallback?.call();

    if (!gift.isInterrupt) {
      _handleQueueMode(queuedGift);
    } else {
      _handleInterruptMode(queuedGift);
    }
  }

  /// 逻辑分支1：排队模式 (Queue Mode)
  /// 普通礼物加入队尾，依次播放
  void _handleQueueMode(QueuedGift gift) {
    _queue.add(gift);
    // 若当前无播放任务，立即启动
    if (_currentGift == null) {
      _playNext();
    }
  }

  /// 逻辑分支2：插队模式 (Interrupt Mode)
  /// 高级礼物（如火箭）直接打断当前播放，优先展示
  void _handleInterruptMode(QueuedGift gift) {
    if (_currentGift != null) {
      // 关键逻辑：保存被中断礼物的当前进度 (0.0~1.0)
      _currentGift!.resumeFrom = _controller.value;
      // 将其放回队列最前端，等待优先恢复
      _queue.insert(0, _currentGift!);
    }
    
    // 立即切换为新礼物
    _currentGift = gift;
    
    // 动态调整动画时长 (Fix: 之前漏了这一步导致插队播放速度不正确)
    final model = gift.model;
    final durationMs = (model.frameCount * 1000 / model.fps).round();
    _controller.duration = Duration(milliseconds: durationMs);
    
    notifyListeners(); // 驱动 UI 更新

    // 重置动画并立即播放
    _controller.stop();
    _controller.reset();
    _controller.forward();
  }

  /// 播放队列调度器
  /// 负责从队列中取出下一个礼物并开始播放
  void _playNext() {
    if (_queue.isEmpty) {
      _currentGift = null;
      notifyListeners(); // 队列清空，通知 UI 隐藏 Overlay
      return;
    }

    // 取出队首
    _currentGift = _queue.removeAt(0);
    
    // 动态调整动画时长
    final model = _currentGift!.model;
    final durationMs = (model.frameCount * 1000 / model.fps).round();
    _controller.duration = Duration(milliseconds: durationMs);

    notifyListeners(); // 通知 UI 显示新礼物
    
    // 断点续播：如果是新礼物 resumeFrom 为 0，若是插队恢复则从断点开始
    _controller.forward(from: _currentGift!.resumeFrom);
  }

  // ================= 资源管理 =================

  /// 预加载图片资源到内存
  /// 建议在页面初始化后并在后台线程或空闲时调用
  /// [gifts] 需要预加载的礼物列表
  void precacheImages(BuildContext context, List<GiftModel> gifts) {
    for (var gift in gifts) {
      if (gift.sourceType == GiftSourceType.local) {
        for (int i = 0; i < gift.frameCount; i++) {
          // 仅预加载本地资源，网络资源通常由 CachedNetworkImage 自动管理缓存
          final suffix = i.toString().padLeft(gift.framePadding, '0');
          final path = '${gift.resourcePath}$suffix.${gift.fileExt}';
          precacheImage(AssetImage(path), context);
        }
      }
    }
  }

  @override
  void dispose() {
    _pool.releaseController(_controller);
    super.dispose();
  }
}
