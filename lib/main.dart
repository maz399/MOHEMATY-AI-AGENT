import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const Color bg = Color(0xFF070B14);
const Color panel = Color(0xFF101A2B);
const Color cyan = Color(0xFF35D9FF);
const Color blue = Color(0xFF397BFF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MohematyApp());
}

class MohematyApp extends StatelessWidget {
  const MohematyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MOHEMATY AI AGENT',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: cyan,
          secondary: blue,
          surface: panel,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  String siteUrl = '';
  final List<String> logs = [];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => siteUrl = prefs.getString('site_url') ?? '');
  }

  Future<void> _saveUrl(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('site_url', value);
    setState(() => siteUrl = value);
    _addLog('تم حفظ رابط الموقع');
  }

  void _addLog(String value) {
    setState(() {
      logs.insert(0, '${TimeOfDay.now().format(context)} — $value');
      if (logs.length > 100) logs.removeLast();
    });
  }

  void _openBrowser() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BrowserPage(
          initialUrl: siteUrl,
          onPageEvent: _addLog,
          onUrlSaved: _saveUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onOpenBrowser: _openBrowser, siteUrl: siteUrl),
      TasksPage(onOpenBrowser: _openBrowser),
      LogsPage(logs: logs),
      SettingsPage(siteUrl: siteUrl, onSave: _saveUrl),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: pages[selected]),
        bottomNavigationBar: NavigationBar(
          backgroundColor: const Color(0xFF0C1422),
          indicatorColor: cyan.withOpacity(.16),
          selectedIndex: selected,
          onDestinationSelected: (i) => setState(() => selected = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.assignment_rounded), label: 'المهام'),
            NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'السجل'),
            NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  final String subtitle;
  const AppHeader({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(colors: [cyan, blue]),
            boxShadow: [BoxShadow(color: cyan.withOpacity(.18), blurRadius: 18)],
          ),
          child: const Icon(Icons.smart_toy_rounded, color: Colors.black, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('MOHEMATY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
              const Text('AI AGENT', style: TextStyle(color: cyan, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2)),
              Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            ],
          ),
        ),
        const Icon(Icons.circle, color: Colors.orangeAccent, size: 10),
        const SizedBox(width: 6),
        const Text('تجريبي', style: TextStyle(color: Colors.orangeAccent, fontSize: 11)),
      ],
    );
  }
}

