import 'package:flutter/material.dart';

void main() => runApp(const SpeakMateApp());

const navy = Color(0xFF172554);
const blue = Color(0xFF4263EB);
const paleBlue = Color(0xFFEEF2FF);
const ink = Color(0xFF172033);
const muted = Color(0xFF718096);

class SpeakMateApp extends StatelessWidget {
  const SpeakMateApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SpeakMate AI 英语口语陪练',
    debugShowCheckedModeBanner: false,
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN')],
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: blue), scaffoldBackgroundColor: const Color(0xFFF7F8FC)),
    home: const HomePage(),
  );
}

class ChatMessage {
  const ChatMessage(this.text, this.fromUser);
  final String text;
  final bool fromUser;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = TextEditingController();
  final messages = <ChatMessage>[
    const ChatMessage("你好！我是你的英语口语练习伙伴。今天想练习什么内容？你可以选择下方的场景，然后试着用英语表达。", false),
  ];
  final scenarios = ['日常交流', '旅行出行', '餐厅点餐', '购物消费'];
  final words = ['practice'];
  String selected = '日常交流';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    setState(() {
      messages.add(ChatMessage(value, true));
      messages.add(const ChatMessage(
        '收到！目前这是体验预览版，真实 AI 对话、语音交流和发音纠正功能正在开发中，后续版本将逐步开放。',
        false,
      ));
      controller.clear();
    });
  }

  void choose(String scenario) {
    setState(() {
      selected = scenario;
      messages.add(ChatMessage('我们来练习：' + scenario + '。请试着用英语说一句话！', false));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Column(children: [
      header(),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 20), children: [
        welcomeCard(),
        const SizedBox(height: 22),
        sectionTitle('选择练习场景', '从常见生活情境开始练习'),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: scenarios.map((s) => ChoiceChip(
          label: Text(s), selected: selected == s, onSelected: (_) => choose(s),
          selectedColor: paleBlue, backgroundColor: Colors.white,
          side: BorderSide(color: selected == s ? blue : const Color(0xFFE3E7EF)),
          labelStyle: TextStyle(color: selected == s ? blue : ink, fontWeight: FontWeight.w600),
        )).toList()),
        const SizedBox(height: 22),
        sectionTitle('口语对话', '在这里练习英语表达'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFE9ECF3))),
          child: Column(children: [
            ...messages.map(bubble),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(
                controller: controller, minLines: 1, maxLines: 3,
                textInputAction: TextInputAction.send, onSubmitted: (_) => send(),
                decoration: InputDecoration(
                  hintText: '输入英文内容……', filled: true, fillColor: const Color(0xFFF5F6FA),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                ),
              )),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: send, icon: const Icon(Icons.send_rounded), style: IconButton.styleFrom(backgroundColor: blue)),
            ]),
          ]),
        ),
        const SizedBox(height: 22),
        sectionTitle('我的生词本', '收藏并复习遇到的英语单词'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE9ECF3))),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.bookmark_outline_rounded, color: blue)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('已收藏 ' + words.length.toString() + ' 个单词', style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
              const SizedBox(height: 3),
              Text(words.join('  ·  '), style: const TextStyle(color: muted, fontSize: 13)),
            ])),
            TextButton(onPressed: () {
              if (!words.contains('hello')) setState(() => words.add('hello'));
            }, child: const Text('＋ 添加示例')),
          ]),
        ),
        const SizedBox(height: 18),
        const Center(child: Text('当前为体验预览版 · AI 对话和语音功能即将推出', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11))),
      ])),
    ])),
  );

  Widget header() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
    child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(gradient: const LinearGradient(colors: [blue, Color(0xFF7C8FFF)]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.forum_rounded, color: Colors.white)),
      const SizedBox(width: 11),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SpeakMate AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)),
        Text('英语口语陪练', style: TextStyle(fontSize: 11, color: muted)),
      ])),
      IconButton(onPressed: () => showAboutDialog(context: context, applicationName: 'SpeakMate AI 英语口语陪练', applicationVersion: '1.1.0 体验版', children: const [Text('当前版本为界面体验版，真实 AI 对话和语音服务尚未接入。')]), tooltip: '关于应用', icon: const Icon(Icons.info_outline_rounded, color: muted)),
    ]),
  );

  Widget welcomeCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [navy, Color(0xFF334B91)]), borderRadius: BorderRadius.circular(24)),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('每日英语练习', style: TextStyle(color: Color(0xFFBFCBFF), fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
      SizedBox(height: 10),
      Text('每天练习一点，\n开口表达更自信。', style: TextStyle(color: Colors.white, fontSize: 24, height: 1.2, fontWeight: FontWeight.w800)),
      SizedBox(height: 10),
      Text('选择一个场景，开始你的英语口语练习吧。', style: TextStyle(color: Color(0xFFDCE3FF), fontSize: 13)),
    ]),
  );

  Widget sectionTitle(String title, String subtitle) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
    const SizedBox(height: 3),
    Text(subtitle, style: const TextStyle(fontSize: 12, color: muted)),
  ]);

  Widget bubble(ChatMessage message) => Align(
    alignment: message.fromUser ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 285),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: message.fromUser ? blue : const Color(0xFFF1F3F8),
        borderRadius: BorderRadius.only(topLeft: const Radius.circular(16), topRight: const Radius.circular(16), bottomLeft: Radius.circular(message.fromUser ? 16 : 5), bottomRight: Radius.circular(message.fromUser ? 5 : 16)),
      ),
      child: Text(message.text, style: TextStyle(color: message.fromUser ? Colors.white : ink, fontSize: 13, height: 1.45)),
    ),
  );
}
