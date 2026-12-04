import 'package:flutter/material.dart';

import '../ai/ai_context.dart';
import '../ai/ai_service.dart';
import '../ai/local_advisor.dart';
import '../data/app_data.dart';
import '../data/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_diagnostics_sheet.dart';

/// Chat dengan asisten keuangan AI yang membaca data kas pengguna.
class AiAssistantScreen extends StatefulWidget {
  /// Pertanyaan yang langsung dikirim saat layar dibuka (opsional).
  final String? initialQuestion;

  const AiAssistantScreen({super.key, this.initialQuestion});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  static const _suggestions = [
    'Bagaimana kas saya bulan ini?',
    'Pengeluaran apa yang paling besar?',
    'Amankah ambil gaji pemilik sekarang?',
    'Bagaimana mempercepat target menabung?',
  ];

  // Hanya sebagian riwayat yang dikirim ke AI agar hemat token.
  static const _maxHistory = 12;

  final _messages = <AiMessage>[];
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _loading = false;

  // Teks jawaban yang sedang mengalir (streaming).
  String? _streaming;

  // Error tidak disimpan di _messages supaya tidak ikut terkirim ke AI
  // sebagai riwayat percakapan.
  String? _error;
  bool _errorDiagnosable = false;

  // Penanda permintaan aktif; hasil permintaan lama diabaikan.
  int _runId = 0;

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuestion;
    if (q != null && q.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(q));
    }
  }

  @override
  void dispose() {
    _runId++; // hentikan stream yang masih berjalan
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  void _send(String raw) {
    final text = raw.trim();
    if (text.isEmpty || _loading) return;

    setState(() {
      _messages.add(AiMessage(fromUser: true, text: text));
      _controller.clear();
    });
    _run();
  }

  /// Mengirim ulang pertanyaan terakhir setelah error.
  void _retry() {
    if (_loading || _messages.isEmpty || !_messages.last.fromUser) return;
    _run();
  }

  /// Menghentikan permintaan yang sedang berjalan. Jawaban yang sudah
  /// sempat tampil tetap disimpan.
  void _stop() {
    if (!_loading) return;
    _runId++; // hasil permintaan lama diabaikan
    final partial = _streaming;
    setState(() {
      if (partial != null && partial.trim().isNotEmpty) {
        _messages.add(AiMessage(fromUser: false, text: partial));
      } else {
        _error = 'Dihentikan. Tekan Coba lagi untuk kirim ulang.';
      }
      _streaming = null;
      _loading = false;
    });
  }

  /// Jawaban dari data perangkat ketika AI online tidak tersedia.
  void _answerOffline() {
    if (_loading || _messages.isEmpty || !_messages.last.fromUser) return;
    final reply = LocalAdvisor.answer(appData, _messages.last.text);
    setState(() {
      _messages.add(
        AiMessage(
          fromUser: false,
          text: '${LocalAdvisor.offlineLabel}, dihitung dari datamu sendiri:\n$reply',
        ),
      );
      _error = null;
    });
    _scrollToEnd();
  }

  Future<void> _run() async {
    if (!appSettings.aiEnabled) {
      _answerOffline();
      return;
    }
    final myRun = ++_runId;

    setState(() {
      _loading = true;
      _error = null;
      _streaming = null;
    });
    _scrollToEnd();

    try {
      final history = _messages.length > _maxHistory
          ? _messages.sublist(_messages.length - _maxHistory)
          : List<AiMessage>.from(_messages);

      // Data dibaca ulang tiap pesan supaya jawaban selalu pakai angka terbaru.
      final stream = AiService.instance.chatStream(
        history: history,
        systemInstruction:
            '$kAssistantSystemPrompt\n\n${buildFinancialContext(appData)}',
      );

      var reply = '';
      await for (final partial in stream) {
        if (!mounted || myRun != _runId) return; // membatalkan stream
        reply = partial;
        setState(() => _streaming = AiService.tidy(partial));
        _scrollToEnd();
      }

      if (!mounted || myRun != _runId) return;
      setState(() {
        _messages.add(AiMessage(fromUser: false, text: AiService.tidy(reply)));
        _streaming = null;
      });
    } on AiException catch (e) {
      if (!mounted || myRun != _runId) return;
      setState(() {
        _error = e.message;
        _errorDiagnosable = e.diagnosable;
        _streaming = null;
      });
    } catch (_) {
      if (!mounted || myRun != _runId) return;
      setState(() {
        _error = 'Terjadi kendala saat menghubungi AI. Coba lagi sebentar.';
        _streaming = null;
      });
    } finally {
      if (mounted && myRun == _runId) setState(() => _loading = false);
      _scrollToEnd();
    }
  }

  bool get _hasTail => _loading || _error != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten AI'),
        actions: [
          IconButton(
            tooltip: 'Diagnosa AI',
            icon: const Icon(Icons.monitor_heart_outlined),
            onPressed: () => showAiDiagnostics(context),
          ),
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: 'Percakapan baru',
              icon: const Icon(Icons.refresh),
              onPressed: () {
                _runId++; // batalkan permintaan yang sedang berjalan
                setState(() {
                  _messages.clear();
                  _streaming = null;
                  _error = null;
                  _loading = false;
                });
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? _Welcome(onPick: _send, suggestions: _suggestions)
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: _messages.length + (_hasTail ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (i < _messages.length) {
                          return _Bubble(message: _messages[i]);
                        }
                        if (_streaming != null) {
                          return _Bubble(
                            message:
                                AiMessage(fromUser: false, text: _streaming!),
                          );
                        }
                        if (_error != null) {
                          return _ErrorBubble(
                            message: _error!,
                            onRetry: _retry,
                            onOffline: _answerOffline,
                            onDiagnose: _errorDiagnosable
                                ? () => showAiDiagnostics(context)
                                : null,
                          );
                        }
                        return const _TypingBubble();
                      },
                    ),
            ),
            _InputBar(
              controller: _controller,
              enabled: !_loading,
              onSend: () => _send(_controller.text),
              onStop: _stop,
            ),
          ],
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onPick;

  const _Welcome({required this.suggestions, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [pal.heroStart, pal.heroEnd],
                  ),
                  boxShadow: pal.softShadow,
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 14),
              Text('Tanya soal kas usahamu', style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(
                'Jawabannya dihitung dari transaksi, utang, dan target yang kamu catat di Flunds.',
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final s in suggestions)
                    ActionChip(
                      label: Text(s, style: const TextStyle(fontSize: 12.5)),
                      onPressed: () => onPick(s),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final AiMessage message;

  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final isUser = message.fromUser;
    final maxWidth = (MediaQuery.sizeOf(context).width * 0.82).clamp(0.0, 560.0).toDouble();

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          color: isUser ? pal.primary : pal.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 5),
            bottomRight: Radius.circular(isUser ? 5 : 20),
          ),
          border: isUser ? null : Border.all(color: pal.line),
          boxShadow: isUser ? const [] : pal.softShadow,
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(fontSize: 14, height: 1.45, color: isUser ? pal.onPrimary : pal.text),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: pal.line),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 10),
            _TypingLabel(),
          ],
        ),
      ),
    );
  }
}

