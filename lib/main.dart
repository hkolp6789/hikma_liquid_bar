import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// الصقي هنا VITE_SUPABASE_URL و VITE_SUPABASE_PUBLISHABLE_KEY من مشروع Lovable
const supabaseUrl = '';
const supabaseKey = '';
late final SharedPreferences prefs;

const red = Color(0xFFC62828);
final themeMode = ValueNotifier(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassShaders.ensureLoaded();
  prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('dark') ?? false) themeMode.value = ThemeMode.dark;
  if (supabaseUrl.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  }
  runApp(ValueListenableBuilder(
    valueListenable: themeMode,
    builder: (context, mode, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: ThemeData(colorSchemeSeed: red),
      darkTheme: ThemeData(colorSchemeSeed: red, brightness: Brightness.dark),
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const Shell(),
    ),
  ));
}

void open(BuildContext c, String title, Widget body) => Navigator.push(
    c,
    MaterialPageRoute<void>(
        builder: (_) => Scaffold(appBar: AppBar(title: Text(title)), body: body)));

Widget empty(String t) => Center(
    child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(t, textAlign: TextAlign.center)));

Widget tile(IconData icon, String title, String sub, VoidCallback tap) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
            backgroundColor: red, child: Icon(icon, color: Colors.white)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_left),
        onTap: tap,
      ),
    );

class Booking extends StatefulWidget {
  const Booking({super.key});
  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  final form = GlobalKey<FormState>();
  DateTime? day;

  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  Widget field(String label, TextInputType type, TextEditingController c) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          keyboardType: type,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
        ),
      );

  @override
  Widget build(BuildContext context) => Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          field('الاسم', TextInputType.name, name),
          field('رقم الموبايل', TextInputType.phone, phone),
          field('العنوان', TextInputType.streetAddress, address),
          OutlinedButton(
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                  context: context,
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 60)));
              if (d != null && mounted) setState(() => day = d);
            },
            child: Text(day == null
                ? 'اختاري اليوم'
                : '${day!.day}/${day!.month}/${day!.year}'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              final messenger = ScaffoldMessenger.of(context);
              if (day == null) {
                messenger.showSnackBar(
                    const SnackBar(content: Text('اختاري اليوم الأول')));
                return;
              }
              final list = prefs.getStringList('bookings') ?? [];
              list.add('${name.text} - ${phone.text}\n${address.text}\n'
                  '${day!.day}/${day!.month}/${day!.year}');
              await prefs.setStringList('bookings', list);
              if (!context.mounted) return;
              Navigator.pop(context);
              messenger.showSnackBar(const SnackBar(
                  content: Text('اتحفظ على موبايلك بس، ما اتبعتش للمعمل')));
            },
            child: const Text('تأكيد الحجز'),
          ),
        ]),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  static const tabs = [
    ('الرئيسية', Icons.home_rounded),
    ('تعرف علينا', Icons.info_outline),
    ('ذكاء الحكمة', Icons.auto_awesome),
    ('الإعدادات', Icons.settings),
  ];

  Widget head(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 12),
        child: Text(t,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      );

  Widget hero(String title, String sub) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
              colors: [red, Color(0xFF5D0F0F), Color(0xFF111111)]),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(sub, style: const TextStyle(color: Colors.white70)),
        ]),
      );

  Widget grid(List<(IconData, String, Widget)> items) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
        children: [
          for (final (icon, title, body) in items)
            Card(
              elevation: 1,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: InkWell(
                onTap: () => open(context, title, body),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                          radius: 26,
                          backgroundColor: red.withAlpha(30),
                          child: Icon(icon, color: red, size: 28)),
                      const SizedBox(height: 10),
                      Text(title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
              ),
            ),
        ],
      );

  Widget saved() {
    final list = prefs.getStringList('bookings') ?? [];
    return list.isEmpty
        ? empty('مفيش حجوزات')
        : ListView(children: [for (final b in list) ListTile(title: Text(b))]);
  }

  Widget later() => empty('المحتوى هيتضاف هنا');

  List<Widget> content() => switch (tab) {
        0 => [
            hero('معمل الحكمة', 'Accuracy you can trust'),
            head('الخدمات'),
            grid([
              (Icons.home_work_outlined, 'السحب المنزلي', const Booking()),
              (Icons.event_note, 'حجوزاتي', Builder(builder: (_) => saved())),
              (Icons.description_outlined, 'نتائجي', empty('النتائج لسه ما اتربطتش')),
              (Icons.qr_code_rounded, 'الدفع QR', empty('الدفع لسه ما اتربطش')),
              (Icons.monetization_on_outlined, 'الكوينز', later()),
              (Icons.menu_book_outlined, 'المرجع الطبي', later()),
            ]),
            head('حكمة من الحكمة'),
            SizedBox(
              height: 150,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (var i = 1; i <= 4; i++)
                  GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('الفيديو لسه ما اتضافش'))),
                    child: Container(
                      width: 210,
                      margin: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                            colors: [Color(0xFF222222), red]),
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.play_circle_fill,
                                color: Colors.white, size: 46),
                            const SizedBox(height: 8),
                            Text('فيديو $i',
                                style: const TextStyle(color: Colors.white)),
                          ]),
                    ),
                  ),
              ]),
            ),
          ],
        1 => [
            hero('تعرف علينا', 'معمل الحكمة'),
            head('الأقسام'),
            grid([
              (Icons.badge_outlined, 'كارت المتابعة', later()),
              (Icons.star_outline, 'التقييم', const Rating()),
              (Icons.help_outline, 'دليل المستخدم', later()),
              (Icons.policy_outlined, 'البنود والسياسات', later()),
              (Icons.chat_outlined, 'كلمنا', later()),
            ]),
          ],
        2 => [
            hero('ذكاء الحكمة', 'أدوات الذكاء الاصطناعي'),
            head('الأدوات'),
            grid([
              (Icons.auto_awesome, 'مساعد الحكمة', empty('المساعد لسه ما اتربطش')),
              (Icons.science_outlined, 'شرح التحاليل', empty('لسه ما اتربطش')),
            ]),
          ],
        _ => [
            hero('الإعدادات', 'حسابك وتفضيلاتك'),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('الوضع الليلي'),
              value: themeMode.value == ThemeMode.dark,
              onChanged: (v) {
                themeMode.value = v ? ThemeMode.dark : ThemeMode.light;
                prefs.setBool('dark', v);
              },
            ),
            tile(Icons.person, 'حسابي', 'تسجيل الدخول',
                () => open(context, 'حسابي', const Account())),
          ],
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 130),
            children: content(),
          ),
          LiquidGlassTabBar(
            items: [
              for (final (l, icon) in tabs)
                LiquidGlassTabBarItem(icon: icon, label: l),
            ],
            selectedIndex: tab,
            onChanged: (i) => setState(() => tab = i),
          ),
        ]),
      );
}

