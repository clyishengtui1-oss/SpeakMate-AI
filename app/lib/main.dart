import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const SpeakMateApp());

const blue = Color(0xFF365CF5);
const ink = Color(0xFF172033);
const muted = Color(0xFF788398);
const canvas = Color(0xFFF6F7FB);

class SpeakMateApp extends StatelessWidget {
  const SpeakMateApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SpeakMate AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: blue),
          scaffoldBackgroundColor: canvas,
          appBarTheme: const AppBarTheme(
            backgroundColor: canvas,
            foregroundColor: ink,
            elevation: 0,
            centerTitle: false,
          ),
        ),
        home: const HomePage(),
      );
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isUser, this.note});
  final String text;
  final bool isUser;
  final String? note;

  Map<String, dynamic> toJson() => {
        'text': text,
        'isUser': isUser,
        'note': note,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'] as String? ?? '',
        isUser: json['isUser'] as bool? ?? false,
        note: json['note'] as String?,
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _speech = stt.SpeechToText();
  final _tts = FlutterTts();

  List<ChatMessage> _messages = [];
  List<String> _words = [];
  final List<String> _scenarios = ['日常交流', '旅行出行', '餐厅点餐', '校园生活', '求职面试'];
  String _scenario = '日常交流';
  String _status = '正在准备语音功能…';
  bool _speechReady = false;
  bool _listening = false;
  bool _speaking = false;
  bool _busy = false;
  String _lastSubmittedSpeech = '';
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _initSpeech();
    _initTts();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMessages = prefs.getStringList('chat_history') ?? [];
    final savedWords = prefs.getStringList('saved_words') ?? [];
    if (!mounted) return;
    setState(() {
      _words = savedWords;
      _messages = savedMessages
          .map((item) {
            try {
              return ChatMessage.fromJson(
                Map<String, dynamic>.from(jsonDecode(item) as Map),
              );
            } catch (_) {
              return null;
            }
          })
          .whereType<ChatMessage>()
          .toList();
      if (_messages.isEmpty) {
        _messages = [
          const ChatMessage(
            text: 'Hi! 我们开始练习吧。你可以打字，也可以点击麦克风说英语。',
            isUser: false,
          )
        ];
      }
    });
    _jumpToBottom();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'chat_history',
      _messages.take(100).map((m) => jsonEncode(m.toJson())).toList(),
    );
    await prefs.setStringList('saved_words', _words);
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          setState(() {
            _listening = status == 'listening';
            if (status == 'notListening' && !_busy) {
              _status = '点击麦克风开始说话';
            }
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _status = '语音识别暂不可用，请检查麦克风权限或系统语音服务';
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _speechReady = available;
        _status = available ? '点击麦克风开始说话' : '当前设备暂不支持语音识别';
      });
    } catch (_) {
      if (mounted) setState(() => _status = '语音功能初始化失败，可先使用文字练习');
    }
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.46);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      _tts.setStartHandler(() {
        if (mounted) setState(() => _speaking = true);
      });
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setErrorHandler((_) {
        if (mounted) setState(() => _speaking = false);
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _listen() async {
    if (_busy) return;
    if (_speaking) {
      await _tts.stop();
      if (mounted) setState(() => _speaking = false);
    }
    if (!_speechReady) {
      await _initSpeech();
      if (!_speechReady) {
        _showMessage('请在手机设置中允许麦克风权限，并确认已安装系统语音识别服务。');
        return;
      }
    }
    if (_listening) {
      await _speech.stop();
      return;
    }
    _lastSubmittedSpeech = '';
    setState(() => _status = '正在聆听，请开始说英语…');
    try {
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          final recognized = result.recognizedWords.trim();
          if (result.finalResult && recognized.isNotEmpty &&
              recognized != _lastSubmittedSpeech && !_busy) {
            _lastSubmittedSpeech = recognized;
            _input.text = recognized;
            _speech.stop();
            _send();
          }
        },
        localeId: 'en_US',
        listenFor: const Duration(seconds: 35),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        cancelOnError: true,
      );
    } catch (_) {
      if (mounted) setState(() => _status = '无法启动麦克风，请检查权限');
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    _input.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _busy = true;
      _status = '练习教练正在整理反馈…';
    });
    _jumpToBottom();
    final reply = _coachReply(text, _scenario);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    setState(() {
      _messages.add(ChatMessage(text: reply.$1, isUser: false, note: reply.$2));
      _busy = false;
      _status = '点击麦克风开始说话';
    });
    await _save();
    _jumpToBottom();
    await _speak(reply.$1);
  }

  (String, String?) _coachReply(String input, String scenario) {
    final lower = input.trim().toLowerCase();
    final words = lower
        .replaceAll(RegExp(r"[^a-z' ]"), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    String? correction;
    String? explanation;

    if (RegExp(r'\bi am agree\b').hasMatch(lower)) {
      correction = 'I agree.';
      explanation = '“agree”是动词，不需要在前面加 am。';
    } else if (RegExp(r'\bi very like\b').hasMatch(lower)) {
      correction = 'I really like it.';
      explanation = '表达“非常喜欢”可以说 really like。';
    } else if (RegExp(r'\bhe go\b').hasMatch(lower)) {
      correction = 'He goes…';
      explanation = '一般现在时中，he / she / it 后面的动词通常加 -s。';
    } else if (RegExp(r'\bshe go\b').hasMatch(lower)) {
      correction = 'She goes…';
      explanation = '一般现在时中，he / she / it 后面的动词通常加 -s。';
    } else if (RegExp(r'\byesterday i go\b').hasMatch(lower)) {
      correction = 'Yesterday, I went…';
      explanation = 'yesterday 表示过去，go 的过去式是 went。';
    } else if (RegExp(r'\bi have \d+ years old\b').hasMatch(lower)) {
      correction = 'I am … years old.';
      explanation = '英语表达年龄使用 be 动词，不用 have。';
    } else if (lower.contains('how to say')) {
      return ('You can tell me the Chinese meaning. I will help you say it naturally in English.', '你可以把想表达的中文告诉我。');
    }

    if (correction != null) {
      return (
        'Good try! 更自然的表达是：$correction\n\nLet’s try one more sentence. Can you say it again?',
        explanation
      );
    }
    if (words.length <= 2) {
      return (
        'Nice! Could you tell me a little more? Try to make a complete sentence.',
        '小提示：试着补充时间、地点或原因，让句子更完整。'
      );
    }

    switch (scenario) {
      case '旅行出行':
        return ('That sounds exciting! What place would you like to visit, and why?', '旅行表达：可以用 “I would like to visit…” 介绍目的地。');
      case '餐厅点餐':
        return ('Great! What would you like to order? You can also ask, “What do you recommend?”', '点餐常用句：“I’d like…” 表示“我想要……”。');
      case '校园生活':
        return ('Interesting! What is your favorite subject, and what do you like about it?', '校园表达：可以用 “My favorite subject is…” 开始回答。');
      case '求职面试':
        return ('Thank you for sharing. Could you give me a specific example to support your answer?', '面试表达：回答时可以补充一个具体经历或例子。');
      default:
        if (lower.contains('hello') || lower.contains('hi ')) {
          return ('Hello! It is nice to talk with you. How was your day?', '日常交流：可以用 “How was your day?” 继续聊天。');
        }
        if (lower.contains('thank')) {
          return ('You’re welcome! What else would you like to talk about?', '“You’re welcome.” 是回应感谢的自然表达。');
        }
        if (lower.contains('because')) {
          return ('Good use of “because”! Can you tell me one more reason?', '你已经在尝试表达原因了，可以继续补充细节。');
        }
        return ('I see! That’s interesting. Could you tell me more about it?', '表达建议：可以继续补充一个细节，让对话更自然。');
    }
  }

  Future<void> _speak(String text) async {
    try {
      await _tts.stop();
      await _tts.setLanguage('en-US');
      final englishOnly = text
          .replaceAll(RegExp(r'\n+'), '. ')
          .replaceAll(RegExp(r'[\u4e00-\u9fff]+'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (englishOnly.isNotEmpty) await _tts.speak(englishOnly);
    } catch (_) {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _saveWord(String word) async {
    final candidate = word.toLowerCase().replaceAll(RegExp(r'[^a-z\- ]'), '').trim();
    if (candidate.isEmpty) return;
    final first = candidate.split(' ').first;
    if (first.length < 2) return;
    if (_words.contains(first)) {
      _showMessage('这个单词已经在生词本里了');
      return;
    }
    setState(() => _words.insert(0, first));
    await _save();
    _showMessage('已收藏：$first');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _chooseScenario(String value) {
    setState(() {
      _scenario = value;
      _tab = 0;
      _messages.add(ChatMessage(
        text: 'Let’s practice $value. Please introduce yourself or tell me what you want to do.',
        isUser: false,
        note: '已切换到$value场景。试着用英语回答。',
      ));
    });
    _save();
    _jumpToBottom();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SpeakMate', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              Text('免费英语口语练习', style: TextStyle(fontSize: 11, color: muted, fontWeight: FontWeight.w400)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: '清空对话',
              onPressed: _confirmClear,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _tab == 0 ? _practicePage() : _wordsPage(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (value) => setState(() => _tab = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.mic_none_rounded), selectedIcon: Icon(Icons.mic_rounded), label: '口语练习'),
            NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book_rounded), label: '生词本'),
          ],
        ),
      );

  Widget _practicePage() => Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              scrollDirection: Axis.horizontal,
              itemCount: _scenarios.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _scenarios[index];
                final selected = item == _scenario;
                return ChoiceChip(
                  label: Text(item),
                  selected: selected,
                  onSelected: (_) => _chooseScenario(item),
                  selectedColor: const Color(0xFFE8EDFF),
                  side: BorderSide(color: selected ? blue : const Color(0xFFE5E8F0)),
                  labelStyle: TextStyle(
                    color: selected ? blue : ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _bubble(_messages[index]),
            ),
          ),
          _voicePanel(),
        ],
      );

  Widget _bubble(ChatMessage message) => Align(
        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .82),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: message.isUser ? blue : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: message.isUser ? null : Border.all(color: const Color(0xFFE9ECF2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: message.isUser ? Colors.white : ink,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              if (!message.isUser && message.note != null) ...[
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F4FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '学习提示：${message.note}',
                    style: const TextStyle(color: Color(0xFF42568D), fontSize: 12, height: 1.4),
                  ),
                ),
              ],
              if (!message.isUser) ...[
                const SizedBox(height: 5),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 30),
                      onPressed: () => _speak(message.text),
                      icon: const Icon(Icons.volume_up_outlined, size: 19, color: muted),
                      tooltip: '朗读英语',
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 30),
                      onPressed: () => _saveWord(message.text),
                      icon: const Icon(Icons.bookmark_add_outlined, size: 19, color: muted),
                      tooltip: '收藏句子中的单词',
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );

  Widget _voicePanel() => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE9ECF2))),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: '输入英语，或点击麦克风说话',
                      hintStyle: const TextStyle(fontSize: 13, color: muted),
                      filled: true,
                      fillColor: canvas,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _busy ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                  style: IconButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _status,
                    style: const TextStyle(fontSize: 11, color: muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_speaking)
                  TextButton.icon(
                    onPressed: () async {
                      await _tts.stop();
                      if (mounted) setState(() => _speaking = false);
                    },
                    icon: const Icon(Icons.stop_rounded, size: 17),
                    label: const Text('停止朗读'),
                  )
                else
                  FilledButton.icon(
                    onPressed: _busy ? null : _listen,
                    icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
                    label: Text(_listening ? '停止录音' : '开始说话'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _listening ? const Color(0xFFE5484D) : blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _wordsPage() => _words.isEmpty
      ? const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, size: 48, color: Color(0xFFB7C0D1)),
              SizedBox(height: 12),
              Text('还没有收藏内容', style: TextStyle(color: muted, fontSize: 14)),
              SizedBox(height: 5),
              Text('在对话中点击书签即可收藏单词', style: TextStyle(color: muted, fontSize: 12)),
            ],
          ),
        )
      : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _words.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) => ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE9EEFF),
              child: Icon(Icons.bookmark_rounded, color: blue, size: 19),
            ),
            title: Text(_words[index], style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: IconButton(
              tooltip: '删除',
              icon: const Icon(Icons.delete_outline_rounded, color: muted),
              onPressed: () {
                setState(() => _words.removeAt(index));
                _save();
              },
            ),
            onTap: () => _speak(_words[index]),
          ),
        );

  Future<void> _confirmClear() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空本次对话？'),
        content: const Text('清空后，对话记录将从本机删除。生词本不会受到影响。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('清空')),
        ],
      ),
    );
    if (yes == true && mounted) {
      setState(() {
        _messages = [const ChatMessage(text: 'Hi! 我们重新开始练习吧。', isUser: false)];
      });
      await _save();
      _jumpToBottom();
    }
  }
}
