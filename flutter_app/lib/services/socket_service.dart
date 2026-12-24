import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';

/// Manages Socket.IO WebSocket connections to the Node.js backend
/// for both 1-on-1 Metered Chat and One-to-Many Live Room Chat.
class SocketService {
  io.Socket? _socket;

  bool get isConnected => _socket?.connected ?? false;

  void connect() {
    if (AppConfig.demoMode) return;
    if (_socket != null && _socket!.connected) return;

    _socket = io.io(
      AppConfig.backendBaseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .build(),
    );
    _socket!.connect();
  }

  void joinChat({
    required String sessionId,
    required String userId,
    required String astrologerId,
    required double ratePerMin,
    required double walletBalance,
    required bool isFreeTrial,
  }) {
    _socket?.emit('join_chat', {
      'sessionId': sessionId,
      'userId': userId,
      'astrologerId': astrologerId,
      'ratePerMin': ratePerMin,
      'walletBalance': walletBalance,
      'isFreeTrial': isFreeTrial,
    });
  }

  void sendChatMessage({
    required String sessionId,
    required String senderName,
    required String text,
  }) {
    _socket?.emit('send_chat_message', {
      'sessionId': sessionId,
      'senderRole': 'user',
      'senderName': senderName,
      'text': text,
    });
  }

  void endChat(String sessionId) {
    _socket?.emit('end_chat', {'sessionId': sessionId});
  }

  void onReceiveChatMessage(void Function(Map<String, dynamic>) handler) {
    _socket?.on('receive_chat_message', (data) {
      if (data is Map) handler(Map<String, dynamic>.from(data));
    });
  }

  void onTimerTick(void Function(Map<String, dynamic>) handler) {
    _socket?.on('timer_tick', (data) {
      if (data is Map) handler(Map<String, dynamic>.from(data));
    });
  }

  void onSessionEnded(void Function(Map<String, dynamic>) handler) {
    _socket?.on('session_ended', (data) {
      if (data is Map) handler(Map<String, dynamic>.from(data));
    });
  }

  // --- Live Room Events ---
  void joinLiveRoom(String roomId, String viewerName) {
    _socket?.emit('join_live_room', {'roomId': roomId, 'viewerName': viewerName});
  }

  void leaveLiveRoom(String roomId) {
    _socket?.emit('leave_live_room', {'roomId': roomId});
  }

  void sendLiveComment(String roomId, String senderName, String text) {
    _socket?.emit('send_live_comment', {
      'roomId': roomId,
      'senderName': senderName,
      'text': text,
    });
  }

  void sendLiveGift({
    required String roomId,
    required String senderName,
    required String giftName,
    required String giftEmoji,
    required double priceInr,
  }) {
    _socket?.emit('send_live_gift', {
      'roomId': roomId,
      'senderName': senderName,
      'giftName': giftName,
      'giftEmoji': giftEmoji,
      'priceInr': priceInr,
    });
  }

  void onLiveComment(void Function(Map<String, dynamic>) handler) {
    _socket?.on('live_comment', (data) {
      if (data is Map) handler(Map<String, dynamic>.from(data));
    });
  }

  void onLiveGift(void Function(Map<String, dynamic>) handler) {
    _socket?.on('live_gift_received', (data) {
      if (data is Map) handler(Map<String, dynamic>.from(data));
    });
  }

  void onLiveViewerCount(void Function(int) handler) {
    _socket?.on('live_viewer_count', (data) {
      if (data is Map && data['count'] is int) {
        handler(data['count'] as int);
      }
    });
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
  }
}
