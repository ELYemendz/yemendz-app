import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const navy = Color(0xFF062B4F);
const cream = Color(0xFFF7EFD8);
const gold = Color(0xFFC49A3C);

void main() => runApp(const SarhApp());

class Source {
  final String name;
  final String url;
  final String category;
  final String country;
  const Source(this.name, this.url, this.category, this.country);
}

const sources = <Source>[
  Source('وكالة سبأ - صنعاء', 'https://news.google.com/rss/search?q=site%3Asaba.ye+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('وكالة سبأ - عدن', 'https://news.google.com/rss/search?q=site%3Asabanew.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('المصدر أونلاين', 'https://news.google.com/rss/search?q=site%3Aalmasdaronline.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('يمن مونيتور', 'https://www.yemenmonitor.com/feed', 'اليمن', 'اليمن'),
  Source('وكالة الأنباء السعودية - واس', 'https://news.google.com/rss/search?q=site%3Aspa.gov.sa+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم العربي', 'السعودية'),
  Source('الجزيرة نت', 'https://www.aljazeera.net/aljazeerarss/a7c186be-1baa-4bd4-9d80-a84db769f779/73d0e1b4-532f-45ef-b135-bfdff8b8cab9', 'العالم العربي', 'العالم العربي'),
  Source('العربية نت', 'https://www.alarabiya.net/.mrss/ar.xml', 'العالم العربي', 'العالم العربي'),
  Source('BBC عربي', 'https://feeds.bbci.co.uk/arabic/middleeast/rss.xml', 'العالم العربي', 'العالم العربي'),
  Source('أخبار الأمم المتحدة', 'https://news.un.org/feed/subscribe/ar/news/all/rss.xml', 'العالم', 'العالم'),
];

class NewsItem {
  final String title;
  final String desc;
  final String link;
  final String source;
  final String category;
  final String country;
  final DateTime? date;
  const NewsItem(this.title, this.desc, this.link, this.source, this.category, this.country, this.date);
  String get key => link.isNotEmpty ? link : title;
}

String cleanText(String s) {
  var t = s.replaceAll(RegExp(r'<!\[CDATA\[|\]\]>'), ' ');
  t = t.replaceAll(RegExp(r'<[^>]*>'), ' ');
  t = t.replaceAll('&nbsp;', ' ').replaceAll('&quot;', '"').replaceAll('&#39;', "'").replaceAll('&apos;', "'");
  t = t.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&amp;', '&');
  t = t.replaceAllMapped(RegExp(r'&#(\d+);'), (m) => String.fromCharCode(int.parse(m.group(1)!)));
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

DateTime? parseDate(String s) {
  final m = RegExp(r'(\d{1,2})\s+(\w{3})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})').firstMatch(s);
  if (m == null) return DateTime.tryParse(s);
  const months = {'Jan':1,'Feb':2,'Mar':3,'Apr':4,'May':5,'Jun':6,'Jul':7,'Aug':8,'Sep':9,'Oct':10,'Nov':11,'Dec':12};
  final month = months[m.group(2)] ?? 1;
  return DateTime.utc(int.parse(m.group(3)!), month, int.parse(m.group(1)!),
      int.parse(m.group(4)!), int.parse(m.group(5)!), int.parse(m.group(6)!)).toLocal();
}

String detectCountry(String title, String fallback) {
  const map = <String, List<String>>{
    'اليمن': ['اليمن','صنعاء','عدن','تعز','المخا','مأرب','الحديدة','حوثي','الحوثي','أنصار الله','حضرموت','شبوة','أبين','لحج','الضالع','صعدة','الجوف','حجة','البيضاء'],
    'السعودية': ['السعودية','السعودي','الرياض','جدة','مكة','المدينة المنورة','ينبع','التحالف'],
    'إيران': ['إيران','الإيراني','طهران','الحرس الثوري'],
    'لبنان': ['لبنان','بيروت','حزب الله'],
    'العراق': ['العراق','العراقي','بغداد','أربيل'],
    'سوريا': ['سوريا','دمشق','حلب'],
    'فلسطين': ['فلسطين','غزة','الضفة الغربية','القدس','خان يونس'],
    'إسرائيل': ['إسرائيل','الإسرائيلي','تل أبيب'],
    'قطر': ['قطر','الدوحة'],
    'الإمارات': ['الإمارات','أبوظبي','دبي'],
    'البحرين': ['البحرين','البحرينية','المنامة'],
    'مصر': ['مصر','القاهرة'],
    'تركيا': ['تركيا','أنقرة','إسطنبول'],
    'أمريكا': ['أمريكا','أمريكي','واشنطن','الولايات المتحدة','ترمب'],
    'روسيا': ['روسيا','الروسي','موسكو'],
    'أوكرانيا': ['أوكرانيا','كييف'],
  };
  String? best;
  var bestIdx = 1 << 30;
  map.forEach((country, keys) {
    for (final k in keys) {
      final i = title.indexOf(k);
      if (i != -1 && i < bestIdx) { bestIdx = i; best = country; }
    }
  });
  return best ?? fallback;
}

List<NewsItem> parseFeed(String xml, Source source) {
  final items = <NewsItem>[];
  for (final match in RegExp(r'<item>([\s\S]*?)</item>').allMatches(xml)) {
    final block = match.group(1)!;
    String tag(String name) {
      final m = RegExp('<$name>([\\s\\S]*?)</$name>').firstMatch(block);
      return m == null ? '' : cleanText(m.group(1)!);
    }
    var title = tag('title');
    if (title.isEmpty) continue;
    final dash = title.lastIndexOf(' - ');
    if (dash > 10 && title.length - dash < 45) title = title.substring(0, dash).trim();
    var desc = tag('description');
    if (desc.startsWith(title) || desc.contains(title)) desc = '';
    if (desc.length > 600) desc = desc.substring(0, 600);
    items.add(NewsItem(title, desc, tag('link'), source.name, source.category,
        detectCountry(title, source.country), parseDate(tag('pubDate'))));
  }
  return items;
}

Future<List<NewsItem>> fetchSource(Source source) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final request = await client.getUrl(Uri.parse(source.url));
    request.headers.set('User-Agent', 'Mozilla/5.0 (Android) SarhDigitalMedia');
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    return parseFeed(body, source);
  } catch (_) {
    return <NewsItem>[];
  } finally {
    client.close(force: true);
  }
}