class _TypingLabel extends StatelessWidget {
  const _TypingLabel();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AiService.instance.status,
      builder: (_, value, _) => Text(
        value ?? 'Menganalisis',
        style: TextStyle(fontSize: 12.5, color: context.pal.muted),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;
  final VoidCallback onStop;

  const _InputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
      decoration: BoxDecoration(
        color: pal.surface,
        border: Border(top: BorderSide(color: pal.line)),
        boxShadow: pal.isDark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 500,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Tulis pertanyaan',
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
              IconButton.filled(
                tooltip: enabled ? 'Kirim' : 'Hentikan',
                onPressed: enabled ? onSend : onStop,
                style: IconButton.styleFrom(
                  backgroundColor: pal.accent,
                  foregroundColor: pal.onAccent,
                ),
                icon: Icon(enabled ? Icons.arrow_upward_rounded : Icons.stop_rounded),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 8),
            child: Text(
              'Jawaban AI bisa keliru. Bukan nasihat keuangan, pajak, atau hukum.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBubble extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onOffline;
  final VoidCallback? onDiagnose;

  const _ErrorBubble({
    required this.message,
    required this.onRetry,
    required this.onOffline,
    this.onDiagnose,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
        constraints: const BoxConstraints(maxWidth: 560),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: pal.expense.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: TextStyle(fontSize: 13.5, height: 1.45, color: pal.expense)),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Coba lagi'),
                ),
                TextButton.icon(
                  onPressed: onOffline,
                  style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
                  icon: const Icon(Icons.insights_outlined, size: 16),
                  label: const Text('Jawab dari datamu'),
                ),
                if (onDiagnose != null)
                  TextButton.icon(
                    onPressed: onDiagnose,
                    style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
                    icon: const Icon(Icons.monitor_heart_outlined, size: 16),
                    label: const Text('Diagnosa'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
