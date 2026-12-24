import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF062B4F);
const cream = Color(0xFFF7EFD8);
const gold = Color(0xFFC49A3C);
const goldDark = Color(0xFF8A6D2F);
const deep = Color(0xFF04101F);
const panel = Color(0xFF0A2342);
const muted = Color(0xFFB8C4D6);
const channelName = 'اليمن عربي | Yemen RB';
const channelHandle = '@ALYemenRB';
const channelLink = 'https://t.me/ALYemenRB';
const identityHandle = '@EL_Yemendz';

void main() => runApp(const SarhApp());

class Source {
  final String name;
  final String url;
  final String category;
  final String country;
  const Source(this.name, this.url, this.category, this.country);
}

const sources = <Source>[
  Source('قناة المسيرة', 'https://news.google.com/rss/search?q=site%3Aalmasirah.net.ye+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('وكالة سبأ - عدن', 'https://news.google.com/rss/search?q=site%3Asabanew.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('وكالة سبأ - صنعاء', 'https://news.google.com/rss/search?q=site%3Asaba.ye+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('قناة السعيدة', 'https://news.google.com/rss/search?q=site%3Aalsaeedah-tv.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('المشاهد نت', 'https://news.google.com/rss/search?q=site%3Aalmashahid.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('يمن مونيتور', 'https://news.google.com/rss/search?q=site%3Ayemenmonitor.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('المصدر أونلاين', 'https://news.google.com/rss/search?q=site%3Aalmasdaronline.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('بران برس', 'https://news.google.com/rss/search?q=site%3Abarranpress.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'اليمن', 'اليمن'),
  Source('قناة الجزيرة', 'https://news.google.com/rss/search?q=site%3Aaljazeera.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم العربي', 'قطر'),
  Source('التلفزيون العربي', 'https://news.google.com/rss/search?q=site%3Aalaraby.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم العربي', 'قطر'),
  Source('قناة الميادين', 'https://news.google.com/rss/search?q=site%3Aalmayadeen.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم العربي', 'لبنان'),
  Source('قناة الحدث', 'https://news.google.com/rss/search?q=site%3Aalhadath.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم العربي', 'السعودية'),
  Source('BBC News عربي', 'https://news.google.com/rss/search?q=site%3Abbc.com/arabic+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم', 'بريطانيا'),
  Source('TRT عربي', 'https://news.google.com/rss/search?q=site%3Atrtarabi.com+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم', 'تركيا'),
  Source('عبري لايف', 'https://news.google.com/rss/search?q=%22%D8%A5%D8%B0%D8%A7%D8%B9%D8%A9%20%D8%A7%D9%84%D8%AC%D9%8A%D8%B4%20%D8%A7%D9%84%D8%A5%D8%B3%D8%B1%D8%A7%D8%A6%D9%8A%D9%84%D9%8A%22%20OR%20%22%D8%A7%D9%84%D9%82%D9%86%D8%A7%D8%A9%2012%22%20%D8%A5%D8%B3%D8%B1%D8%A7%D8%A6%D9%8A%D9%84%20when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم', 'إسرائيل'),
  Source('ميدل إيست آي', 'https://news.google.com/rss/search?q=site%3Amiddleeasteye.net+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم', 'بريطانيا'),
  Source('وكالة الأناضول', 'https://news.google.com/rss/search?q=site%3Aaa.com.tr+when%3A1d&hl=ar&gl=YE&ceid=YE%3Aar', 'العالم', 'تركيا'),
];

class NewsItem {
  final String title;
  final String desc;
  final String link;
  final String source;
  final String category;
  final String country;
  final DateTime? date;
  final String image;
  const NewsItem(this.title, this.desc, this.link, this.source, this.category, this.country, this.date, [this.image = '']);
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
    var image = '';
    final imgMatch = RegExp(r'<media:(?:content|thumbnail)[^>]*url="([^"]+)"').firstMatch(block) ??
        RegExp(r'<enclosure[^>]*url="([^"]+)"').firstMatch(block) ??
        RegExp(r'<img[^>]*src="([^"]+)"').firstMatch(block);
    if (imgMatch != null) image = imgMatch.group(1)!.replaceAll('&amp;', '&');
    items.add(NewsItem(title, desc, tag('link'), source.name, source.category,
        detectCountry(title, source.country), parseDate(tag('pubDate')), image));
  }
  return items;
}

