import 'dart:async';

import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class GoldGptBottomSheet extends StatefulWidget {
  const GoldGptBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _SheetWrapper(child: GoldGptBottomSheet()),
    );
  }

  @override
  State<GoldGptBottomSheet> createState() => _GoldGptBottomSheetState();
}

class _GoldGptBottomSheetState extends State<GoldGptBottomSheet> {
  final List<_ChatMessage> _messages = <_ChatMessage>[];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showActions = true;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSend([String? value]) {
    final text = (value ?? _controller.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage.user(text));
      _controller.clear();
      _showActions = false;
    });
    _scrollToBottom();
    _scheduleAssistantResponse(text);
  }

  void _scheduleAssistantResponse(String prompt) {
    Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      final reply = _AiResponseBuilder.build(prompt);
      setState(() => _messages.add(_ChatMessage.assistant(reply)));
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _handleQuickAction(_QuickAction action) {
    _handleSend(action.prompt);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
            child: Row(
              children: [
                Image.asset('assets/icons/gold_gpt_icon.png', height: 44),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to',
                      style: AyarTheme.hint.copyWith(color: Colors.white70),
                    ),
                    Text(
                      'GoldGPT',
                      style: AyarTheme.title.copyWith(
                        letterSpacing: 1.2,
                        color: AyarTheme.gold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
          ),
          if (_showActions) _QuickActionPanel(onTap: _handleQuickAction),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child:
                  _messages.isEmpty
                      ? const _EmptyChatPlaceholder()
                      : ListView.builder(
                        controller: _scrollController,
                        itemCount: _messages.length,
                        padding: const EdgeInsets.only(bottom: 16),
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final showAvatar =
                              message.isAssistant &&
                              (index == 0 || !_messages[index - 1].isAssistant);
                          return _ChatBubble(
                            message: message,
                            showAvatar: showAvatar,
                          );
                        },
                      ),
            ),
          ),
          _ChatComposer(
            controller: _controller,
            onSubmitted: _handleSend,
            onToggleActions: () => setState(() => _showActions = !_showActions),
          ),
        ],
      ),
    );
  }
}

class _SheetWrapper extends StatelessWidget {
  const _SheetWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 720),
        decoration: BoxDecoration(
          color: AyarTheme.charcoal,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        ),
        child: child,
      ),
    );
  }
}

class _ChatComposer extends StatelessWidget {
  const _ChatComposer({
    required this.controller,
    required this.onSubmitted,
    required this.onToggleActions,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onToggleActions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF232223),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Ask me anything about precious metals!...',
                ),
                style: AyarTheme.body.copyWith(color: Colors.white),
                onSubmitted: onSubmitted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _CircularButton(
            icon: Icons.add,
            tooltip: 'More actions',
            onTap: onToggleActions,
          ),
          const SizedBox(width: 8),
          _CircularButton(
            icon: Icons.send_rounded,
            tooltip: 'Send message',
            onTap: () => onSubmitted(controller.text),
          ),
        ],
      ),
    );
  }
}

class _CircularButton extends StatelessWidget {
  const _CircularButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AyarTheme.gold,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, color: AyarTheme.charcoal),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.showAvatar});

  final _ChatMessage message;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final alignment =
        message.isAssistant ? Alignment.centerLeft : Alignment.centerRight;
    final background =
        message.isAssistant ? const Color(0xFF2D2B2A) : AyarTheme.gold;
    final textColor = message.isAssistant ? Colors.white : AyarTheme.charcoal;

    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment:
              message.isAssistant
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.isAssistant)
              AnimatedOpacity(
                duration: AyarDurations.fast,
                opacity: showAvatar ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Image.asset(
                    'assets/icons/gold_gpt_icon.png',
                    height: 32,
                  ),
                ),
              ),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(message.isAssistant ? 12 : 24),
                    topRight: Radius.circular(message.isAssistant ? 24 : 12),
                    bottomLeft: const Radius.circular(24),
                    bottomRight: const Radius.circular(24),
                  ),
                  border: Border.all(
                    color:
                        message.isAssistant
                            ? Colors.white.withOpacity(0.08)
                            : Colors.transparent,
                  ),
                ),
                child: Text(
                  message.text,
                  style: AyarTheme.body.copyWith(
                    color: textColor,
                    fontWeight:
                        message.isAssistant ? FontWeight.w500 : FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (!message.isAssistant) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _QuickActionPanel extends StatelessWidget {
  const _QuickActionPanel({required this.onTap});

  final ValueChanged<_QuickAction> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children:
            _quickActions
                .map(
                  (action) =>
                      _ActionPill(action: action, onTap: () => onTap(action)),
                )
                .toList(),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.action, required this.onTap});

  final _QuickAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          color: const Color(0xFF2F2C2B),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(action.emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Text(
              action.label,
              style: AyarTheme.body.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChatPlaceholder extends StatelessWidget {
  const _EmptyChatPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(
          'Ask a question or pick a quick action to get started.',
          textAlign: TextAlign.center,
          style: AyarTheme.body.copyWith(color: Colors.white54),
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage._(this.text, this.isAssistant);

  final String text;
  final bool isAssistant;

  factory _ChatMessage.user(String text) => _ChatMessage._(text, false);
  factory _ChatMessage.assistant(String text) => _ChatMessage._(text, true);
}

class _QuickAction {
  const _QuickAction(this.label, this.emoji, this.prompt);

  final String label;
  final String emoji;
  final String prompt;
}

const List<_QuickAction> _quickActions = [
  _QuickAction(
    'Get Current Gold Prices',
    '📈',
    'What are today’s gold prices in Kuwait?',
  ),
  _QuickAction(
    'Investment Advice',
    '💰',
    'Is now a good time to invest in gold?',
  ),
  _QuickAction(
    'Generate AI Images',
    '🖼️',
    'Create an AI image of modern gold bangles.',
  ),
  _QuickAction(
    'Browse Products',
    '🏅',
    'Show me trending gold products from Ayar.',
  ),
];

class _AiResponseBuilder {
  static String build(String prompt) {
    final normalized = prompt.toLowerCase();
    if (normalized.contains('price')) {
      return 'Today’s spot price is 18K: 17.380 KWD/gm, 21K: 22.540 KWD/gm. Gold prices update every 15 seconds.';
    }
    if (normalized.contains('invest')) {
      return 'Diversifying 10-15% of your portfolio into gold helps hedge inflation. Consider setting price alerts via Ayar app.';
    }
    if (normalized.contains('image')) {
      return 'Generating a modern AI render of gold bangles… check your design board shortly!';
    }
    if (normalized.contains('product') || normalized.contains('browse')) {
      return 'Recommended now: Pearl Bangles 18K, Classic Earrings 22K, and Ayar limited-edition pendants.';
    }
    return 'I’m here to help with gold prices, investments, and Ayar products. Ask me anything!';
  }
}
