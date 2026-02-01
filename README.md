# Gift Player

A comprehensive Flutter gift interaction library supporting local/network frame sequences, queue management, and interrupt effects.

## Features

- **Queue Management**: Automatically queues gifts sent in sequence.
- **Priority/Interrupt**: Support for high-priority gifts that interrupt the current one (configurable).
- **Format Support**: Supports PNG frame sequences (from `assets` or network URLs).
- **Callback System**: `onStart`, `onEnd`, `onSendCallback` for UI updates.
- **Cache**: Built-in cache for network resources.

## Getting Started

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  gift_player: ^1.0.0
```

## Usage

1. **Initialize Manager**: Create a `GiftManager` and an `AnimationController` (usually in your Page's `initState`).

```dart
class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final GiftManager _giftManager;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _giftManager = GiftManager(controller: _controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    _giftManager.dispose();
    super.dispose();
  }
// ...
```

2. **Add Overlay**: Place the `GiftEffectOverlay` on top of your content using a `Stack`.

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Stack(
      children: [
        // Your main content (Chat list, etc.)
        _buildMessageList(),
        
        // Gift Effect Layer
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final current = _giftManager.currentGift;
            if (current == null) return const SizedBox.shrink();
            return GiftEffectOverlay(
              controller: _controller,
              currentGift: current,
            );
          },
        ),
      ],
    ),
  );
}
```

3. **Send Gifts**: Trigger gifts using `sendGift`.

```dart
// Define a gift model
final gift = GiftModel(
  name: "Rocket",
  frames: 120, // Number of frames
  duration: 4000, // Duration in ms
  source: GiftSource.asset, // or .network
  pathPattern: "assets/gift/rocket_%05d.png", // Path pattern with placeholder
);

// Send it
_giftManager.sendGift(gift, onSendCallback: () {
  print("Gift added to queue!");
});
```

## Example

For a complete example, check the `example` folder in the repository.

## License

MIT
