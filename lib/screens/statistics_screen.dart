import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/book_service.dart';
import '../models/book_model.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final BookService _bookService = BookService();
  final Color _primaryColor = const Color(0xFF16439C);

  bool _isLoading = true;
  int _totalBooks = 0;
  String _topGenre = '-';
  String _oldestYear = '-';
  String _newestYear = '-';

  Map<String, int> _genreCounts = {};
  Map<String, int> _yearCounts = {};

  final List<Color> _chartColors = [
    const Color(0xFF16439C), const Color(0xFF3B82F6), const Color(0xFF60A5FA),
    const Color(0xFF93C5FD), const Color(0xFFBFDBFE),
  ];

  @override
  void initState() {
    super.initState();
    _fetchAndCalculateStats();
  }

  Future<void> _fetchAndCalculateStats() async {
    try {
      List<Book> books = await _bookService.fetchBooks();
      if (books.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      int total = books.length;
      Map<String, int> gCounts = {};
      Map<String, int> yCounts = {};
      int oldest = 9999;
      int newest = -9999;

      for (var book in books) {
        String genre = book.genre ?? "Uncategorized";
        gCounts[genre] = (gCounts[genre] ?? 0) + 1;

        if (book.year != null) {
          if (book.year! < oldest) oldest = book.year!;
          if (book.year! > newest) newest = book.year!;
          int decade = (book.year! ~/ 10) * 10;
          String label = '${decade}s';
          yCounts[label] = (yCounts[label] ?? 0) + 1;
        }
      }

      String topG = '-';
      int maxG = 0;
      gCounts.forEach((key, value) {
        if (value > maxG) { maxG = value; topG = key; }
      });

      setState(() {
        _totalBooks = total; _topGenre = topG;
        _oldestYear = oldest == 9999 ? '-' : oldest.toString();
        _newestYear = newest == -9999 ? '-' : newest.toString();
        _genreCounts = gCounts; _yearCounts = yCounts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildStatCard(IconData icon, String value, String label, bool isDark, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _primaryColor.withOpacity(0.1)),
        boxShadow: [if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: _primaryColor, size: 24),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF6F6F8);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF16439C)),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.menu_book, color: Colors.white, size: 40),
                    const SizedBox(height: 10),
                    const Text('LibraTrack', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            ListTile(leading: const Icon(Icons.grid_view), title: const Text('Dashboard'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()))),
            ListTile(leading: const Icon(Icons.bar_chart), title: const Text('Statistics'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Row(
          children: [
            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: _primaryColor, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.menu_book, color: Colors.white, size: 20)),
            const SizedBox(width: 8),
            Text('LibraTrack', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: _primaryColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Library Statistics', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 4),
                  const Text('Insights and analytics of your reading journey.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2, 
                    children: [
                      _buildStatCard(Icons.menu_book, _totalBooks.toString(), 'Total Books', isDark, cardColor, textColor),
                      _buildStatCard(Icons.star, _topGenre, 'Top Genre', isDark, cardColor, textColor),
                      _buildStatCard(Icons.history, _oldestYear, 'Oldest Book', isDark, cardColor, textColor),
                      _buildStatCard(Icons.new_releases, _newestYear, 'Newest Book', isDark, cardColor, textColor),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Text('Books by Genre', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 12),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
                    child: _genreCounts.isEmpty
                        ? const Center(child: Text('Belum ada data', style: TextStyle(color: Colors.grey)))
                        : Row(
                            children: [
                              Expanded(
                                child: PieChart(
                                  PieChartData(
                                    sectionsSpace: 2, centerSpaceRadius: 40,
                                    sections: _genreCounts.entries.map((e) {
                                      int index = _genreCounts.keys.toList().indexOf(e.key);
                                      return PieChartSectionData(color: _chartColors[index % _chartColors.length], value: e.value.toDouble(), title: '${e.value}', radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white));
                                    }).toList(),
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: _genreCounts.entries.map((e) {
                                  int index = _genreCounts.keys.toList().indexOf(e.key);
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(children: [Container(width: 12, height: 12, color: _chartColors[index % _chartColors.length]), const SizedBox(width: 8), Text(e.key, style: TextStyle(fontSize: 12, color: textColor))]),
                                  );
                                }).toList(),
                              )
                            ],
                          ),
                  ),
                  const SizedBox(height: 24),

                  Text('Publication Timeline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 12),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.only(top: 24, bottom: 16, left: 16, right: 16),
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
                    child: _yearCounts.isEmpty
                        ? const Center(child: Text('Belum ada data tahun', style: TextStyle(color: Colors.grey)))
                        : BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              titlesData: FlTitlesData(
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      if (value.toInt() >= 0 && value.toInt() < _yearCounts.keys.length) {
                                        return Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(_yearCounts.keys.toList()[value.toInt()], style: TextStyle(fontSize: 10, color: textColor)));
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false), gridData: const FlGridData(show: false),
                              barGroups: _yearCounts.entries.map((e) {
                                int index = _yearCounts.keys.toList().indexOf(e.key);
                                return BarChartGroupData(x: index, barRods: [BarChartRodData(toY: e.value.toDouble(), color: _primaryColor, width: 20, borderRadius: BorderRadius.circular(4))]);
                              }).toList(),
                            ),
                          ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}