import 'package:flutter/material.dart';

/// 动画控制器复用池 (单例)
/// 优化点：避免频繁创建/销毁 AnimationController 带来的性能开销
class AnimationControllerPool {
  static final AnimationControllerPool _instance = AnimationControllerPool._internal();
  factory AnimationControllerPool() => _instance;
  AnimationControllerPool._internal();

  // 空闲控制器队列
  final List<AnimationController> _idleControllers = [];

  /// 获取控制器
  /// [vsync] 必须传入当前上下文的 TickerProvider
  /// [duration] 动画时长
  AnimationController acquireController(TickerProvider vsync, {required Duration duration}) {
    if (_idleControllers.isNotEmpty) {
      final controller = _idleControllers.removeLast();
      
      // 关键：重新绑定 TickerProvider，因为旧的 context 可能已销毁
      controller.resync(vsync);
      controller.duration = duration;
      return controller;
    }
    
    // 无空闲时创建新控制器
    return AnimationController(vsync: vsync, duration: duration);
  }

  /// 回收控制器（重置状态后放回池）
  void releaseController(AnimationController controller) {
    controller.stop();
    controller.reset();
    
    // 简单限流防止内存泄漏，保留最多 5 个备用即可
    if (_idleControllers.length < 5)  {
      _idleControllers.add(controller);
    } else {
      controller.dispose();
    }
  }

  /// 清空池（通常在 App 退出或模块释放时调用）
  void clear() {
    for (var controller in _idleControllers) {
      controller.dispose();
    }
    _idleControllers.clear();
  }
}
