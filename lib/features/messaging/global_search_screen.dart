import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 12: Global Search Screen
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _ctrl = TextEditingController();
  String _category = 'All';
  String _dateFilter = 'Anytime';
  final List<String> _recentSearches = ['Ananya', 'Design System', 'Architecture.pdf', 'Safety number'];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _ctrl.text.trim().toLowerCase();
    final people = BcMockData.contacts.where((c) => q.isEmpty || c.name.toLowerCase().contains(q)).toList();
    final chats = BcMockData.chats.where((c) => q.isEmpty || c.name.toLowerCase().contains(q) || c.lastMessage.toLowerCase().contains(q)).toList();

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Global Search')),
      body: BcResponsiveCenter(
        maxWidth: 720,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s8, BcTokens.s16, BcTokens.s8),
              child: BcSearchField(
                controller: _ctrl,
                hint: 'Search people, messages, media, documents...',
                onChanged: (_) => setState(() {}),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s4),
              child: Row(
                children: [
                  ...['All', 'People', 'Messages', 'Media', 'Documents'].map((cat) {
                    final sel = _category == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: sel,
                        onSelected: (_) => setState(() => _category = cat),
                        selectedColor: context.bc.accent.withValues(alpha: 0.2),
                      ),
                    );
                  }),
                  PopupMenuButton<String>(
                    initialValue: _dateFilter,
                    onSelected: (v) => setState(() => _dateFilter = v),
                    itemBuilder: (_) => ['Anytime', 'Today', 'Past 7 Days', 'Past 30 Days']
                        .map((d) => PopupMenuItem(value: d, child: Text(d)))
                        .toList(),
                    child: Chip(
                      avatar: const Icon(Icons.calendar_today_rounded, size: 14),
                      label: Text(_dateFilter),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: (people.isEmpty && chats.isEmpty)
                  ? BcStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No results for "$q"',
                      message: 'Try searching a different keyword or adjust the date filter.',
                      actionLabel: 'Clear Search',
                      onAction: () => setState(() => _ctrl.clear()),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(BcTokens.s16),
                      children: [
                        if (q.isEmpty) ...[
                          Text('RECENT SEARCHES', style: context.tt.labelSmall),
                          const SizedBox(height: BcTokens.s8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _recentSearches
                                .map((s) => ActionChip(
                                      avatar: const Icon(Icons.history_rounded, size: 15),
                                      label: Text(s),
                                      onPressed: () => setState(() => _ctrl.text = s),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: BcTokens.s24),
                        ],
                        if ((_category == 'All' || _category == 'People') && people.isNotEmpty) ...[
                          Text('PEOPLE', style: context.tt.labelSmall),
                          const SizedBox(height: BcTokens.s8),
                          ...people.take(3).map((p) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: BcSectionCard(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      BcAvatar(name: p.name, color: p.color, radius: 20, isOnline: p.isOnline),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(p.name, style: context.tt.titleSmall),
                                            Text(p.username, style: context.tt.bodySmall),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                          const SizedBox(height: BcTokens.s16),
                        ],
                        if ((_category == 'All' || _category == 'Messages') && chats.isNotEmpty) ...[
                          Text('CONVERSATIONS & MESSAGES', style: context.tt.labelSmall),
                          const SizedBox(height: BcTokens.s8),
                          ...chats.map((c) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: BcSectionCard(
                                  padding: const EdgeInsets.all(12),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: BcAvatar(name: c.name, color: c.avatarColor, radius: 20),
                                    title: Text(c.name, style: context.tt.titleSmall),
                                    subtitle: Text(c.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    trailing: Text(c.timestamp, style: context.tt.bodySmall),
                                  ),
                                ),
                              )),
                        ],
                        if (_category == 'Media' || _category == 'Documents') ...[
                          Text(_category.toUpperCase(), style: context.tt.labelSmall),
                          const SizedBox(height: BcTokens.s8),
                          BcSectionCard(
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: context.bc.accent.withValues(alpha: 0.16),
                                child: Icon(
                                  _category == 'Media' ? Icons.photo_rounded : Icons.description_rounded,
                                  color: context.bc.accent,
                                ),
                              ),
                              title: Text(_category == 'Media' ? 'Design_System_Showcase.png' : 'BharatChat_Security_Spec.pdf'),
                              subtitle: const Text('Shared by Ananya Verma • Yesterday'),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
