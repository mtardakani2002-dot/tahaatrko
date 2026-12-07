import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() => runApp(const TahatorApp());

class TahatorApp extends StatelessWidget {
  const TahatorApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'تهاتر',
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF087F79)),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: const StartPage(),
  );
}

class StartPage extends StatefulWidget {
  const StartPage({super.key});
  @override
  State<StartPage> createState() => _StartPageState();
}
class _StartPageState extends State<StartPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const WelcomePage()));
    });
  }
  @override
  Widget build(BuildContext context) => const SplashScreen();
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.handshake_outlined, size: 90, color: Color(0xFF087F79)),
        const SizedBox(height: 20),
        Text('به تهاتر خوش آمدید', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        const Text('مهارت‌ها را با همسایه‌های خود مبادله کنید.', textAlign: TextAlign.center),
        const SizedBox(height: 32),
        const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('نسخه آزمایشی بزرگسالان؛ اطلاعات نمونه هستند. ثبت‌نام واقعی و ارسال پیامک هنوز فعال نیست.'))),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Dashboard())), child: const Text('ورود به محیط آزمایشی')),
      ],
    )))),
  );
}

class Skill {
  final String title, category, area;
  final int credits;
  const Skill(this.title, this.category, this.area, this.credits);
}
const sampleSkills = [Skill('آموزش زبان انگلیسی','آموزش','محله نمونه', 3), Skill('تعمیر رایانه','فناوری','محله نمونه', 5), Skill('آموزش آشپزی','هنر و زندگی','محله مجاور', 2), Skill('طراحی گرافیک','فناوری','محله مجاور', 4)];

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}
class _DashboardState extends State<Dashboard> {
  int tab = 0;
  String query = '', category = 'همه';
  final List<Skill> requests = [];
  void request(Skill skill) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('درخواست آزمایشی'), content: Text('${skill.title}\n${skill.credits} سکه اعتباری پیشنهادی\nاین درخواست فقط در حافظه برنامه ثبت می‌شود و برای کسی ارسال نمی‌شود.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ثبت نمونه'))]));
    if (!mounted || ok != true) return;
    setState(() { requests.add(skill); tab = 2; });
  }
  Widget skillList() {
    final filtered = sampleSkills.where((s) => (category == 'همه' || s.category == category) && '${s.title} ${s.area}'.contains(query.trim())).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'جستجوی مهارت', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: ['همه','آموزش','فناوری','هنر و زندگی'].map((c) => ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c))).toList()),
      const SizedBox(height: 12),
      if (filtered.isEmpty) const Center(child: Text('نتیجه‌ای یافت نشد')),
      for (final s in filtered) Card(child: ListTile(title: Text(s.title), subtitle: Text('${s.area} • ${s.credits} سکه'), trailing: const Icon(Icons.chevron_left), onTap: () => request(s))),
    ]);
  }
  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ListView(padding: const EdgeInsets.all(16), children: [
        const Text('سلام، کاربر آزمایشی', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(color: Theme.of(context).colorScheme.primaryContainer, child: const Padding(padding: EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('موجودی سکه اعتباری'), SizedBox(height: 8), Text('۰ سکه', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)), Text('موجودی نمونه؛ بدون ارزش مالی')]))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: () => setState(() => tab = 1), icon: const Icon(Icons.search), label: const Text('جستجوی خدمات محلی')),
        const SizedBox(height: 16),
        const Text('پیشنهادهای نمونه محله', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        for (final s in sampleSkills.take(2)) Card(child: ListTile(title: Text(s.title), subtitle: Text('${s.credits} سکه'), onTap: () => request(s))),
      ]),
      skillList(),
      ListView(padding: const EdgeInsets.all(16), children: [const Text('درخواست‌های آزمایشی؛ فقط تا زمان باز بودن برنامه'), if (requests.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('هنوز درخواستی ثبت نشده است.')), for (int i = 0; i < requests.length; i++) Card(child: ListTile(title: Text(requests[i].title), subtitle: const Text('ثبت محلی؛ ارسال نشده'), trailing: IconButton(tooltip: 'حذف درخواست', icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => requests.removeAt(i))))) ]),
      ListView(padding: const EdgeInsets.all(16), children: [const Icon(Icons.account_circle_outlined, size: 80), const Center(child: Text('کاربر آزمایشی')), const ListTile(title: Text('احراز هویت'), subtitle: Text('فعال نشده')), const ListTile(title: Text('سرور و پیامک'), subtitle: Text('متصل نیست')), OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('خروج از محیط آزمایشی'))]),
    ];
    return Scaffold(appBar: AppBar(title: const Text('تهاتر'), actions: const [Padding(padding: EdgeInsets.all(12), child: Center(child: Text('آزمایشی')))]), body: pages[tab], bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), label: 'خانه'), NavigationDestination(icon: Icon(Icons.search), label: 'خدمات'), NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'تهاترها'), NavigationDestination(icon: Icon(Icons.person_outline), label: 'پروفایل')]));
  }
}
