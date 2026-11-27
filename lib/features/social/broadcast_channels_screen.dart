import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 17: Broadcast Channels & Communities Screen
class BroadcastChannelsScreen extends StatefulWidget {
  const BroadcastChannelsScreen({super.key});

  @override
  State<BroadcastChannelsScreen> createState() => _BroadcastChannelsScreenState();
}

class _BroadcastChannelsScreenState extends State<BroadcastChannelsScreen> {
  String _tab = 'Discover';
  int? _votedIndex;

  void _openAdminPublishModal() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: context.bc.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(BcTokens.r24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(BcTokens.s24, BcTokens.s24, BcTokens.s24, MediaQuery.of(ctx).viewInsets.bottom + BcTokens.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Publish Channel Broadcast', style: context.tt.titleLarge),
            const SizedBox(height: BcTokens.s12),
            BcTextField(controller: ctrl, label: 'Announcement', hint: 'Share an update with subscribers...', prefixIcon: Icons.campaign_rounded, maxLines: 3),
            const SizedBox(height: BcTokens.s16),
            BcPrimaryButton(
              label: 'Publish to Followers',
              icon: Icons.send_rounded,
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Broadcast published to channel')));
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final channels = BcMockData.channels.where((c) {
      if (_tab == 'Featured') return c.isFeatured;
      if (_tab == 'Followed') return c.isFollowed;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: context.bc.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdminPublishModal,
        backgroundColor: context.bc.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.campaign_rounded),
        label: const Text('Broadcast', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s16, BcTokens.s16, BcTokens.s8),
                child: Text('Communities & Channels', style: context.tt.headlineMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16),
                child: Row(
                  children: ['Discover', 'Featured', 'Followed'].map((t) {
                    final sel = _tab == t;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t),
                        selected: sel,
                        onSelected: (_) => setState(() => _tab = t),
                        selectedColor: context.bc.accent.withValues(alpha: 0.2),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s12, BcTokens.s16, 88),
                  itemCount: channels.length,
                  separatorBuilder: (context, index) => const SizedBox(height: BcTokens.s12),
                  itemBuilder: (context, i) {
                    final ch = channels[i];
                    return BcSectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              BcAvatar(name: ch.name, color: ch.color, radius: 22, icon: Icons.verified_rounded),
                              const SizedBox(width: BcTokens.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ch.name, style: context.tt.titleMedium),
                                    Text('${ch.category} • ${ch.subscribers}', style: context.tt.bodySmall),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () => setState(() => ch.isFollowed = !ch.isFollowed),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: ch.isFollowed ? context.bc.elevated : context.bc.accent,
                                  foregroundColor: ch.isFollowed ? context.bc.accent : Colors.white,
                                  side: BorderSide(color: context.bc.accent),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BcTokens.rFull)),
                                ),
                                child: Text(ch.isFollowed ? 'Following' : 'Follow'),
                              ),
                            ],
                          ),
                          const SizedBox(height: BcTokens.s12),
                          Text(ch.latestPost, style: context.tt.bodyLarge),
                          if (ch.pollQuestion != null) ...[
                            const SizedBox(height: BcTokens.s12),
                            Container(
                              padding: const EdgeInsets.all(BcTokens.s12),
                              decoration: BoxDecoration(
                                color: context.bc.bg,
                                borderRadius: BorderRadius.circular(BcTokens.r12),
                                border: Border.all(color: context.bc.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('COMMUNITY POLL', style: context.tt.labelSmall?.copyWith(color: context.bc.accent)),
                                  const SizedBox(height: 4),
                                  Text(ch.pollQuestion!, style: context.tt.titleSmall),
                                  const SizedBox(height: 8),
                                  ...List.generate(ch.pollOptions.length, (idx) {
                                    final votes = ch.pollVotes[idx] + (_votedIndex == idx ? 1 : 0);
                                    final total = ch.pollVotes.fold<int>(0, (a, b) => a + b) + (_votedIndex != null ? 1 : 0);
                                    final ratio = total == 0 ? 0.0 : votes / total;
                                    return InkWell(
                                      onTap: () => setState(() => _votedIndex = idx),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(ch.pollOptions[idx], style: context.tt.bodySmall),
                                                Text('${(ratio * 100).round()}%', style: context.tt.labelSmall),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: ratio,
                                                minHeight: 6,
                                                backgroundColor: context.bc.border,
                                                valueColor: AlwaysStoppedAnimation(context.bc.accent),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: BcTokens.s12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('🔥 1.2k  💜 840  👏 420', style: context.tt.bodySmall),
                              Row(
                                children: [
                                  Icon(Icons.notifications_active_outlined, size: 16, color: context.bc.textSecondary),
                                  const SizedBox(width: 6),
                                  Text(ch.timestamp, style: context.tt.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
