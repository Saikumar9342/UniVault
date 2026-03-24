import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/record_model.dart';
import '../../providers/gemini_provider.dart';
import '../../providers/records_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_appbar.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final _ctrl           = TextEditingController();
  final _scrollCtrl     = ScrollController();
  bool   _contextLoaded = false;

  // Quick prompts
  static const _quickPrompts = [
    '📊 Summarize my spending',
    '📌 Upcoming expiries',
    '💡 Saving tips',
    '🧮 Budget analysis',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _buildContext(List<RecordModel> records) {
    if (_contextLoaded) return;
    _contextLoaded = true;
  }

  Future<void> _send([String? override]) async {
    final text = override ?? _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    await ref.read(geminiChatProvider.notifier).sendMessage(text);
    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve:    Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState  = ref.watch(geminiChatProvider);
    final messages   = chatState.value ?? [];
    final isThinking = chatState.isLoading;

    ref.watch(recordsProvider).whenData((r) => _buildContext(r));

    return Scaffold(
      appBar: const CustomAppBar(title: 'AI Assistant'),
      body: Column(
        children: [
          // Quick prompts
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding, vertical: 6,
              ),
              children: _quickPrompts.map((p) => GestureDetector(
                onTap: () => _send(p),
                child: Container(
                  margin:  const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    border:       Border.all(color: AppColors.grey300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(p, style: const TextStyle(fontSize: 13)),
                ),
              )).toList(),
            ),
          ),

          // Messages
          Expanded(
            child: messages.isEmpty
                ? _EmptyChat()
                : ListView.builder(
                    controller:  _scrollCtrl,
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    itemCount:   messages.length + (isThinking ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (isThinking && i == messages.length) {
                        return const _ThinkingBubble();
                      }
                      return _MessageBubble(message: messages[i]);
                    },
                  ),
          ),

          // Input
          Container(
            padding: EdgeInsets.only(
              left:   AppSpacing.screenPadding,
              right:  AppSpacing.screenPadding,
              top:    AppSpacing.sm,
              bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color:      Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset:     const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller:     _ctrl,
                    maxLines:       null,
                    keyboardType:   TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Ask me anything...',
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: isThinking ? null : _send,
                  style: FilledButton.styleFrom(
                    shape:   const CircleBorder(),
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Icon(Icons.send_rounded, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.auto_awesome_rounded,
                  color: Theme.of(context).colorScheme.onPrimary, size: 40),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('UniVault AI',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Ask me about your finances,\ndocuments, or budgets!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: message.content));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Copied!')),
          );
        },
        child: Container(
          margin: EdgeInsets.only(
            bottom:  AppSpacing.sm,
            left:  isUser ? 60 : 0,
            right: isUser ? 0  : 60,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isUser ? AppColors.primary : Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(12),
            border: isUser ? null : Border.all(
              color: Theme.of(context).dividerColor,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isUser)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '✨ UniVault AI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              Text(
                message.content,
                style: TextStyle(
                  color:  isUser ? Colors.white : null,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppFormatters.dateMedium(message.timestamp),
                style: TextStyle(
                  fontSize: 10,
                  color: isUser
                      ? Colors.white.withValues(alpha: 0.6)
                      : AppColors.grey400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin:  const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color:        Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary,
                ),
              ),
              SizedBox(width: 8),
              Text('Thinking...', style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
      );
}
