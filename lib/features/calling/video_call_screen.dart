import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 20: Video Call Screen
class VideoCallScreen extends StatefulWidget {
  final String contactName;
  final Color avatarColor;

  const VideoCallScreen({
    super.key,
    required this.contactName,
    required this.avatarColor,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  bool _micOn = true;
  bool _camOn = true;
  bool _speakerOn = true;
  bool _screenShare = false;
  bool _frontCam = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070E),
      body: Stack(
        children: [
          // Main Remote Video Surface
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.avatarColor.withValues(alpha: 0.35),
                    BcTokens.darkBg,
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BcAvatar(name: widget.contactName, color: widget.avatarColor, radius: 56),
                    const SizedBox(height: BcTokens.s16),
                    Text(
                      widget.contactName,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text('HD Video • 04:18', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),

          // Top Connection Quality & Back Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(BcTokens.s16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(BcTokens.rFull),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.signal_cellular_alt_rounded, color: BcTokens.success, size: 16),
                        SizedBox(width: 6),
                        Text('HD • E2E Encrypted', style: TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invited participant to encrypted video call')),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Local Video Preview PiP
          Positioned(
            right: 16,
            bottom: 128,
            child: Container(
              width: 110,
              height: 155,
              decoration: BoxDecoration(
                color: _camOn ? const Color(0xFF1A1F38) : Colors.black87,
                borderRadius: BorderRadius.circular(BcTokens.r16),
                border: Border.all(color: BcTokens.primaryViolet, width: 2),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_camOn ? Icons.person_rounded : Icons.videocam_off_rounded, color: Colors.white70, size: 32),
                    const SizedBox(height: 4),
                    Text(_frontCam ? 'You (Front)' : 'You (Rear)', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Video Controls
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(BcTokens.r24),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: Icon(_micOn ? Icons.mic_rounded : Icons.mic_off_rounded, color: _micOn ? Colors.white : BcTokens.error),
                      onPressed: () => setState(() => _micOn = !_micOn),
                    ),
                    IconButton(
                      icon: Icon(_camOn ? Icons.videocam_rounded : Icons.videocam_off_rounded, color: _camOn ? Colors.white : BcTokens.error),
                      onPressed: () => setState(() => _camOn = !_camOn),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cameraswitch_rounded, color: Colors.white),
                      onPressed: () => setState(() => _frontCam = !_frontCam),
                    ),
                    IconButton(
                      icon: Icon(_speakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Colors.white),
                      onPressed: () => setState(() => _speakerOn = !_speakerOn),
                    ),
                    IconButton(
                      icon: Icon(Icons.screen_share_rounded, color: _screenShare ? BcTokens.primaryViolet : Colors.white),
                      onPressed: () => setState(() => _screenShare = !_screenShare),
                    ),
                    CircleAvatar(
                      backgroundColor: BcTokens.error,
                      child: IconButton(
                        icon: const Icon(Icons.call_end_rounded, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
