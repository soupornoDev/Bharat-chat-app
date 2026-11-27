import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'create_status_screen.dart';

/// SCREEN 13: Status / Updates Screen
class StatusUpdatesScreen extends StatefulWidget {
  const StatusUpdatesScreen({super.key});

  @override
  State<StatusUpdatesScreen> createState() => _StatusUpdatesScreenState();
}

class _StatusUpdatesScreenState extends State<StatusUpdatesScreen> {
  final List<StatusUpdate> _statuses = List.of(BcMockData.statuses);
  StatusUpdate? _myStatus;

  Future<void> _openCreateStatus() async {
    final created = await Navigator.of(context).push<StatusUpdate>(
      MaterialPageRoute(builder: (_) => const CreateStatusScreen()),
    );
    if (created != null && mounted) {
      setState(() => _myStatus = created);
    }
  }

  void _openStoryViewer(StatusUpdate item) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: item.bgColor,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(BcTokens.s16),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 3,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const SizedBox(height: BcTokens.s12),
                    Row(
                      children: [
                        BcAvatar(name: item.authorName, color: Colors.white, radius: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.authorName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                              Text('${item.timeAgo} • ${item.expiresIn}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(BcTokens.s24),
                child: Text(
                  item.caption,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, height: 1.4),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(BcTokens.s16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text('End-to-end encrypted • Auto-deletes in 24h', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recent = _statuses.where((s) => !s.isViewed).toList();
    final viewed = _statuses.where((s) => s.isViewed).toList();

    return Scaffold(
      backgroundColor: context.bc.bg,
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateStatus,
        backgroundColor: context.bc.accent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_a_photo_rounded),
      ),
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s16, BcTokens.s16, 88),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Updates', style: context.tt.headlineMedium),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.bc.elevated,
                      borderRadius: BorderRadius.circular(BcTokens.rFull),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.timelapse_rounded, size: 14, color: context.bc.accent),
                        const SizedBox(width: 4),
                        Text('24h Expiry', style: context.tt.labelSmall?.copyWith(color: context.bc.accent)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BcTokens.s16),

              // My Status Card
              BcSectionCard(
                onTap: _myStatus != null ? () => _openStoryViewer(_myStatus!) : _openCreateStatus,
                child: Row(
                  children: [
                    Stack(
                      children: [
                        BcAvatar(
                          name: BcMockData.currentUserName,
                          color: context.bc.accent,
                          radius: 26,
                          hasStatusRing: _myStatus != null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: context.bc.accent,
                            child: const Icon(Icons.add, size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: BcTokens.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Status', style: context.tt.titleMedium),
                          Text(
                            _myStatus != null
                                ? '${_myStatus!.caption} • ${_myStatus!.expiresIn}'
                                : 'Tap to add photo, video or text update',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_rounded, color: context.bc.accent),
                      onPressed: _openCreateStatus,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BcTokens.s24),

              Text('RECENT UPDATES', style: context.tt.labelSmall),
              const SizedBox(height: BcTokens.s8),
              ...recent.map((s) => _StatusTile(item: s, onTap: () => _openStoryViewer(s))),

              const SizedBox(height: BcTokens.s16),
              Text('VIEWED UPDATES', style: context.tt.labelSmall),
              const SizedBox(height: BcTokens.s8),
              ...viewed.map((s) => _StatusTile(item: s, onTap: () => _openStoryViewer(s))),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final StatusUpdate item;
  final VoidCallback onTap;

  const _StatusTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: BcTokens.s8),
      child: BcSectionCard(
        padding: const EdgeInsets.all(BcTokens.s12),
        onTap: onTap,
        child: Row(
          children: [
            BcAvatar(
              name: item.authorName,
              color: item.bgColor,
              radius: 24,
              hasStatusRing: true,
              statusViewed: item.isViewed,
            ),
            const SizedBox(width: BcTokens.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.authorName, style: context.tt.titleMedium),
                  Text('${item.timeAgo} • ${item.expiresIn}', style: context.tt.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.bc.textSecondary),
          ],
        ),
      ),
    );
  }
}