class HomePage extends StatelessWidget {
  final VoidCallback onOpenBrowser;
  final String siteUrl;
  const HomePage({super.key, required this.onOpenBrowser, required this.siteUrl});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const AppHeader(subtitle: 'لوحة التحكم الذكية'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF142D4A), Color(0xFF101A2B), Color(0xFF101326)],
            ),
            border: Border.all(color: cyan.withOpacity(.28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.memory_rounded, color: cyan, size: 24),
                  SizedBox(width: 8),
                  Text('حالة الوكيل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                ],
              ),
              const SizedBox(height: 14),
              const Text('غير متصل بمحرك أتمتة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text(
                'هذه نسخة البداية: لوحة تحكم ومتصفح مدمج. لا تنفذ المهام تلقائيًا ولا تسجل إنجازًا لم يحدث.',
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onOpenBrowser,
                  icon: const Icon(Icons.language_rounded),
                  label: const Text('فتح موقع المهام'),
                  style: FilledButton.styleFrom(
                    backgroundColor: cyan,
                    foregroundColor: const Color(0xFF06111C),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: const [
            Expanded(child: StatCard(title: 'مهام مكتملة', value: '0', icon: Icons.task_alt_rounded)),
            SizedBox(width: 10),
            Expanded(child: StatCard(title: 'قيد التنفيذ', value: '0', icon: Icons.pending_actions_rounded)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: const [
            Expanded(child: StatCard(title: 'صفحات مفتوحة', value: '0', icon: Icons.web_rounded)),
            SizedBox(width: 10),
            Expanded(child: StatCard(title: 'أخطاء', value: '0', icon: Icons.warning_amber_rounded)),
          ],
        ),
        const SizedBox(height: 20),
        const Text('إعداد الاتصال', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              const Icon(Icons.link_rounded, color: cyan),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  siteUrl.isEmpty ? 'لم يتم إدخال رابط الموقع بعد' : siteUrl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: Colors.white38),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('تنبيه', style: TextStyle(color: cyan, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        const Text(
          'استخدم المتصفح للمهام التي تسمح شروطها بالمشاهدة فقط. إذا تطلبت المهمة إعجابًا أو متابعة أو اشتراكًا، فلا تعتبرها مكتملة إلا بعد تنفيذ الشرط الحقيقي.',
          style: TextStyle(color: Colors.white54, height: 1.5, fontSize: 12),
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const StatCard({super.key, required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cyan, size: 21),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ],
      ),
    );
  }
}

class TasksPage extends StatelessWidget {
  final VoidCallback onOpenBrowser;
  const TasksPage({super.key, required this.onOpenBrowser});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const AppHeader(subtitle: 'إدارة المهام'),
        const SizedBox(height: 24),
        const Text('مساحة المهام', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('افتح موقعك من المتصفح المدمج، وتابع حالة كل مهمة وفق شروطها الفعلية.', style: TextStyle(color: Colors.white60, height: 1.5)),
        const SizedBox(height: 20),
        _InfoTile(icon: Icons.visibility_rounded, title: 'مشاهدة وتصفح', desc: 'يمكنك فتح الصفحات ومراجعة محتواها.'),
        _InfoTile(icon: Icons.thumb_up_alt_outlined, title: 'مهام التفاعل', desc: 'لا تسجل المهمة مكتملة إلا بعد تنفيذ التفاعل المطلوب فعلًا.'),
        _InfoTile(icon: Icons.verified_rounded, title: 'التحقق من الإنجاز', desc: 'اعتمد على تأكيد الموقع الفعلي، وليس مجرد الضغط على زر.'),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onOpenBrowser,
          icon: const Icon(Icons.open_in_browser_rounded),
          label: const Text('فتح المتصفح'),
          style: FilledButton.styleFrom(backgroundColor: cyan, foregroundColor: Colors.black, padding: const EdgeInsets.all(15)),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _InfoTile({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(icon, color: cyan, size: 25),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.4)),
          ])),
        ],
      ),
    );
  }
}

class LogsPage extends StatelessWidget {
  final List<String> logs;
  const LogsPage({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const AppHeader(subtitle: 'سجل العمليات'),
        const SizedBox(height: 24),
        const Text('آخر النشاطات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        if (logs.isEmpty)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)),
            child: const Column(children: [
              Icon(Icons.receipt_long_rounded, color: cyan, size: 36),
              SizedBox(height: 10),
              Text('لا توجد عمليات مسجلة بعد', style: TextStyle(color: Colors.white70)),
            ]),
          )
        else
          ...logs.map((e) => ListTile(
            leading: const Icon(Icons.check_circle_outline_rounded, color: cyan),
            title: Text(e, style: const TextStyle(fontSize: 13)),
          )),
      ],
    );
  }
}

class SettingsPage extends StatefulWidget {
  final String siteUrl;
  final Future<void> Function(String) onSave;
  const SettingsPage({super.key, required this.siteUrl, required this.onSave});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.siteUrl);
  }

  @override
  void didUpdateWidget(covariant SettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.siteUrl != widget.siteUrl && controller.text != widget.siteUrl) {
      controller.text = widget.siteUrl;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const AppHeader(subtitle: 'إعدادات التطبيق'),
        const SizedBox(height: 24),
        const Text('رابط موقع المهام', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('الصق الرابط الأصلي للموقع هنا. لا تستخدم رابط مشاركة مختصر إذا كان يفتح صفحة وسيطة.', style: TextStyle(color: Colors.white54, height: 1.5, fontSize: 12)),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            hintText: 'https://example.com',
            filled: true,
            fillColor: panel,
            prefixIcon: const Icon(Icons.link_rounded, color: cyan),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () async {
            final value = controller.text.trim();
            final uri = Uri.tryParse(value);
            if (uri == null || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل رابطًا صحيحًا يبدأ بـ https:// أو http://')));
              return;
            }
            await widget.onSave(value);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الرابط على هذا الجهاز')));
            }
          },
          style: FilledButton.styleFrom(backgroundColor: cyan, foregroundColor: Colors.black, padding: const EdgeInsets.all(15)),
          child: const Text('حفظ الرابط'),
        ),
        const SizedBox(height: 22),
        const _InfoTile(icon: Icons.lock_outline_rounded, title: 'الخصوصية', desc: 'لا تطلب مشاركة كلمة مرورك أو رمز التحقق مع أي شخص.'),
        const _InfoTile(icon: Icons.info_outline_rounded, title: 'نسخة تجريبية', desc: 'هذه النسخة لا تحتوي حتى الآن على محرك AI أو أتمتة خلفية.'),
      ],
    );
  }
}