String timeAgo(DateTime? date) {
  if (date == null) return '';
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) return 'قبل ${diff.inHours} ساعة';
  return 'قبل ${diff.inDays} يوم';
}

class SarhApp extends StatelessWidget {
  const SarhApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'صرح الإعلام الرقمي',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        useMaterial3: true,
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: HomePage()),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<NewsItem> items = <NewsItem>[];
  bool loading = true;
  String? category;
  int tab = 0;
  final saved = <String>{};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    final results = await Future.wait(sources.map(fetchSource));
    final seen = <String>{};
    final all = <NewsItem>[];
    for (final list in results) {
      for (final item in list) {
        final norm = item.title.replaceAll(RegExp(r'[^\u0600-\u06FF0-9]'), '');
        if (seen.add(norm)) all.add(item);
      }
    }
    all.sort((a, b) => (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)));
    if (!mounted) return;
    setState(() { items = all; loading = false; });
  }

  List<NewsItem> filtered(String? cat) {
    if (cat == null) return items;
    if (cat == 'التحليلات والقراءات') {
      return items.where((i) =>
        i.title.contains('تحليل') || i.title.contains('قراءة') ||
        i.title.contains('تقرير') || i.title.contains('مقارنة') ||
        i.title.contains('رواية')).toList();
    }
    if (cat == 'اليمن') return items.where((i) => i.country == 'اليمن' || i.category == 'اليمن').toList();
    return items.where((i) => i.category == cat).toList();
  }

  void openCategory(String cat) => setState(() { category = cat; tab = 1; });

  Widget sectionCard(String title, String subtitle, IconData icon) {
    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: gold, size: 34),
        title: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 15)),
        trailing: const Icon(Icons.chevron_left, color: navy),
        onTap: () => openCategory(title),
      ),
    );
  }

  Widget newsCard(NewsItem item) {
    final isSaved = saved.contains(item.key);
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => Directionality(textDirection: TextDirection.rtl, child: DetailPage(item: item)))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${item.country}: ${item.source}',
                  style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 6),
              Text(item.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy, height: 1.5)),
              if (item.desc.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(item.desc, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.5)),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(timeAgo(item.date), style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const Spacer(),
                  IconButton(
                    icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: gold),
                    onPressed: () => setState(() => isSaved ? saved.remove(item.key) : saved.add(item.key)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget newsList(List<NewsItem> list, String emptyText) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator(color: navy)),
      );
    }
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(emptyText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: load, child: const Text('تحديث')),
          ],
        ),
      );
    }
    return Column(children: list.take(50).map(newsCard).toList());
  }

  Widget homeBody() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(20)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('هوية إعلامية مستقلة',
                  style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('نرصد الأحداث ونوثّق التطورات بمهنية وموضوعية.',
                  style: TextStyle(color: Colors.white, fontSize: 17, height: 1.6)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('الأقسام الرئيسية',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 10),
        sectionCard('اليمن', 'متابعة الأحداث والتطورات اليمنية', Icons.public),
        sectionCard('العالم العربي', 'الأخبار والتطورات الإقليمية', Icons.language),
        sectionCard('العالم', 'أبرز الأحداث الدولية', Icons.public),
        sectionCard('التحليلات والقراءات', 'متابعة ومقارنة الروايات', Icons.bar_chart),
        const SizedBox(height: 20),
        Row(
          children: [
            const Text('آخر الأخبار',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.refresh, color: navy), onPressed: load),
          ],
        ),
        const SizedBox(height: 8),
        newsList(items, 'تعذر جلب الأخبار، تأكد من الاتصال واضغط تحديث.'),
      ],
    );
  }

  Widget listBody(String title, List<NewsItem> list, String emptyText) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 12),
        newsList(list, emptyText),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (tab == 0) {
      body = homeBody();
    } else if (tab == 1) {
      final cat = category ?? 'اليمن';
      body = listBody(cat, filtered(cat), 'لا توجد أخبار في هذا القسم الآن.');
    } else if (tab == 2) {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('الأقسام', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 12),
          sectionCard('اليمن', 'متابعة الأحداث والتطورات اليمنية', Icons.public),
          sectionCard('العالم العربي', 'الأخبار والتطورات الإقليمية', Icons.language),
          sectionCard('العالم', 'أبرز الأحداث الدولية', Icons.public),
          sectionCard('التحليلات والقراءات', 'متابعة ومقارنة الروايات', Icons.bar_chart),
        ],
      );
    } else {
      body = listBody('الأرشيف',
          items.where((i) => saved.contains(i.key)).toList(),
          'الأرشيف فارغ، اضغط علامة الحفظ على أي خبر لحفظه هنا.');
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Text('صرح الإعلام الرقمي',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
      ),
      body: RefreshIndicator(onRefresh: load, child: body),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() {
          tab = i;
          if (i == 1) category = 'اليمن';
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.bolt), label: 'الرصد'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'الأقسام'),
          NavigationDestination(icon: Icon(Icons.archive), label: 'الأرشيف'),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final NewsItem item;
  const DetailPage({super.key, required this.item});
  @override
  Widget build(BuildContext context) {
    final text = '${item.country}: ${item.source}: ${item.title}';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(item.country, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${item.country}: ${item.source}',
              style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          Text(item.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy, height: 1.6)),
          const SizedBox(height: 8),
          Text(timeAgo(item.date), style: const TextStyle(color: Colors.grey)),
          if (item.desc.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(item.desc, style: const TextStyle(fontSize: 17, height: 1.8)),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
            icon: const Icon(Icons.copy),
            label: const Text('نسخ الخبر'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم نسخ الخبر')));
              }
            },
          ),
          if (item.link.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('رابط المصدر', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 6),
            SelectableText(item.link, style: const TextStyle(fontSize: 13, color: Colors.blue)),
          ],
        ],
      ),
    );
  }
}
