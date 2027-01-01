// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:flutter/material.dart';
import 'package:senova_front/services/api_service.dart';
import 'package:senova_front/services/auth_service.dart';
import 'package:senova_front/screens/calls/voice_call_screen.dart';
import 'package:senova_front/screens/calls/video_call_screen.dart';

const Color senovaPurple = Color(0xFF5420A8);
const Color senovaDark = Color(0xFF240052);
const Color senovaBackground = Color(0xFFF8F5FC);

class IndividualChatScreen extends StatefulWidget {
  final String conversationId;
  final String userName;
  final String userImage;
  final bool isOnline;
  final bool isVerified;

  const IndividualChatScreen({
    super.key,
    required this.conversationId,
    this.userName = 'Sophia Williams',
    this.userImage = 'https://i.pravatar.cc/300?img=47',
    this.isOnline = true,
    this.isVerified = true,
  });

  @override
  State<IndividualChatScreen> createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];

  WebSocketChannel? _channel;
  StreamSubscription? _socketSubscription;
  Timer? _typingTimer;

  bool _isLoading = true;
  bool _isTyping = false;
  bool _isSocketConnected = false;
  bool _showAttachmentOptions = false;

  String? _errorMessage;
  String? _myProfileId;

  @override
  void initState() {
    super.initState();

    _loadMessages();
    _connectWebSocket();
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _socketSubscription?.cancel();
    _channel?.sink.close();

    _messageController.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  // ============================================================
  // LOAD MESSAGE HISTORY
  // ============================================================

  Future<void> _loadMessages() async {
    try {
      final response = await ApiService.get(
        '/api/senova/chats/${widget.conversationId}/messages/',
        authenticated: true,
      );

      final List<dynamic> results;

      if (response is Map && response['results'] is List) {
        results = response['results'] as List<dynamic>;
      } else if (response is List) {
        results = response;
      } else {
        throw Exception('Unexpected messages API response.');
      }

      var loadedMessages = results
          .whereType<Map>()
          .map((item) => ChatMessage.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      // Django returns newest messages first.
      // Reverse them so the oldest message appears first.
      loadedMessages = loadedMessages.reversed.toList();

      if (!mounted) return;

      setState(() {
        _messages
          ..clear()
          ..addAll(loadedMessages);

        _isLoading = false;
        _errorMessage = null;
      });

      _updateMessageSenders();
      _scrollToBottom();
      _sendReadReceipt();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // CONNECT WEBSOCKET
  // ============================================================

  Future<void> _connectWebSocket() async {
    try {
      final token = await AuthService.getAccessToken();

      if (token == null || token.isEmpty) {
        throw Exception('Your login session has expired. Please log in again.');
      }

      final baseUrl = ApiService.baseUrl
          .replaceFirst('https://', 'wss://')
          .replaceFirst('http://', 'ws://');

      final socketUrl = '$baseUrl/ws/chat/${widget.conversationId}/';

      final channel = IOWebSocketChannel.connect(
        Uri.parse(socketUrl),
        headers: {'Authorization': 'Bearer $token'},
      );
      _channel = channel;

      // Wait until the WebSocket handshake completes.
      await channel.ready;

      if (!mounted) {
        await channel.sink.close();
        return;
      }

      setState(() {
        _isSocketConnected = true;
      });

      _socketSubscription = channel.stream.listen(
        _handleSocketMessage,
        onError: (error) {
          if (!mounted) return;

          setState(() {
            _isSocketConnected = false;
          });
        },
        onDone: () {
          if (!mounted) return;

          setState(() {
            _isSocketConnected = false;
          });
        },
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSocketConnected = false;
      });

      debugPrint('Chat WebSocket connection error: $e');
    }
  }

  // ============================================================
  // HANDLE WEBSOCKET EVENTS
  // ============================================================

  void _handleSocketMessage(dynamic rawMessage) {
    try {
      final decoded = jsonDecode(rawMessage.toString());

      if (decoded is! Map) return;

      final data = Map<String, dynamic>.from(decoded);
      final type = data['type']?.toString();

      if (type == 'connected') {
        _myProfileId = data['profile_id']?.toString();

        _updateMessageSenders();
        _sendReadReceipt();

        return;
      }

      if (type == 'message') {
        final messageData = data['data'];

        if (messageData is! Map) return;

        final message = ChatMessage.fromJson(
          Map<String, dynamic>.from(messageData),
          websocketFormat: true,
        );

        // Prevent duplicate messages.
        if (_messages.any((item) => item.id == message.id)) {
          return;
        }

        message.isMe = _myProfileId != null && message.senderId == _myProfileId;

        if (!mounted) return;

        setState(() {
          _messages.add(message);
        });

        _scrollToBottom();

        if (!message.isMe) {
          _sendReadReceipt(message.id);
        }

        return;
      }

      if (type == 'typing') {
        final profileId = data['profile_id']?.toString();

        if (profileId == _myProfileId) return;

        if (!mounted) return;

        setState(() {
          _isTyping = data['is_typing'] == true;
        });

        return;
      }

      if (type == 'read_receipt') {
        final profileId = data['profile_id']?.toString();

        // A receipt from the other participant means
        // our sent messages have been read.
        if (profileId == _myProfileId) return;

        if (!mounted) return;

        setState(() {
          for (final message in _messages) {
            if (message.isMe) {
              message.isRead = true;
            }
          }
        });

        return;
      }

      if (type == 'error') {
        debugPrint('Chat server error: ${data['message']}');
      }
    } catch (e) {
      debugPrint('Error processing chat WebSocket event: $e');
    }
  }

  // ============================================================
  // UPDATE MESSAGE SENDERS AFTER AUTHENTICATION
  // ============================================================

  void _updateMessageSenders() {
    if (_myProfileId == null || !mounted) return;

    setState(() {
      for (final message in _messages) {
        message.isMe = message.senderId == _myProfileId;
      }
    });
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  void _sendMessage() {
    final text = _messageController.text.trim();

    if (text.isEmpty) return;

    if (!_isSocketConnected || _channel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chat is not connected. Please try again.'),
        ),
      );
      return;
    }

    if (text.length > 5000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Messages cannot exceed 5000 characters.'),
        ),
      );
      return;
    }

    try {
      _channel!.sink.add(jsonEncode({'type': 'message', 'content': text}));

      _messageController.clear();
      _typingTimer?.cancel();

      _sendTypingStatus(false);

      setState(() {
        _showAttachmentOptions = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to send message: $e')));
    }
  }

  // ============================================================
  // TYPING STATUS
  // ============================================================

  void _handleTyping(String value) {
    if (!_isSocketConnected) return;

    if (value.trim().isEmpty) {
      _typingTimer?.cancel();
      _sendTypingStatus(false);
      return;
    }

    _sendTypingStatus(true);

    _typingTimer?.cancel();

    _typingTimer = Timer(const Duration(seconds: 2), () {
      _sendTypingStatus(false);
    });
  }

  void _sendTypingStatus(bool isTyping) {
    if (!_isSocketConnected || _channel == null) return;

    try {
      _channel!.sink.add(jsonEncode({'type': 'typing', 'is_typing': isTyping}));
    } catch (e) {
      debugPrint('Unable to send typing status: $e');
    }
  }

  // ============================================================
  // READ RECEIPT
  // ============================================================

  void _sendReadReceipt([String? messageId]) {
    if (!_isSocketConnected || _channel == null) return;

    try {
      _channel!.sink.add(
        jsonEncode({'type': 'read', 'last_read_message_id': messageId}),
      );
    } catch (e) {
      debugPrint('Unable to send read receipt: $e');
    }
  }

  // ============================================================
  // SCROLL TO BOTTOM
  // ============================================================

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildMessages()),
            if (_showAttachmentOptions) _buildAttachmentOptions(),
            if (_isTyping) _buildTypingIndicator(),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: senovaDark,
              size: 20,
            ),
          ),
          _buildAvatar(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: senovaDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (widget.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, color: senovaPurple, size: 15),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isOnline ? 'Online now' : 'Offline',
                  style: TextStyle(
                    color: widget.isOnline ? Colors.green : Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _headerAction(
            Icons.call_outlined,
            () => _showCallMessage('Voice call'),
          ),
          const SizedBox(width: 8),
          _headerAction(
            Icons.videocam_outlined,
            () => _showCallMessage('Video call'),
          ),
          const SizedBox(width: 5),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: senovaDark),
            onSelected: (value) {
              if (value == 'profile') {
                _showUserProfile();
              } else if (value == 'clear') {
                _confirmClearChat();
              } else if (value == 'report') {
                _showReportDialog();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'profile', child: Text('View Profile')),
              PopupMenuItem(value: 'clear', child: Text('Clear Chat')),
              PopupMenuItem(value: 'report', child: Text('Report User')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerAction(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFFF2EBFA),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, color: senovaPurple, size: 19),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.purple.shade100,
          backgroundImage: widget.userImage.isNotEmpty
              ? NetworkImage(widget.userImage)
              : null,
          onBackgroundImageError: (_, _) {},
        ),
        if (widget.isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // MESSAGES
  // ============================================================

  Widget _buildMessages() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: senovaPurple),
      );
    }

    if (_errorMessage != null && _messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 45,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load messages',
                style: TextStyle(
                  color: senovaDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _loadMessages,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      itemCount: _messages.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildDateDivider();
        }

        final message = _messages[index - 1];

        return _buildMessageBubble(message);
      },
    );
  }

  Widget _buildDateDivider() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey.shade300)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'TODAY',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(child: Divider(color: Colors.grey.shade300)),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: message.isMe ? senovaPurple : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(message.isMe ? 17 : 4),
            bottomRight: Radius.circular(message.isMe ? 4 : 17),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: message.isMe ? Colors.white : senovaDark,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: TextStyle(
                    color: message.isMe ? Colors.white70 : Colors.grey.shade400,
                    fontSize: 9,
                  ),
                ),
                if (message.isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    color: message.isRead
                        ? Colors.lightBlueAccent
                        : Colors.white70,
                    size: 14,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TYPING INDICATOR
  // ============================================================

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          Text(
            '${widget.userName.split(' ').first} is typing...',
            style: const TextStyle(
              color: senovaPurple,
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MESSAGE INPUT
  // ============================================================

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                _showAttachmentOptions = !_showAttachmentOptions;
              });
            },
            icon: Icon(
              _showAttachmentOptions ? Icons.close : Icons.add_circle_outline,
              color: senovaPurple,
              size: 27,
            ),
          ),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 46, maxHeight: 120),
              decoration: BoxDecoration(
                color: senovaBackground,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onChanged: _handleTyping,
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Voice messages will be connected soon.'),
                ),
              );
            },
            icon: const Icon(Icons.mic_none, color: senovaPurple, size: 25),
          ),
          Container(
            decoration: const BoxDecoration(
              color: senovaPurple,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: _sendMessage,
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ATTACHMENT OPTIONS
  // ============================================================

  Widget _buildAttachmentOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _attachmentItem(Icons.photo_outlined, 'Gallery', Colors.pink),
          _attachmentItem(Icons.camera_alt_outlined, 'Camera', Colors.blue),
          _attachmentItem(Icons.card_giftcard_outlined, 'Gift', senovaPurple),
          _attachmentItem(
            Icons.location_on_outlined,
            'Location',
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _attachmentItem(IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showAttachmentOptions = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label feature will be connected soon.')),
        );
      },
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: senovaDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CALL ACTIONS
  // ============================================================

  void _showCallMessage(String type) {
    if (type == 'Voice call') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VoiceCallScreen(
            userName: widget.userName,
            userImage: widget.userImage,
            isIncoming: false,
          ),
        ),
      );
    } else if (type == 'Video call') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoCallScreen(
            userName: widget.userName,
            userImage: widget.userImage,
          ),
        ),
      );
    }
  }

  // ============================================================
  // PROFILE BOTTOM SHEET
  // ============================================================

  void _showUserProfile() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundImage: NetworkImage(widget.userImage),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.userName,
                  style: const TextStyle(
                    color: senovaDark,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.isOnline ? 'Online now' : 'Offline',
                  style: const TextStyle(color: senovaPurple, fontSize: 12),
                ),
                const SizedBox(height: 20),
                const Text(
                  'View this person’s full dating profile and interests.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: senovaPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // CLEAR CHAT
  // ============================================================

  void _confirmClearChat() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear conversation?'),
          content: const Text(
            'Are you sure you want to clear this conversation from this screen?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _messages.clear();
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Clear', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // REPORT USER
  // ============================================================

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Report User'),
          content: const Text(
            'Would you like to report this user for inappropriate behaviour?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Report functionality will be connected to the backend.',
                    ),
                  ),
                );
              },
              child: const Text('Report', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================
// CHAT MESSAGE MODEL
// ============================================================

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final String time;

  bool isMe;
  bool isRead;

  ChatMessage({
    this.id = '',
    this.senderId = '',
    required this.text,
    required this.time,
    required this.isMe,
    required this.isRead,
  });

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    bool websocketFormat = false,
  }) {
    final senderId =
        (websocketFormat ? json['sender_id'] : json['sender'])?.toString() ??
        '';

    final content = json['content']?.toString() ?? '';

    final sentAt = DateTime.tryParse(json['sent_at']?.toString() ?? '');

    String formattedTime = '';

    if (sentAt != null) {
      final localTime = sentAt.toLocal();

      final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;

      final minute = localTime.minute.toString().padLeft(2, '0');

      final period = localTime.hour >= 12 ? 'PM' : 'AM';

      formattedTime = '$hour:$minute $period';
    }

    return ChatMessage(
      id: json['id']?.toString() ?? '',
      senderId: senderId,
      text: content,
      time: formattedTime,
      isMe: false,
      isRead: false,
    );
  }
}
