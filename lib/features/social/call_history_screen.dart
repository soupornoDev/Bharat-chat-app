import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../calling/video_call_screen.dart';
import '../calling/voice_call_screen.dart';

/// SCREEN 18: Call History Screen
class CallHistoryScreen extends StatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final calls = BcMockData.callHistory.where((c) {
      if (_filter == 'Missed') return c.direction == CallDirection.missed;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: context.bc.bg,
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s16, BcTokens.s16, BcTokens.s8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Calls', style: context.tt.headlineMedium),
                    Row(
                      children: ['All', 'Missed'].map((f) {
                        final sel = _filter == f;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: sel,
                            onSelected: (_) => setState(() => _filter = f),
                            selectedColor: context.bc.accent.withValues(alpha: 0.2),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: calls.isEmpty
                    ? const BcStateView(
                        icon: Icons.call_outlined,
                        title: 'No missed calls',
                        message: 'All encrypted voice and video calls are listed here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(BcTokens.s16),
                        itemCount: calls.length,
                        separatorBuilder: (context, index) => const SizedBox(height: BcTokens.s8),
                        itemBuilder: (context, i) {
                          final call = calls[i];
                          final isMissed = call.direction == CallDirection.missed;
                          return BcSectionCard(
                            padding: const EdgeInsets.all(BcTokens.s12),
                            child: Row(
                              children: [
                                BcAvatar(name: call.contactName, color: call.avatarColor, radius: 22),
                                const SizedBox(width: BcTokens.s12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        call.contactName,
                                        style: context.tt.titleMedium?.copyWith(
                                          color: isMissed ? BcTokens.error : context.bc.textPrimary,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Icon(
                                            call.direction == CallDirection.outgoing
                                                ? Icons.call_made_rounded
                                                : (isMissed ? Icons.call_missed_rounded : Icons.call_received_rounded),
                                            size: 14,
                                            color: isMissed ? BcTokens.error : BcTokens.success,
                                          ),
                                          const SizedBox(width: 6),
                                          Text('${call.timestamp} • ${call.duration}', style: context.tt.bodySmall),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    call.type == CallType.video ? Icons.videocam_rounded : Icons.call_rounded,
                                    color: context.bc.accent,
                                  ),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => call.type == CallType.video
                                          ? VideoCallScreen(contactName: call.contactName, avatarColor: call.avatarColor)
                                          : VoiceCallScreen(contactName: call.contactName, avatarColor: call.avatarColor),
                                    ),
                                  ),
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