Future<List<NewsItem>> fetchSource(Source source) async {
  for (var attempt = 0; attempt < 2; attempt++) {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(Uri.parse(source.url));
      request.headers.set('User-Agent', 'Mozilla/5.0 (Android) SarhDigitalMedia');
      request.headers.set('Accept', 'application/rss+xml, application/xml, text/xml, */*');
      final response = await request.close().timeout(const Duration(seconds: 18));
      final body = await response.transform(utf8.decoder).join()
          .timeout(const Duration(seconds: 18));
      final parsed = parseFeed(body, source);
      if (parsed.isNotEmpty) return parsed;
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    await Future.delayed(const Duration(seconds: 1));
  }
  return <NewsItem>[];
}

Future<List<NewsItem>> fetchPublished() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final request = await client.getUrl(Uri.parse(
        'https://raw.githubusercontent.com/ELYemendz/yemendz-app/main/published.json'));
    request.headers.set('User-Agent', 'SarhDigitalMedia');
    final response = await request.close().timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return <NewsItem>[];
    final body = await response.transform(utf8.decoder).join();
    final list = jsonDecode(body) as List;
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return NewsItem(m['title']?.toString() ?? '', m['desc']?.toString() ?? '',
          m['link']?.toString() ?? '', m['source']?.toString() ?? 'صرح الإعلام الرقمي',
          m['category']?.toString() ?? 'اليمن', m['country']?.toString() ?? 'اليمن',
          DateTime.tryParse(m['date']?.toString() ?? ''), m['image']?.toString() ?? '');
    }).where((i) => i.title.isNotEmpty).toList();
  } catch (_) { return <NewsItem>[]; } finally { client.close(force: true); }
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
        brightness: Brightness.dark,
        scaffoldBackgroundColor: deep,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy, brightness: Brightness.dark,
          primary: gold, surface: panel),
        useMaterial3: true,
        chipTheme: const ChipThemeData(
          backgroundColor: panel,
          selectedColor: gold,
          labelStyle: TextStyle(color: cream, fontWeight: FontWeight.bold),
          secondaryLabelStyle: TextStyle(color: deep, fontWeight: FontWeight.bold),
          side: BorderSide(color: goldDark, width: 0.7),
          showCheckmark: false,
        ),
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: HomePage()),
    );
  }
}


