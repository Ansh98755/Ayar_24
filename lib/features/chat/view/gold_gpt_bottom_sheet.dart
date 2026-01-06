import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ayar_app/features/chat/controller/gold_gpt_controller.dart';
import 'package:ayar_app/features/chat/model/gold_gpt_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class GoldGptBottomSheet extends ConsumerStatefulWidget {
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
  ConsumerState<GoldGptBottomSheet> createState() =>
      _GoldGptBottomSheetState();
}

class _GoldGptBottomSheetState extends ConsumerState<GoldGptBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showActions = true;
  String? _selectedImagePath;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSend(String value) {
    final text = value.trim();
    final imgPath = _selectedImagePath;
    
    if (text.isEmpty && imgPath == null) return;

    final controller = ref.read(goldGptControllerProvider.notifier);
    controller.sendMessage(text.isEmpty ? 'Image' : text, imagePath: imgPath);

    setState(() {
      _controller.clear();
      _selectedImagePath = null;
      _showActions = false;
    });
    _scrollToBottom();
  }

  Future<void> _pickImage(ImageSource source) async {
    // Check permissions
    PermissionStatus status;
    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
    }

    if (status.isGranted || status.isLimited) {
      try {
        final picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: source,
          imageQuality: 85,
          maxWidth: 1920,
          maxHeight: 1920,
        );
        if (image != null && mounted) {
          setState(() {
            _selectedImagePath = image.path;
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error picking image: $e'),
              backgroundColor: AyarTheme.danger,
            ),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Permission denied. Please enable in settings.',
            ),
            backgroundColor: AyarTheme.warning,
            action: SnackBarAction(
              label: 'Settings',
              onPressed: openAppSettings,
              textColor: AyarTheme.gold,
            ),
          ),
        );
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AyarTheme.charcoal,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Image',
                  style: AyarTheme.title.copyWith(
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ImagePickerOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                    _ImagePickerOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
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

  void _showChatHistory(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChatHistorySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(goldGptControllerProvider);

    // Listen to state changes to scroll when new messages arrive
    ref.listen<GoldGptState>(goldGptControllerProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showApiErrorDialog(context, message: next.errorMessage!);
          }
        });
      }
    });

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
                  onPressed: () {
                    ref.read(goldGptControllerProvider.notifier).clearChat();
                    setState(() => _showActions = true);
                  },
                  icon: const Icon(Icons.add_comment, color: Colors.white70),
                  tooltip: 'New Chat',
                ),
                IconButton(
                  onPressed: () => _showChatHistory(context),
                  icon: const Icon(Icons.history, color: Colors.white70),
                  tooltip: 'Chat History',
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
          ),
          if (_showActions && state.messages.isEmpty)
            _QuickActionPanel(onTap: _handleQuickAction),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: state.messages.isEmpty
                  ? const _EmptyChatPlaceholder()
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: state.messages.length,
                      padding: const EdgeInsets.only(bottom: 16),
                      itemBuilder: (context, index) {
                        final message = state.messages[index];
                        final showAvatar = message.isAssistant &&
                            (index == 0 ||
                                !state.messages[index - 1].isAssistant);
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
            onToggleActions: () =>
                setState(() => _showActions = !_showActions),
            onImagePicked: _showImagePickerOptions,
            selectedImagePath: _selectedImagePath,
            onRemoveImage: () => setState(() => _selectedImagePath = null),
            loading: state.loading,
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
    required this.onImagePicked,
    this.selectedImagePath,
    this.onRemoveImage,
    required this.loading,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onToggleActions;
  final VoidCallback onImagePicked;
  final String? selectedImagePath;
  final VoidCallback? onRemoveImage;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.08),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selectedImagePath != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                height: 120,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(selectedImagePath!),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white, size: 20),
                          onPressed: onRemoveImage,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _CircularButton(
                  icon: Icons.add,
                  tooltip: 'More actions',
                  onTap: onToggleActions,
                  enabled: !loading,
                  size: 40,
                ),
                const SizedBox(width: 8),
                _CircularButton(
                  icon: Icons.image_rounded,
                  tooltip: 'Add image',
                  onTap: onImagePicked,
                  enabled: !loading,
                  size: 40,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 100),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F2F2F),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            minLines: 1,
                            maxLines: 4,
                            enabled: !loading,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Message',
                              hintStyle: AyarTheme.hint.copyWith(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 15,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                            ),
                            style: AyarTheme.body.copyWith(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                            onSubmitted: loading ? null : onSubmitted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _CircularButton(
                  icon: Icons.send_rounded,
                  tooltip: 'Send message',
                  onTap: loading
                      ? null
                      : () => onSubmitted(controller.text),
                  enabled: !loading,
                  size: 40,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerOption extends StatelessWidget {
  const _ImagePickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AyarTheme.gold, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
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

class _CircularButton extends StatelessWidget {
  const _CircularButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.enabled = true,
    this.size = 40,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool enabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isSendButton = icon == Icons.send_rounded;
    
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(size / 2),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isSendButton
                  ? (enabled ? AyarTheme.gold : AyarTheme.gold.withOpacity(0.5))
                  : const Color(0xFF2F2F2F),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isSendButton
                  ? AyarTheme.charcoal
                  : Colors.white70,
              size: isSendButton ? 20 : 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.showAvatar});

  final ChatMessage message;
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
          mainAxisAlignment: message.isAssistant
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
              child: Column(
                crossAxisAlignment: message.isAssistant
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.only(
                        topLeft:
                            Radius.circular(message.isAssistant ? 12 : 24),
                        topRight:
                            Radius.circular(message.isAssistant ? 24 : 12),
                        bottomLeft: const Radius.circular(24),
                        bottomRight: const Radius.circular(24),
                      ),
                      border: Border.all(
                        color: message.isAssistant
                            ? Colors.white.withOpacity(0.08)
                            : Colors.transparent,
                      ),
                    ),
                    child: message.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white70,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (message.userImagePath != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(message.userImagePath!),
                                    width: 200,
                                    height: 200,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                if (message.content.isNotEmpty)
                                  const SizedBox(height: 8),
                              ],
                              if (message.content.isNotEmpty)
                                Text(
                                  message.content,
                                  style: AyarTheme.body.copyWith(
                                    color: textColor,
                                    fontWeight: message.isAssistant
                                        ? FontWeight.w500
                                        : FontWeight.w600,
                                  ),
                                ),
                              if (message.chart != null) ...[
                                const SizedBox(height: 12),
                                _ChartWidget(chart: message.chart!),
                              ],
                              if (message.image != null) ...[
                                const SizedBox(height: 12),
                                _ImageWidget(image: message.image!),
                              ],
                              if (message.search != null &&
                                  message.search!.results != null &&
                                  message.search!.results!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _SearchResultsWidget(
                                    search: message.search!),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
            if (!message.isAssistant) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _ChartWidget extends StatelessWidget {
  const _ChartWidget({required this.chart});

  final ChartDataDto chart;

  @override
  Widget build(BuildContext context) {
    if (chart.x == null || chart.y == null || chart.x!.isEmpty || chart.y!.isEmpty) {
      return const SizedBox.shrink();
    }

    final spots = List<FlSpot>.generate(
      chart.x!.length < chart.y!.length ? chart.x!.length : chart.y!.length,
      (index) => FlSpot(index.toDouble(), chart.y![index]),
    );

    if (spots.isEmpty) return const SizedBox.shrink();

    final minY = spots.map((e) => e.y).reduce((a, b) => a < b ? a : b) - 0.05;
    final maxY = spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) + 0.05;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chart.title != null)
            Text(
              chart.title!,
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minY: minY.clamp(0, double.infinity),
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.1),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            value.toStringAsFixed(1),
                            style: AyarTheme.hint.copyWith(
                              fontSize: 10,
                              color: Colors.white54,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 &&
                            value.toInt() < chart.x!.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              chart.x![value.toInt()],
                              style: AyarTheme.hint.copyWith(
                                fontSize: 9,
                                color: Colors.white54,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AyarTheme.gold,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AyarTheme.gold.withOpacity(0.1),
                    ),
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

class _ImageWidget extends StatelessWidget {
  const _ImageWidget({required this.image});

  final ImageDataDto image;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image.prompt != null)
            Text(
              'Generated: ${image.prompt}',
              style: AyarTheme.hint.copyWith(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          const SizedBox(height: 8),
          if (image.url != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                image.url!,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey.withOpacity(0.2),
                    child: Center(
                      child: Text(
                        'Failed to load image',
                        style: AyarTheme.hint.copyWith(color: Colors.white54),
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 200,
                    color: Colors.grey.withOpacity(0.2),
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        color: AyarTheme.gold,
                      ),
                    ),
                  );
                },
              ),
            )
          else if (image.base64 != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                base64Decode(image.base64!),
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey.withOpacity(0.2),
                    child: Center(
                      child: Text(
                        'Failed to load image',
                        style: AyarTheme.hint.copyWith(color: Colors.white54),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchResultsWidget extends StatelessWidget {
  const _SearchResultsWidget({required this.search});

  final SearchDataDto search;

  @override
  Widget build(BuildContext context) {
    if (search.results == null || search.results!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (search.query != null)
            Row(
              children: [
                const Icon(Icons.search, size: 16, color: Colors.white70),
                const SizedBox(width: 8),
                Text(
                  'Search: ${search.query}',
                  style: AyarTheme.hint.copyWith(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          ...search.results!.take(3).map((result) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: result.link != null
                    ? () {
                        // Could open in browser or webview
                        debugPrint('Open link: ${result.link}');
                      }
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (result.title != null)
                        Text(
                          result.title!,
                          style: AyarTheme.body.copyWith(
                            color: AyarTheme.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (result.snippet != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          result.snippet!,
                          style: AyarTheme.hint.copyWith(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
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
        children: _quickActions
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
    'What are today\'s gold prices in Kuwait?',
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

class _ChatHistorySheet extends ConsumerWidget {
  const _ChatHistorySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(goldGptControllerProvider);
    final controller = ref.read(goldGptControllerProvider.notifier);

    // Load history on first build
    if (!state.loadingHistory && state.chatHistory.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadChatHistory();
      });
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 500),
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Chat History',
                  style: AyarTheme.title.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
          ),
          if (state.loadingHistory)
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: AyarTheme.gold),
            )
          else if (state.chatHistory.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Text(
                'No chat history found',
                style: AyarTheme.body.copyWith(color: Colors.white54),
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: state.chatHistory.length,
                padding: const EdgeInsets.only(bottom: 20),
                itemBuilder: (context, index) {
                  final session = state.chatHistory[index];
                  // Check if session ID is valid
                  final isValidSession = session.sessionId.isNotEmpty &&
                      session.sessionId.toLowerCase() != 'null';
                  
                  return ListTile(
                    leading: const Icon(Icons.chat_bubble_outline,
                        color: AyarTheme.gold),
                    title: Text(
                      session.title ?? 'Chat Session',
                      style: AyarTheme.body.copyWith(
                        color: isValidSession ? Colors.white : Colors.white54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: session.timestamp != null
                        ? Text(
                            _formatTimestamp(session.timestamp!),
                            style: AyarTheme.hint.copyWith(
                              color: Colors.white54,
                            ),
                          )
                        : null,
                    enabled: isValidSession,
                    onTap: isValidSession
                        ? () {
                            Navigator.of(context).pop();
                            controller.loadChatSession(session.sessionId);
                          }
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          return '${difference.inMinutes} minutes ago';
        }
        return '${difference.inHours} hours ago';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return timestamp;
    }
  }
}