class Account extends StatefulWidget {
  const Account({super.key});
  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  Future<void> run(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      await action();
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
    if (mounted) setState(() => busy = false);
  }

  late final Stream<AuthState>? changes =
      supabaseUrl.isEmpty ? null : Supabase.instance.client.auth.onAuthStateChange;

  @override
  Widget build(BuildContext context) =>
      StreamBuilder(stream: changes, builder: (context, _) => view(context));

  Widget view(BuildContext context) {
    if (supabaseUrl.isEmpty) {
      return empty('الحساب لسه ما اتربطش بقاعدة بيانات التطبيق');
    }
    final auth = Supabase.instance.client.auth;
    final user = auth.currentUser;
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (user != null) ...[
        Text(user.email ?? ''),
        FilledButton(
            onPressed: busy ? null : () => run(() => auth.signOut()),
            child: const Text('تسجيل الخروج')),
      ] else ...[
        OutlinedButton.icon(
            onPressed: busy
                ? null
                : () => run(() => auth.signInWithOAuth(OAuthProvider.google,
                    redirectTo: 'com.hikmalab.test://login')),
            icon: const Icon(Icons.g_mobiledata, size: 30),
            label: const Text('الدخول بحساب جوجل')),
        TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'الإيميل')),
        TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'كلمة السر')),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: busy
                ? null
                : () => run(() => auth.signInWithPassword(
                    email: email.text.trim(), password: password.text)),
            child: const Text('دخول')),
      ],
    ]);
  }
}

class Rating extends StatefulWidget {
  const Rating({super.key});
  @override
  State<Rating> createState() => _RatingState();
}

class _RatingState extends State<Rating> {
  int stars = prefs.getInt('stars') ?? 0;

  @override
  Widget build(BuildContext context) =>
      Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
                iconSize: 40,
                color: Colors.amber,
                icon: Icon(i <= stars ? Icons.star : Icons.star_border),
                onPressed: () {
                  setState(() => stars = i);
                  prefs.setInt('stars', i);
                }),
        ]),
        const Text('التقييم بيتحفظ على موبايلك بس'),
      ]);
}