class BrowserPage extends StatefulWidget {
  final String initialUrl;
  final void Function(String) onPageEvent;
  final Future<void> Function(String) onUrlSaved;
  const BrowserPage({super.key, required this.initialUrl, required this.onPageEvent, required this.onUrlSaved});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  late final TextEditingController urlController;
  WebViewController? webController;
  bool loading = false;
  String currentUrl = '';

  @override
  void initState() {
    super.initState();
    urlController = TextEditingController(text: widget.initialUrl);
    currentUrl = widget.initialUrl;
    if (widget.initialUrl.isNotEmpty) _load(widget.initialUrl);
  }

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  Future<void> _load(String raw) async {
    var value = raw.trim();
    if (value.isEmpty) return;
    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      value = 'https://$value';
    }
    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty || !['http', 'https'].contains(uri.scheme)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرابط غير صحيح')));
      return;
    }
    await widget.onUrlSaved(value);
    setState(() {
      currentUrl = value;
      loading = true;
    });
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) setState(() { loading = true; currentUrl = url; });
            widget.onPageEvent('بدأ فتح صفحة: $url');
          },
          onPageFinished: (url) {
            if (mounted) setState(() { loading = false; currentUrl = url; });
            widget.onPageEvent('تم تحميل الصفحة');
          },
          onNavigationRequest: (request) async {
            final target = Uri.tryParse(request.url);
            if (target == null) return NavigationDecision.prevent;
            // Keep normal web pages inside the app. Hand off app/deep links
            // (intent://, instagram://, market://, etc.) to Android safely.
            if (target.scheme == 'http' || target.scheme == 'https') {
              return NavigationDecision.navigate;
            }
            try {
              final launched = await launchUrl(
                target,
                mode: LaunchMode.externalApplication,
              );
              widget.onPageEvent(launched
                  ? 'تم فتح الرابط الخارجي خارج المتصفح'
                  : 'تعذر فتح الرابط الخارجي: ${target.scheme}');
            } catch (e) {
              widget.onPageEvent('تعذر فتح الرابط الخارجي: $e');
            }
            return NavigationDecision.prevent;
          },
          onWebResourceError: (error) {
            if (mounted) setState(() => loading = false);
            widget.onPageEvent('خطأ في تحميل الصفحة: ${error.description}');
          },
        ),
      );
    setState(() => webController = controller);
    await controller.loadRequest(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0C1422),
          title: const Text('المتصفح المدمج', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              tooltip: 'إعادة تحميل',
              onPressed: () => webController?.reload(),
              icon: const Icon(Icons.refresh_rounded, color: cyan),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: urlController,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.url,
                      onSubmitted: _load,
                      decoration: InputDecoration(
                        hintText: 'أدخل رابط الموقع',
                        filled: true,
                        fillColor: panel,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: cyan, foregroundColor: Colors.black),
                    onPressed: () => _load(urlController.text),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
            ),
            if (loading) const LinearProgressIndicator(color: cyan, minHeight: 2),
            Expanded(
              child: webController == null
                  ? const Center(child: Text('أدخل رابط الموقع لفتحه هنا', style: TextStyle(color: Colors.white54)))
                  : WebViewWidget(controller: webController!),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: const Color(0xFF0C1422),
              child: Text(
                currentUrl.isEmpty ? 'لا توجد صفحة مفتوحة' : currentUrl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
