import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 14: Create Status Screen
class CreateStatusScreen extends StatefulWidget {
  const CreateStatusScreen({super.key});

  @override
  State<CreateStatusScreen> createState() => _CreateStatusScreenState();
}

class _CreateStatusScreenState extends State<CreateStatusScreen> {
  String _mode = 'Text';
  int _bgIndex = 0;
  bool _boldStyle = true;
  String _audience = 'My Contacts';
  final _textCtrl = TextEditingController(text: 'Good evening Bharat! Staying private & connected.');
  final _captionCtrl = TextEditingController();
  final List<String> _selectedStickers = ['🔒'];

  static const _bgColors = [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFF0F172A),
    Color(0xFF10B981),
    Color(0xFFEC4899),
  ];

  void _publish() {
    final text = _mode == 'Text' ? _textCtrl.text.trim() : (_captionCtrl.text.trim().isEmpty ? '$_mode Update' : _captionCtrl.text.trim());
    Navigator.pop(
      context,
      StatusUpdate(
        id: 'mine_${DateTime.now().millisecondsSinceEpoch}',
        authorName: BcMockData.currentUserName,
        timeAgo: 'Just now',
        expiresIn: '24h left',
        caption: '$text ${_selectedStickers.join(' ')}',
        bgColor: _bgColors[_bgIndex],
        isMine: true,
      ),
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = _bgColors[_bgIndex];

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(
        title: const Text('Create Status'),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _audience,
              dropdownColor: context.bc.surface,
              items: ['My Contacts', 'Selected Friends', 'Close Circle']
                  .map((a) => DropdownMenuItem(value: a, child: Text(a, style: context.tt.bodySmall)))
                  .toList(),
              onChanged: (v) => setState(() => _audience = v ?? _audience),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BcResponsiveCenter(
        maxWidth: 560,
        child: Padding(
          padding: const EdgeInsets.all(BcTokens.s16),
          child: Column(
            children: [
              // Mode Tabs: Photo, Video, Text
              Row(
                children: ['Text', 'Photo', 'Video'].map((m) {
                  final sel = _mode == m;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(child: Text(m)),
                        selected: sel,
                        onSelected: (_) => setState(() => _mode = m),
                        selectedColor: context.bc.accent.withValues(alpha: 0.22),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: BcTokens.s16),

              // Live Canvas Preview
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(BcTokens.s24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [bg, bg.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(BcTokens.r24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_mode != 'Text') ...[
                        Icon(
                          _mode == 'Photo' ? Icons.photo_camera_rounded : Icons.videocam_rounded,
                          color: Colors.white,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text('$_mode Preview Selected', style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 16),
                      ],
                      if (_mode == 'Text')
                        TextField(
                          controller: _textCtrl,
                          maxLines: 4,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: _boldStyle ? FontWeight.w700 : FontWeight.w400,
                          ),
                          decoration: const InputDecoration(border: InputBorder.none, hintText: 'Type a status...', hintStyle: TextStyle(color: Colors.white54)),
                        ),
                      if (_selectedStickers.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          children: _selectedStickers.map((s) => Text(s, style: const TextStyle(fontSize: 28))).toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: BcTokens.s16),

              // Color, Text Style & Stickers Row
              Row(
                children: [
                  ...List.generate(_bgColors.length, (i) {
                    return GestureDetector(
                      onTap: () => setState(() => _bgIndex = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: _bgColors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _bgIndex == i ? Colors.white : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  IconButton(
                    icon: Icon(_boldStyle ? Icons.format_bold : Icons.title_rounded),
                    tooltip: 'Toggle Font Weight',
                    onPressed: () => setState(() => _boldStyle = !_boldStyle),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.emoji_emotions_outlined),
                    onSelected: (e) => setState(() => _selectedStickers.add(e)),
                    itemBuilder: (_) => ['🇮🇳', '🔒', '✨', '🚀', '☕', '❤️']
                        .map((e) => PopupMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 20))))
                        .toList(),
                  ),
                ],
              ),
              const SizedBox(height: BcTokens.s12),

              if (_mode != 'Text') ...[
                BcTextField(
                  controller: _captionCtrl,
                  label: 'Caption',
                  hint: 'Add a caption to your update...',
                  prefixIcon: Icons.short_text_rounded,
                ),
                const SizedBox(height: BcTokens.s12),
              ],

              BcPrimaryButton(
                label: 'Publish Status ($_audience)',
                icon: Icons.send_rounded,
                onPressed: _publish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
