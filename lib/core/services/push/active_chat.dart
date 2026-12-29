/// The order whose chat is on screen, if any. Its new messages show up in
/// the chat itself, so they need no notification, and a tapped one has
/// nothing new to open.
class ActiveChat {
  int? _orderId;

  bool isShowing(int orderId) => _orderId == orderId;

  void show(int orderId) => _orderId = orderId;

  /// Does nothing when another chat has taken over meanwhile.
  void hide(int orderId) {
    if (_orderId == orderId) _orderId = null;
  }
}
