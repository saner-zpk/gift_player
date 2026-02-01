import 'package:flutter/material.dart';
import 'package:gift_player/gift_player.dart';

/// 聊天页面
/// 包含消息列表、输入框、礼物选择面板以及礼物播放逻辑
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  /// 礼物逻辑管理器
  late GiftManager _giftManager;

  /// 是否显示礼物选择面板
  bool _isGiftPanelVisible = false;

  // Demo gifts
  final List<GiftModel> _availableGifts = [
    // ⚠️ 请确保你的 assets/gift/ 目录下包含对应的图片文件
    // 如果你的文件是 .tif 格式，请修改 fileExt: 'tif' (注意: Flutter 对 TIF 支持有限)
    // 如果文件名序号只有3位 (001.png)，请修改 framePadding: 3
    GiftModel(
      name: 'Normal Ship', 
      color: null, 
      icon: Icons.directions_boat,
      resourcePath: 'assets/gift/kling_20260126_图生视频_主体轮船放大缩小_有_4622_0_',
      frameCount: 121,
      fileExt: 'png', // 修改这里以匹配你的实际文件名后缀
      framePadding: 5,
    ), 
    GiftModel(name: 'Urgent Red', color: Colors.redAccent, icon: Icons.local_fire_department, isInterrupt: true),
    GiftModel(name: 'Cool Blue', color: Colors.blueAccent, icon: Icons.water_drop),
    GiftModel(name: 'Super Gold', color: Colors.amber, icon: Icons.monetization_on, isInterrupt: true),
    GiftModel(name: 'Eco Green', color: Colors.green, icon: Icons.eco),
    GiftModel(name: 'Magic Purple', color: Colors.purple, icon: Icons.auto_awesome),
  ];

  final List<String> _messages = [
    "Hello!",
    "Welcome to the live stream.",
    "Send a gift to show your support!",
  ];

  // MARK: - Lifecycle Methods
  @override
  void initState() {
    super.initState();
    
    // 初始化礼物管理器
    _giftManager = GiftManager();
    _giftManager.init(this);
    
    // 监听状态变化以刷新UI (显示/隐藏 Overlay)
    _giftManager.addListener(_onGiftStateChanged);

    // 资源预加载
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _giftManager.precacheImages(context, _availableGifts);
    });
  }

  void _onGiftStateChanged() {
    setState(() {
      // 触发重绘以更新 Overlay 显示状态
    });
  }

  @override
  void dispose() {
    _giftManager.removeListener(_onGiftStateChanged);
    _giftManager.dispose();
    super.dispose();
  }

  // MARK: - Business Logic (Gift Queue System)

  /// 发送礼物逻辑
  /// [gift] 要发送的礼物模型
  void _sendGift(GiftModel gift) {
    _giftManager.sendGift(gift, onSendCallback: () {
      setState(() {
        _messages.add("🎁 You sent a ${gift.name}!");
      });
    });
  }

  // MARK: - UI Logic

  // MARK: - UI Logic
  
  void _toggleGiftPanel() {
    setState(() {
      _isGiftPanelVisible = !_isGiftPanelVisible;
    });
  }

  Widget _buildGiftPanel() {
    return Container(
      height: 120, // Height for single row
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
             child: const Text(
               'Send a Gift (Tap: Queue, Long Press: Interrupt)',
               style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
             ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _availableGifts.length,
              itemBuilder: (context, index) {
                final gift = _availableGifts[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: InkWell(
                    onTap: () {
                      _sendGift(gift);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Icon(gift.icon, size: 24, color: gift.color ?? Colors.blue),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          gift.name,
                          style: const TextStyle(fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Chat & Gifts'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Stack(
        children: [
          // Layer 1: Chat Interface
          Column(
            children: [
              // Message List Area
              _buildMessageList(),

              // Bottom Input Area
              _buildInputArea(context),
              
              // Conditional Gift Panel
              if (_isGiftPanelVisible) _buildGiftPanel(),
            ],
          ),

          // Layer 2: Gift Animation Overlay
          // Only visible when a gift is currently playing
          if (_giftManager.currentGift != null)
            Positioned.fill(
              child: GiftEffectOverlay(
                controller: _giftManager.controller,
                currentGift: _giftManager.currentGift!,
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the scrollable message list
  Widget _buildMessageList() {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final isGiftMsg = _messages[index].startsWith("🎁");
          return Align(
            alignment: isGiftMsg ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isGiftMsg ? Colors.pink[50] : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: isGiftMsg ? Border.all(color: Colors.pink[100]!) : null,
              ),
              child: Text(
                _messages[index],
                style: TextStyle(
                  color: isGiftMsg ? Colors.pink[800] : Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputArea(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            offset: Offset(0, -1),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              onPressed: () {}, 
              icon: const Icon(Icons.mic, color: Colors.grey),
            ),
            Expanded(
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.centerLeft,
                child: const Text('Say something...', style: TextStyle(color: Colors.grey)),
              ),
            ),
            const SizedBox(width: 8),
            // Gift Button
            InkWell(
              onTap: _toggleGiftPanel,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.pinkAccent, Colors.purpleAccent],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.card_giftcard, color: Colors.white, size: 20),
                    SizedBox(width: 4),
                    Text(
                      "Gift",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
