import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 10: Attachment Picker Screen
class AttachmentPickerScreen extends StatefulWidget {
  const AttachmentPickerScreen({super.key});

  @override
  State<AttachmentPickerScreen> createState() => _AttachmentPickerScreenState();
}

class _AttachmentPickerScreenState extends State<AttachmentPickerScreen> {
  final Set<int> _selected = {0};
  final _captionCtrl = TextEditingController();

  static const _recentMedia = [
    ('Photo • Bengaluru Sunset', Icons.landscape_rounded, Color(0xFF8B5CF6)),
    ('Video • Demo Walkthrough', Icons.videocam_rounded, Color(0xFF6366F1)),
    ('Photo • Whiteboard Spec', Icons.draw_rounded, Color(0xFF10B981)),
    ('Photo • Team Meetup', Icons.groups_rounded, Color(0xFFF59E0B)),
    ('Doc • Architecture.pdf', Icons.picture_as_pdf_rounded, Color(0xFFEF4444)),
    ('Audio • Voice Memo', Icons.audiotrack_rounded, Color(0xFF3B82F6)),
  ];

  static const _categories = [
    ('Camera', Icons.camera_alt_rounded, Color(0xFFEC4899)),
    ('Gallery', Icons.photo_library_rounded, Color(0xFF8B5CF6)),
    ('Videos', Icons.video_collection_rounded, Color(0xFF6366F1)),
    ('Documents', Icons.insert_drive_file_rounded, Color(0xFF3B82F6)),
    ('Audio', Icons.headphones_rounded, Color(0xFFF59E0B)),
    ('Location', Icons.location_on_rounded, Color(0xFF10B981)),
  ];

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final previewItem = _selected.isNotEmpty ? _recentMedia[_selected.first] : null;

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(
        title: Text(_selected.isEmpty ? 'Attach Media' : '${_selected.length} Selected'),
      ),
      body: BcResponsiveCenter(
        maxWidth: 680,
        child: Column(
          children: [
            // Quick Source Categories
            SizedBox(
              height: 92,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s8),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: BcTokens.s16),
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, '${cat.$1} Attachment'),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: cat.$3.withValues(alpha: 0.18),
                          child: Icon(cat.$2, color: cat.$3),
                        ),
                        const SizedBox(height: 6),
                        Text(cat.$1, style: context.tt.bodySmall),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Live Preview Card
            if (previewItem != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s8),
                child: Container(
                  height: 130,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [previewItem.$3, previewItem.$3.withValues(alpha: 0.6)],
                    ),
                    borderRadius: BorderRadius.circular(BcTokens.r16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(previewItem.$2, color: Colors.white, size: 38),
                      const SizedBox(height: 8),
                      Text(previewItem.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),

            // Recent Photos & Files Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(BcTokens.s16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: _recentMedia.length,
                itemBuilder: (context, i) {
                  final item = _recentMedia[i];
                  final isSel = _selected.contains(i);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (isSel) {
                        _selected.remove(i);
                      } else {
                        _selected.add(i);
                      }
                    }),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: item.$3.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(BcTokens.r12),
                            border: Border.all(
                              color: isSel ? context.bc.accent : context.bc.border,
                              width: isSel ? 2.5 : 1,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(item.$2, color: item.$3, size: 28),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(item.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: isSel ? context.bc.accent : Colors.black45,
                            child: Icon(
                              isSel ? Icons.check : Icons.circle_outlined,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Caption & Send Bar
            Container(
              padding: const EdgeInsets.all(BcTokens.s16),
              decoration: BoxDecoration(
                color: context.bc.surface,
                border: Border(top: BorderSide(color: context.bc.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _captionCtrl,
                      decoration: InputDecoration(
                        hintText: 'Add encrypted caption...',
                        filled: true,
                        fillColor: context.bc.bg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(BcTokens.rFull), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  BcPrimaryButton(
                    label: 'Send (${_selected.length})',
                    icon: Icons.send_rounded,
                    fullWidth: false,
                    onPressed: _selected.isEmpty
                        ? null
                        : () {
                            final label = _captionCtrl.text.trim().isNotEmpty
                                ? _captionCtrl.text.trim()
                                : '${_recentMedia[_selected.first].$1} (+${_selected.length - 1})';
                            Navigator.pop(context, label);
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
