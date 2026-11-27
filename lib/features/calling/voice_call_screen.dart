import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 19: Voice Call Screen
class VoiceCallScreen extends StatefulWidget {
  final String contactName;
  final Color avatarColor;

  const VoiceCallScreen({
    super.key,
    required this.contactName,
    required this.avatarColor,
  });

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> with SingleTickerProviderStateMixin {
  late AnimationController _waveCtrl;
  Timer? _callTimer;
  int _seconds = 0;
  bool _connected = false;
  bool _muted = false;
  bool _speaker = false;
  bool _bluetooth = false;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _connected = true);
      _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    });
  }

  String get _formattedDuration {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _callTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BcTokens.darkBg,
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 460,
          child: Padding(
            padding: const EdgeInsets.all(BcTokens.s24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.lock_rounded, size: 14, color: BcTokens.success),
                    SizedBox(width: 6),
                    Text('End-to-End Encrypted Voice Call', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _waveCtrl,
                  builder: (context, child) {
                    final pulse = 1 + math.sin(_waveCtrl.value * math.pi * 2) * 0.04;
                    return Transform.scale(scale: pulse, child: child);
                  },
                  child: BcAvatar(name: widget.contactName, color: widget.avatarColor, radius: 58),
                ),
                const SizedBox(height: BcTokens.s24),
                Text(
                  widget.contactName,
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  _connected ? _formattedDuration : 'Calling securely...',
                  style: TextStyle(
                    color: _connected ? BcTokens.success : BcTokens.primaryViolet,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: BcTokens.s24),

                // Audio Waveform Visualization
                AnimatedBuilder(
                  animation: _waveCtrl,
                  builder: (context, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(12, (i) {
                        final h = _muted
                            ? 6.0
                            : 10.0 + (math.sin(_waveCtrl.value * math.pi * 2 + i * 0.7).abs() * 28.0);
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: 4,
                          height: h,
                          decoration: BoxDecoration(
                            color: BcTokens.primaryViolet,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const Spacer(),

                // Call Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CallActionBtn(
                      icon: _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      label: 'Mute',
                      active: _muted,
                      onTap: () => setState(() => _muted = !_muted),
                    ),
                    _CallActionBtn(
                      icon: Icons.volume_up_rounded,
                      label: 'Speaker',
                      active: _speaker,
                      onTap: () => setState(() => _speaker = !_speaker),
                    ),
                    _CallActionBtn(
                      icon: Icons.bluetooth_audio_rounded,
                      label: 'Bluetooth',
                      active: _bluetooth,
                      onTap: () => setState(() => _bluetooth = !_bluetooth),
                    ),
                    _CallActionBtn(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Add',
                      active: false,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Encrypted participant invite sent')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BcTokens.s32),
                FloatingActionButton.large(
                  backgroundColor: BcTokens.error,
                  foregroundColor: Colors.white,
                  onPressed: () => Navigator.pop(context),
                  child: const Icon(Icons.call_end_rounded, size: 32),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CallActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _CallActionBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: active ? BcTokens.primaryViolet : Colors.white12,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