class NewsTicker extends StatefulWidget {
  final List<NewsItem> items;
  const NewsTicker({super.key, required this.items});
  @override State<NewsTicker> createState() => _NewsTickerState();
}
class _NewsTickerState extends State<NewsTicker> {
  final controller = ScrollController();
  @override void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => loop()); }
  Future<void> loop() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted || !controller.hasClients) continue;
      final max = controller.position.maxScrollExtent;
      if (max <= 0) continue;
      await controller.animateTo(max, duration: Duration(seconds: (max / 40).ceil().clamp(10, 120)), curve: Curves.linear);
      if (!mounted || !controller.hasClients) continue;
      controller.jumpTo(0);
    }
  }
  @override void dispose() { controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final text = widget.items.take(15).map((i) => '${i.country}: ${i.title}').join('   •   ');
    return Container(height: 46, decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0B2E57), deep]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: goldDark, width: 0.8)),
      child: Row(children: [
        const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.bolt, color: gold)),
        Expanded(child: SingleChildScrollView(controller: controller, scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Text(text, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)))),
      ]));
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
  String query = '';
  String? sourceFilter;
  String? countryFilter;
  final saved = <String>{};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<List<NewsItem>> loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('newsCache') ?? '';
      if (raw.isEmpty) return <NewsItem>[];
      final list = jsonDecode(raw) as List;
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return NewsItem(m['title']?.toString() ?? '', m['desc']?.toString() ?? '',
            m['link']?.toString() ?? '', m['source']?.toString() ?? '',
            m['category']?.toString() ?? '', m['country']?.toString() ?? '',
            DateTime.tryParse(m['date']?.toString() ?? ''), m['image']?.toString() ?? '');
      }).where((i) => i.title.isNotEmpty).toList();
    } catch (_) { return <NewsItem>[]; }
  }
  Future<void> saveCache(List<NewsItem> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('newsCache', jsonEncode(list.take(80).map((i) => {
        'title': i.title, 'desc': i.desc, 'link': i.link, 'source': i.source,
        'category': i.category, 'country': i.country,
        'date': i.date?.toIso8601String() ?? '', 'image': i.image,
      }).toList()));
    } catch (_) {}
  }
  Future<void> load() async {
    final cached = await loadCache();
    if (!mounted) return;
    setState(() { if (cached.isNotEmpty) items = cached; loading = cached.isEmpty; });
    final published = await fetchPublished();
    final results = <List<NewsItem>>[];
    for (var i = 0; i < sources.length; i += 6) {
      final batch = sources.skip(i).take(6);
      results.addAll(await Future.wait(batch.map(fetchSource)));
      if (!mounted) return;
    }
    final seen = <String>{};
    final all = <NewsItem>[];
    for (final list in [published, ...results.map((l) => l.take(8).toList())]) {
      for (final item in list) {
        final norm = item.title.replaceAll(RegExp(r'[^\u0600-\u06FF0-9]'), '');
        if (norm.isNotEmpty && seen.add(norm)) all.add(item);
      }
    }
    all.sort((a, b) => (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)));
    if (!mounted) return;
    if (all.isNotEmpty) {
      setState(() { items = all; loading = false; });
      saveCache(all);
    } else {
      setState(() => loading = false);
    }
  }

  List<NewsItem> filtered(String? cat) {
    final base = items.where((i) =>
      (query.isEmpty || i.title.contains(query) || i.desc.contains(query)) &&
      (sourceFilter == null || i.source == sourceFilter) &&
      (countryFilter == null || i.country == countryFilter)).toList();
    if (cat == null) return base;
    if (cat == 'التحليلات والقراءات') {
      return base.where((i) =>
        i.title.contains('تحليل') || i.title.contains('قراءة') ||
        i.title.contains('تقرير') || i.title.contains('مقارنة') ||
        i.title.contains('رواية')).toList();
    }
    if (cat == 'اليمن') return base.where((i) => i.country == 'اليمن' || i.category == 'اليمن').toList();
    return base.where((i) => i.category == cat).toList();
  }

  void openCategory(String cat) => setState(() { category = cat; tab = 1; });

  Widget sectionCard(String title, String subtitle, IconData icon) {
    return Card(
      color: panel,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: goldDark, width: 0.7)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: gold, size: 34),
        title: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cream)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 15, color: muted)),
        trailing: const Icon(Icons.chevron_left, color: gold),
        onTap: () => openCategory(title),
      ),
    );
  }

  Widget newsCard(NewsItem item) {
    final isSaved = saved.contains(item.key);
    return Card(
      color: panel,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: goldDark, width: 0.7)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => Directionality(textDirection: TextDirection.rtl, child: DetailPage(item: item)))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.image.isNotEmpty) ...[
                ClipRRect(borderRadius: BorderRadius.circular(12),
                  child: Image.network(item.image, height: 190, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink())),
                const SizedBox(height: 10),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF122E52),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: goldDark, width: 0.7)),
                  child: Text('${item.country}: ${item.source}',
                      style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 10),
              Text(item.title,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: cream, height: 1.55)),
              if (item.desc.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(item.desc, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.55, color: muted)),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(timeAgo(item.date), style: const TextStyle(color: muted, fontSize: 13)),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.share, color: cream),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: '${item.country}: ${item.source}: ${item.title}'));
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ الخبر، الصقه في القناة')));
                    }),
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
        child: Center(child: CircularProgressIndicator(color: cream)),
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
            if (query.isNotEmpty || sourceFilter != null || countryFilter != null)
              TextButton(
                onPressed: () => setState(() { query = ''; sourceFilter = null; countryFilter = null; }),
                child: const Text('مسح البحث والفلاتر', style: TextStyle(color: gold))),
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
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF0E3566), Color(0xFF04101F)],
                  begin: Alignment.topRight, end: Alignment.bottomLeft),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: gold, width: 1.2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('صرح الإعلام الرقمي',
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(width: 56, height: 3, color: gold),
              const SizedBox(height: 8),
              const Text(channelName,
                  style: TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white,
                      side: const BorderSide(color: gold)),
                  icon: const Icon(Icons.send, size: 18),
                  label: const Text(channelHandle, textDirection: TextDirection.ltr),
                  onPressed: () async {
                    await Clipboard.setData(const ClipboardData(text: channelLink));
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم نسخ رابط القناة')));
                  },
                )),
                const SizedBox(width: 10),
                const Text(identityHandle, textDirection: TextDirection.ltr,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 14),
        NewsTicker(items: items),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => query = v.trim()),
          style: const TextStyle(color: cream),
          decoration: InputDecoration(
            hintText: 'ابحث في الأخبار...',
            hintStyle: const TextStyle(color: muted),
            prefixIcon: const Icon(Icons.search, color: gold),
            filled: true, fillColor: panel,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: goldDark, width: 0.7)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: gold, width: 1.2)),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          ChoiceChip(label: const Text('كل المصادر'), selected: sourceFilter == null,
              onSelected: (_) => setState(() => sourceFilter = null)),
          const SizedBox(width: 6),
          ...sources.map((src) => Padding(padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(label: Text(src.name), selected: sourceFilter == src.name,
                  onSelected: (_) => setState(() => sourceFilter = src.name)))),
        ])),
        const SizedBox(height: 8),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          ChoiceChip(label: const Text('كل الدول'), selected: countryFilter == null,
              onSelected: (_) => setState(() => countryFilter = null)),
          const SizedBox(width: 6),
          ...['اليمن','السعودية','إيران','لبنان','العراق','سوريا','فلسطين','أمريكا','روسيا'].map((c) =>
              Padding(padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(label: Text(c), selected: countryFilter == c,
                    onSelected: (_) => setState(() => countryFilter = c)))),
        ])),
        const SizedBox(height: 20),
        const Text('الأقسام الرئيسية',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cream)),
        const SizedBox(height: 10),
        sectionCard('اليمن', 'متابعة الأحداث والتطورات اليمنية', Icons.public),
        sectionCard('العالم العربي', 'الأخبار والتطورات الإقليمية', Icons.language),
        sectionCard('العالم', 'أبرز الأحداث الدولية', Icons.public),
        sectionCard('التحليلات والقراءات', 'متابعة ومقارنة الروايات', Icons.bar_chart),
        const SizedBox(height: 20),
        Row(
          children: [
            const Text('آخر الأخبار',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cream)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.refresh, color: gold), onPressed: load),
          ],
        ),
        const SizedBox(height: 8),
        newsList(filtered(null), 'تعذر جلب الأخبار، تأكد من الاتصال واضغط تحديث.'),
      ],
    );
  }

  Widget listBody(String title, List<NewsItem> list, String emptyText) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cream)),
        const SizedBox(height: 12),
        newsList(list, emptyText),
      ],
    );
  }


  Widget harvestBody() {
    final now = DateTime.now();
    final today = items.where((i) => i.date != null && now.difference(i.date!).inHours < 24).toList();
    final groups = <String, List<NewsItem>>{
      'اليمن': today.where((i) => i.country == 'اليمن' || i.category == 'اليمن').toList(),
      'العالم العربي': today.where((i) => i.category == 'العالم العربي' && i.country != 'اليمن').toList(),
      'العالم': today.where((i) => i.category == 'العالم').toList(),
    };
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        const Text('حصاد اليوم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cream)),
        const Spacer(),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: deep),
          icon: const Icon(Icons.copy), label: const Text('نسخ الحصاد'),
          onPressed: () async {
            final buf = StringBuffer()..writeln('حصاد الأخبار | ${now.day}/${now.month}/${now.year}');
            final used = <String>{};
            groups.forEach((name, list) {
              if (list.isEmpty) return;
              buf.writeln('\n$name'); var n = 1;
              for (final i in list.take(15)) { buf.writeln('${n++}- ${i.country}: ${i.source}: ${i.title}'); used.add(i.source); }
            });
            buf.writeln('\nالمصادر:');
            for (final src in used) buf.writeln('$src، ${now.day}/${now.month}/${now.year}');
            await Clipboard.setData(ClipboardData(text: buf.toString()));
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ الحصاد، الصقه في القناة')));
          }),
      ]),
      const SizedBox(height: 12),
      if (loading) const Center(child: CircularProgressIndicator(color: cream))
      else ...groups.entries.where((e) => e.value.isNotEmpty).expand((e) => [
        Padding(padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(e.key, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: gold))),
        ...e.value.take(15).map(newsCard),
      ]),
    ]);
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
      body = harvestBody();
    } else {
      body = listBody('الأرشيف',
          items.where((i) => saved.contains(i.key)).toList(),
          'الأرشيف فارغ، اضغط علامة الحفظ على أي خبر لحفظه هنا.');
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: deep,
        title: const Text('صرح الإعلام الرقمي',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.admin_panel_settings, color: gold),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(
                builder: (_) => const Directionality(textDirection: TextDirection.rtl, child: AdminPage())));
              load();
            }),
        ],
      ),
      body: RefreshIndicator(onRefresh: load, child: body),
      bottomNavigationBar: NavigationBar(
        backgroundColor: deep,
        indicatorColor: gold,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() {
          tab = i;
          if (i == 1) category = 'اليمن';
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.bolt), label: 'الرصد'),
          NavigationDestination(icon: Icon(Icons.newspaper), label: 'الحصاد'),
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
          if (item.image.isNotEmpty) ...[
            ClipRRect(borderRadius: BorderRadius.circular(18),
              child: Image.network(item.image, height: 220, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink())),
            const SizedBox(height: 16),
          ],
          Text('${item.country}: ${item.source}',
              style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          Text(item.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cream, height: 1.6)),
          const SizedBox(height: 8),
          Text(timeAgo(item.date), style: const TextStyle(color: muted)),
          if (item.desc.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(item.desc, style: const TextStyle(fontSize: 17, height: 1.8, color: cream)),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: deep),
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
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: gold,
                  side: const BorderSide(color: goldDark)),
              icon: const Icon(Icons.link),
              label: const Text('نسخ رابط المصدر'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: item.link));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ رابط المصدر')));}
              },
            ),
          ],
        ],
      ),
    );
  }
}


