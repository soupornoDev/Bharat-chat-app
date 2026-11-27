import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// SCREEN 11: Full-Screen Media Viewer
class MediaViewerScreen extends StatefulWidget {
  final String senderName;
  final String timestamp;
  final String mediaLabel;
  final bool isVideo;

  const MediaViewerScreen({
    super.key,
    required this.senderName,
    required this.timestamp,
    required this.mediaLabel,
    this.isVideo = false,
  });

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  bool _isPlaying = false;
  double _progress = 0.35;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.senderName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            Text(widget.timestamp, style: const TextStyle(fontSize: 11.5, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Save Media',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Saved securely to Bharat Chat Gallery')),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Center(
                child: Container(
                  margin: const EdgeInsets.all(BcTokens.s24),
                  height: 360,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: BcTokens.brandGradient,
                    borderRadius: BorderRadius.circular(BcTokens.r20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.isVideo ? Icons.play_circle_outline_rounded : Icons.image_rounded,
                        color: Colors.white,
                        size: 72,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.mediaLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text('Pinch to zoom', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (widget.isVideo || widget.mediaLabel.toLowerCase().contains('video'))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s24),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                    onPressed: () => setState(() => _isPlaying = !_isPlaying),
                  ),
                  Expanded(
                    child: Slider(
                      value: _progress,
                      activeColor: BcTokens.primaryViolet,
                      onChanged: (v) => setState(() => _progress = v),
                    ),
                  ),
                  const Text('0:14 / 0:42', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s24, vertical: BcTokens.s12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.reply_rounded, color: Colors.white),
                    label: const Text('Reply', style: TextStyle(color: Colors.white)),
                  ),
                  TextButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Media forwarded')),
                    ),
                    icon: const Icon(Icons.forward_rounded, color: Colors.white),
                    label: const Text('Forward', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
