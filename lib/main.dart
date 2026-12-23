import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const SarhMediaApp());
}

const navy = Color(0xFF06264A);
const gold = Color(0xFFC6A15B);
const cream = Color(0xFFF7F1E3);

class SarhMediaApp extends StatelessWidget {
  const SarhMediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'صرح الإعلام الرقمي',
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String? activeSectionFilter;

  final titles = [
    'الرئيسية',
    'الأخبار العاجلة',
    'الأقسام',
    'الأرشيف',
  ];

  void _openSection(String sectionTitle) {
    setState(() {
      activeSectionFilter = sectionTitle;
      selectedIndex = 2; // الانتقال إلى تبويب الأقسام
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: Text(
          selectedIndex == 0 ? 'صرح الإعلام الرقمي' : titles[selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: selectedIndex == 0
          ? MainContent(onSectionTap: _openSection)
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  activeSectionFilter != null && selectedIndex == 2
                      ? 'قسم: $activeSectionFilter'
                      : titles[selectedIndex],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
            if (index != 2) {
              activeSectionFilter = null;
            }
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: navy),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt, color: navy),
            label: 'العاجل',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category, color: navy),
            label: 'الأقسام',
          ),
          NavigationDestination(
            icon: Icon(Icons.archive_outlined),
            selectedIcon: Icon(Icons.archive, color: navy),
            label: 'الأرشيف',
          ),
        ],
      ),
    );
  }
}

class MainContent extends StatelessWidget {
  final ValueChanged<String> onSectionTap;

  const MainContent({super.key, required this.onSectionTap});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'هوية إعلامية مستقلة',
                style: TextStyle(
                  color: gold,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'نرصد الأحداث ونوثّق التطورات بمهنية وموضوعية.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'الأقسام الرئيسية',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 12),
        SectionTile(
          icon: Icons.public,
          title: 'اليمن',
          subtitle: 'متابعة الأحداث والتطورات اليمنية',
          onTap: () => onSectionTap('اليمن'),
        ),
        SectionTile(
          icon: Icons.language,
          title: 'العالم العربي',
          subtitle: 'الأخبار والتطورات الإقليمية',
          onTap: () => onSectionTap('العالم العربي'),
        ),
        SectionTile(
          icon: Icons.public_outlined,
          title: 'العالم',
          subtitle: 'أبرز الأحداث الدولية',
          onTap: () => onSectionTap('العالم'),
        ),
        SectionTile(
          icon: Icons.analytics_outlined,
          title: 'التحليلات والقراءات',
          subtitle: 'متابعة ومقارنة الروايات',
          onTap: () => onSectionTap('التحليلات والقراءات'),
        ),
        const SizedBox(height: 20),
        const Text(
          'آخر الأخبار',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 10),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'ستظهر الأخبار المعتمدة هنا بعد ربط مصادر الرصد ونظام إدارة المحتوى.',
              style: TextStyle(fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}

class SectionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const SectionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: gold, size: 30),
        title: Text(
          title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