class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override State<AdminPage> createState() => _AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
  final country = TextEditingController(text: 'اليمن');
  final city = TextEditingController();
  String newsType = 'عاجل';
  String verify = 'منسوب لمصدره';
  final source = TextEditingController(text: 'صرح الإعلام الرقمي');
  final title = TextEditingController();
  final desc = TextEditingController();
  final githubToken = TextEditingController();
  final botToken = TextEditingController();
  String status = '';
  bool busy = false;
  List<dynamic> myNews = <dynamic>[];
  String? publishedSha;
  int? editingIndex;
  @override void initState() { super.initState(); loadTokens(); }
  Future<void> loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      githubToken.text = prefs.getString('githubToken') ?? '';
      botToken.text = prefs.getString('botToken') ?? '';
    });
    if (githubToken.text.trim().isNotEmpty) loadMine();
  }
  static const publishedApi =
      'https://api.github.com/repos/ELYemendz/yemendz-app/contents/published.json';
  Future<bool> loadMine() async {
    if (githubToken.text.trim().isEmpty) return false;
    final client = HttpClient();
    try {
      final req = await client.getUrl(Uri.parse(publishedApi));
      req.headers.set('Authorization', 'Bearer ${githubToken.text.trim()}');
      req.headers.set('Accept', 'application/vnd.github+json');
      req.headers.set('User-Agent', 'SarhDigitalMedia');
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) return false;
      final data = jsonDecode(body) as Map<String, dynamic>;
      publishedSha = data['sha']?.toString();
      final content = (data['content']?.toString() ?? '').replaceAll('\n', '');
      final list = content.isEmpty ? <dynamic>[] : jsonDecode(utf8.decode(base64Decode(content))) as List;
      if (!mounted) return true;
      setState(() => myNews = list);
      return true;
    } catch (_) { return false; } finally { client.close(force: true); }
  }
  Future<bool> saveList(List<dynamic> list, String message) async {
    final client = HttpClient();
    try {
      final req = await client.putUrl(Uri.parse(publishedApi));
      req.headers.set('Authorization', 'Bearer ${githubToken.text.trim()}');
      req.headers.set('Accept', 'application/vnd.github+json');
      req.headers.set('User-Agent', 'SarhDigitalMedia');
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'message': message,
        'content': base64Encode(utf8.encode(jsonEncode(list))),
        if (publishedSha != null) 'sha': publishedSha}));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200 && res.statusCode != 201) return false;
      try {
        final data = jsonDecode(body) as Map<String, dynamic>;
        publishedSha = (data['content'] as Map<String, dynamic>?)?['sha']?.toString() ?? publishedSha;
      } catch (_) {}
      return true;
    } catch (_) { return false; } finally { client.close(force: true); }
  }
  Future<void> deleteMine(int index) async {
    final item = myNews[index] as Map<String, dynamic>;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Directionality(textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: panel,
          title: const Text('مسح الخبر؟', style: TextStyle(color: cream)),
          content: Text(item['title']?.toString() ?? '',
              style: const TextStyle(color: muted, height: 1.6)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء')),
            TextButton(onPressed: () => Navigator.pop(context, true),
                child: const Text('امسح', style: TextStyle(color: Colors.redAccent))),
          ],
        )),
    );
    if (ok != true) return;
    setState(() { busy = true; status = 'جاري المسح...'; });
    final loaded = await loadMine();
    var done = false;
    if (loaded && index < myNews.length) {
      final list = List<dynamic>.from(myNews)..removeAt(index);
      done = await saveList(list, 'مسح خبر من التطبيق');
      if (done) setState(() { myNews = list; editingIndex = null; });
    }
    setState(() { busy = false; status = done ? 'تم مسح الخبر من التطبيق' : 'فشل المسح، تأكد من رمز GitHub'; });
  }
  void editMine(int index) {
    final item = myNews[index] as Map<String, dynamic>;
    setState(() {
      editingIndex = index;
      country.text = item['country']?.toString() ?? 'اليمن';
      city.text = item['city']?.toString() ?? '';
      newsType = item['type']?.toString() ?? 'عاجل';
      verify = item['verify']?.toString() ?? 'منسوب لمصدره';
      source.text = item['source']?.toString() ?? 'صرح الإعلام الرقمي';
      title.text = item['title']?.toString() ?? '';
      desc.text = item['desc']?.toString() ?? '';
      status = 'أنت تعدل خبر منشور، عدل فوق واضغط التطبيق فقط لحفظ التعديل';
    });
  }
  Future<void> saveTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('githubToken', githubToken.text.trim());
    await prefs.setString('botToken', botToken.text.trim());
  }
  String get newsText {
    final now = DateTime.now();
    final h = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final time = '$h:${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'صباحاً' : 'مساءً'}';
    final icon = newsType == 'عاجل' ? '🔴' : newsType == 'بيان رسمي' ? '📄' : newsType == 'ترجمة عبرية' ? '🌐' : '📰';
    final place = city.text.trim().isEmpty ? country.text.trim() : '${country.text.trim()} – ${city.text.trim()}';
    return '$icon $newsType | $place\n\n${title.text.trim()}'
        '${desc.text.trim().isEmpty ? '' : '\n\n${desc.text.trim()}'}'
        '\n\nالمصدر: ${source.text.trim()}\nالوقت: $time\nالحالة: $verify\n\nصرح الإعلام الرقمي';
  }

  Future<bool> publishApp() async {
    if (!await loadMine()) return false;
    final list = List<dynamic>.from(myNews);
    final old = (editingIndex != null && editingIndex! < list.length)
        ? list[editingIndex!] as Map<String, dynamic> : null;
    final item = {'country': country.text.trim(), 'city': city.text.trim(), 'type': newsType, 'verify': verify, 'source': source.text.trim(),
      'title': title.text.trim(), 'desc': desc.text.trim(),
      'link': old?['link']?.toString() ?? '', 'image': old?['image']?.toString() ?? '',
      'category': country.text.trim() == 'اليمن' ? 'اليمن' : 'العالم العربي',
      'date': old?['date']?.toString() ?? DateTime.now().toUtc().toIso8601String()};
    if (old != null) { list[editingIndex!] = item; } else { list.insert(0, item); }
    final done = await saveList(list, old != null ? 'تعديل خبر من التطبيق' : 'نشر خبر من التطبيق');
    if (done && mounted) setState(() { myNews = list; editingIndex = null; });
    return done;
  }

  Future<bool> publishChannel() async {
    final client = HttpClient();
    try {
      final req = await client.postUrl(Uri.parse(
          'https://api.telegram.org/bot${botToken.text.trim()}/sendMessage'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'chat_id': channelHandle, 'text': newsText}));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      return res.statusCode == 200 && body.contains('"ok":true');
    } catch (_) { return false; } finally { client.close(force: true); }
  }

  Future<void> run(bool app, bool channel) async {
    if (title.text.trim().isEmpty) { setState(() => status = 'اكتب متن الخبر أولاً'); return; }
    if (app && githubToken.text.trim().isEmpty) { setState(() => status = 'الصق رمز GitHub للنشر في التطبيق'); return; }
    final toChannel = channel && editingIndex == null;
    if (toChannel && botToken.text.trim().isEmpty) { setState(() => status = 'الصق رمز البوت للنشر في القناة'); return; }
        await saveTokens();
setState(() { busy = true; status = 'جاري النشر...'; });
    final results = <String>[];
    if (app) results.add(await publishApp() ? 'التطبيق: تم الحفظ' : 'التطبيق: فشل، تأكد من رمز GitHub');
    if (toChannel) results.add(await publishChannel() ? 'القناة: تم النشر' : 'القناة: فشل، تأكد أن البوت مشرف في القناة');
    setState(() { busy = false; status = results.join('\n'); });
  }

  Widget choice(String label, String value, List<String> options, ValueChanged<String> onPick) {
    return Padding(padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(value: options.contains(value) ? value : options.first,
        dropdownColor: panel, style: const TextStyle(color: cream),
        decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: muted),
          filled: true, fillColor: panel,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: goldDark, width: 0.7))),
        items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: (v) { if (v != null) setState(() => onPick(v)); }));
  }
  Widget field(TextEditingController c, String label, {int lines = 1, bool obscure = false}) {
    return Padding(padding: const EdgeInsets.only(bottom: 12),
      child: TextField(controller: c, maxLines: lines, obscureText: obscure,
        style: const TextStyle(color: cream),
        decoration: InputDecoration(labelText: label,
          labelStyle: const TextStyle(color: muted),
          filled: true, fillColor: panel,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: goldDark, width: 0.7)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: gold, width: 1.2)))));
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: deep, iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('الإدارة والنشر', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('انشر في التطبيق عند الجمهور، أو في قناتك $channelHandle، أو الاثنين. الرموز تنحفظ في جوالك بس، تلصقها أول مرة وبعدها تلقاها جاهزة. لا ترسلها لأحد.',
            style: TextStyle(fontSize: 15, height: 1.6)),
        const SizedBox(height: 16),
        choice('نوع الخبر', newsType, const ['عاجل', 'خبر', 'بيان رسمي', 'ترجمة عبرية', 'متابعة'], (v) => newsType = v),
        field(country, 'الدولة'),
        field(city, 'المدينة (اختياري)'),
        field(source, 'المصدر أو المتحدث'),
        choice('حالة التأكد', verify, const ['منسوب لمصدره', 'مؤكد', 'قيد التحقق'], (v) => verify = v),
        field(title, 'متن الخبر', lines: 3),
        field(desc, 'تفاصيل إضافية (اختياري)', lines: 4),
        field(githubToken, 'رمز GitHub (للنشر في التطبيق)', obscure: true),
        field(botToken, 'رمز بوت تلغرام (للنشر في القناة)', obscure: true),
        ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14)),
          icon: const Icon(Icons.publish), label: const Text('انشر في الاثنين'),
          onPressed: busy ? null : () => run(true, true)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: busy ? null : () => run(true, false),
              child: const Text('التطبيق فقط'))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: busy ? null : () => run(false, true),
              child: const Text('القناة فقط'))),
        ]),
        const SizedBox(height: 6),
        TextButton.icon(icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          label: const Text('مسح الرموز المحفوظة', style: TextStyle(color: Colors.redAccent)),
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('githubToken');
            await prefs.remove('botToken');
            setState(() { githubToken.clear(); botToken.clear(); status = 'تم مسح الرموز من الجوال'; });
          }),
        const SizedBox(height: 6),
        Text(status, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: gold, height: 1.6)),
        if (editingIndex != null)
          TextButton.icon(icon: const Icon(Icons.close, color: muted),
            label: const Text('إلغاء التعديل', style: TextStyle(color: muted)),
            onPressed: () => setState(() { editingIndex = null; title.clear(); desc.clear(); status = ''; })),
        const SizedBox(height: 20),
        const Divider(color: goldDark),
        Row(children: [
          const Text('أخباري المنشورة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cream)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.refresh, color: gold),
              onPressed: busy ? null : () async {
                final ok = await loadMine();
                setState(() => status = ok ? '' : 'ما قدرت أجيب أخبارك، تأكد من رمز GitHub');
              }),
        ]),
        const Text('ذي أخبارك أنت في التطبيق، تقدر تعدلها وتمسحها. أخبار المصادر ما تنمسح لأنها من المصدر نفسه.',
            style: TextStyle(color: muted, height: 1.6)),
        const SizedBox(height: 12),
        if (myNews.isEmpty)
          const Text('ما في أخبار منشورة منك، أو اضغط التحديث فوق بعد ما تلصق رمز GitHub.',
              style: TextStyle(color: muted, height: 1.6))
        else
          ...myNews.asMap().entries.map((e) {
            final item = e.value as Map<String, dynamic>;
            return Card(
              color: panel, elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: goldDark, width: 0.7)),
              child: ListTile(
                title: Text(item['title']?.toString() ?? '',
                    style: const TextStyle(color: cream, fontWeight: FontWeight.bold, height: 1.5)),
                subtitle: Text('${item['country'] ?? ''}: ${item['source'] ?? ''}',
                    style: const TextStyle(color: gold)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit, color: gold),
                      onPressed: busy ? null : () => editMine(e.key)),
                  IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: busy ? null : () => deleteMine(e.key)),
                ]),
              ),
            );
          }),
      ]),
    );
  }
}
