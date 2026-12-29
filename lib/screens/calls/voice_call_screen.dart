
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';

const Color senovaPurple = Color(0xFF5420A8);
const Color senovaDark = Color(0xFF240052);

class VoiceCallScreen extends StatefulWidget {
  final String userName;
  final String userImage;
  final bool isIncoming;

  const VoiceCallScreen({
    super.key,
    this.userName = 'Sophia Williams',
    this.userImage = 'https://i.pravatar.cc/500?img=47',
    this.isIncoming = false,
  });

  @override
  State<VoiceCallScreen> createState() =>
      _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  bool isMuted = false;
  bool isSpeakerOn = false;
  bool isCallConnected = false;
  bool isCallEnded = false;

  Timer? _timer;
  int callSeconds = 0;

  @override
  void initState() {
    super.initState();

    if (!widget.isIncoming) {
      _startCall();
    }
  }

  void _startCall() {
    setState(() {
      isCallConnected = true;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted || isCallEnded) {
          timer.cancel();
          return;
        }

        setState(() {
          callSeconds++;
        });
      },
    );
  }

  String get formattedTime {
    final minutes =
        (callSeconds ~/ 60).toString().padLeft(2, '0');

    final seconds =
        (callSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  void _endCall() {
    _timer?.cancel();

    setState(() {
      isCallEnded = true;
      isCallConnected = false;
    });

    Future.delayed(
      const Duration(milliseconds: 700),
      () {
        if (mounted) {
          Navigator.pop(context);
        }
      },
    );
  }

  void _acceptCall() {
    _startCall();
  }

  void _toggleMute() {
    setState(() {
      isMuted = !isMuted;
    });
  }

  void _toggleSpeaker() {
    setState(() {
      isSpeakerOn = !isSpeakerOn;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF351064),
              Color(0xFF5420A8),
              Color(0xFF18002F),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              const Spacer(),
              _buildProfile(),
              const SizedBox(height: 35),
              _buildCallStatus(),
              const Spacer(),
              if (isCallEnded)
                _buildEndedMessage()
              else if (widget.isIncoming &&
                  !isCallConnected)
                _buildIncomingControls()
              else
                _buildActiveControls(),
              const SizedBox(height: 45),
            ],
          ),
        ),
      ),
    );
  }

  // TOP BAR

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _endCall,
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white,
              size: 30,
            ),
          ),
          const Text(
            'SENOVA CALL',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Call settings coming soon.'),
                ),
              );
            },
            icon: const Icon(
              Icons.more_vert,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // PROFILE

  Widget _buildProfile() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 225,
              height: 225,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.08),
                  width: 1,
                ),
              ),
            ),
            Container(
              width: 195,
              height: 195,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.13),
                  width: 1,
                ),
              ),
            ),
            Container(
              width: 165,
              height: 165,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  widget.userImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return Container(
                      color: Colors.purple.shade100,
                      child: const Icon(
                        Icons.person,
                        size: 80,
                        color: senovaPurple,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Text(
          widget.userName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 27,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'SENOVA MEMBER',
          style: TextStyle(
            color: Colors.white60,
            fontSize: 10,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // CALL STATUS

  Widget _buildCallStatus() {
    String status;

    if (isCallEnded) {
      status = 'Call ended';
    } else if (isCallConnected) {
      status = formattedTime;
    } else {
      status = 'Incoming call...';
    }

    return Column(
      children: [
        Text(
          status,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isCallConnected
              ? 'Voice call connected'
              : isCallEnded
                  ? 'Thank you for using SENOVA'
                  : 'Someone is calling you',
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ACTIVE CALL CONTROLS

  Widget _buildActiveControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _callControl(
              icon: isMuted ? Icons.mic_off : Icons.mic,
              label: isMuted ? 'Unmute' : 'Mute',
              selected: isMuted,
              onTap: _toggleMute,
            ),
            _callControl(
              icon: isSpeakerOn
                  ? Icons.volume_up
                  : Icons.volume_down,
              label: 'Speaker',
              selected: isSpeakerOn,
              onTap: _toggleSpeaker,
            ),
            _callControl(
              icon: Icons.dialpad,
              label: 'Keypad',
              onTap: _showKeypad,
            ),
          ],
        ),
        const SizedBox(height: 38),
        _endCallButton(),
      ],
    );
  }

  // INCOMING CALL CONTROLS

  Widget _buildIncomingControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _roundAction(
              icon: Icons.call_end,
              color: Colors.red,
              label: 'Decline',
              onTap: _endCall,
            ),
            _roundAction(
              icon: Icons.call,
              color: const Color(0xFF21C77A),
              label: 'Accept',
              onTap: _acceptCall,
            ),
          ],
        ),
      ],
    );
  }

  // CALL CONTROL ITEM

  Widget _callControl({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: selected
                  ? Colors.white
                  : Colors.white.withOpacity(0.13),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            child: Icon(
              icon,
              color: selected ? senovaPurple : Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // INCOMING ACTION

  Widget _roundAction({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // END CALL BUTTON

  Widget _endCallButton() {
    return GestureDetector(
      onTap: _endCall,
      child: Container(
        width: 75,
        height: 75,
        decoration: BoxDecoration(
          color: Colors.red.shade600,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.35),
              blurRadius: 25,
            ),
          ],
        ),
        child: const Icon(
          Icons.call_end,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }

  // KEYPAD

  void _showKeypad() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF351064),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Dial Pad',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 20,
                  childAspectRatio: 1.5,
                  children: List.generate(12, (index) {
                    final keys = [
                      '1', '2', '3',
                      '4', '5', '6',
                      '7', '8', '9',
                      '*', '0', '#',
                    ];

                    return Center(
                      child: Text(
                        keys[index],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // CALL ENDED

  Widget _buildEndedMessage() {
    return const Padding(
      padding: EdgeInsets.all(25),
      child: Text(
        'Call ended successfully',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
