import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../database/db_helper.dart';
import '../model/task_model.dart';

// ============================================================
// HomeScreen: Halaman Beranda
// - Greeting + nama user
// - Card ringkasan tugas (selesai / belum)
// - Statistik bar chart (Penyelesaian tugas harian)
// - Klasifikasi tugas 30 hari ke depan
// ============================================================

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

// State dibuat public agar MainScreen bisa memanggil loadData()
class HomeScreenState extends State<HomeScreen> {
  int _totalDone = 0;
  int _totalNotDone = 0;
  Map<String, int> _chartData = {};
  List<Task> _next30Tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Public agar bisa dipanggil dari MainScreen
  Future<void> loadData() async {
    setState(() => _isLoading = true);
    final db = DBHelper();
    final done = await db.countDone();
    final notDone = await db.countNotDone();
    final chart = await db.getDonePerDay();
    final next30 = await db.getTasksNext30Days();
    setState(() {
      _totalDone = done;
      _totalNotDone = notDone;
      _chartData = chart;
      _next30Tasks = next30;
      _isLoading = false;
    });
  }

  // Sapaan berdasarkan jam device
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadData,
          color: AppColors.skyBlue,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header gradient ──
                _buildHeader(dateStr),

                const SizedBox(height: 20),

                // ── Card ringkasan ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.skyBlue))
                      : _buildStatsRow(),
                ),

                const SizedBox(height: 20),

                // ── Grafik bar chart ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildChartCard(),
                ),

                const SizedBox(height: 20),

                // ── Klasifikasi 30 hari ke depan ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildClassificationSection(),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HEADER ───────────────────────────────────────────────
  Widget _buildHeader(String dateStr) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      decoration: const BoxDecoration(
        // Gradient California Beaches
        gradient: LinearGradient(
          colors: [Color(0xFF66C4FF), Color(0xFF66F4FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getGreeting()}, ${widget.username}! 👋',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dateStr,
                style: TextStyle(
                  color: AppColors.white.withOpacity(0.8),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.checklist_rounded,
              color: AppColors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  // ── STATS ROW ─────────────────────────────────────────────
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Tugas Selesai',
            value: _totalDone.toString(),
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.skyBlue,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildStatCard(
            label: 'Belum Selesai',
            value: _totalNotDone.toString(),
            icon: Icons.pending_outlined,
            color: AppColors.sandy,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ── BAR CHART ─────────────────────────────────────────────
  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.skyBlue.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul chart
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.aqua.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.bar_chart_rounded,
                    color: AppColors.skyBlue, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                'Penyelesaian tugas harian',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Bar chart (fl_chart)
          SizedBox(
            height: 140,
            child: _chartData.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bar_chart_outlined,
                            color: AppColors.textHint, size: 36),
                        const SizedBox(height: 8),
                        const Text(
                          'Belum ada data tugas selesai',
                          style: TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (_chartData.values.isEmpty
                              ? 5
                              : _chartData.values
                                      .reduce((a, b) => a > b ? a : b) +
                                  2)
                          .toDouble(),
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final keys = _chartData.keys.toList();
                              if (value.toInt() < keys.length) {
                                final date = keys[value.toInt()];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    date.length >= 5
                                        ? date.substring(5)
                                        : date,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            getTitlesWidget: (value, meta) {
                              if (value % 1 == 0) {
                                return Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.divider.withOpacity(0.6),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: _chartData.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.value.toDouble(),
                              // Gradasi aqua → sky blue
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF66C4FF),
                                  Color(0xFF66F4FF),
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              width: 18,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(6),
                                topRight: Radius.circular(6),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ── KLASIFIKASI 30 HARI ───────────────────────────────────
  Widget _buildClassificationSection() {
    // Pisahkan berdasarkan kategori
    final penting =
        _next30Tasks.where((t) => t.kategori == 'penting').toList();
    final biasa =
        _next30Tasks.where((t) => t.kategori == 'biasa').toList();

    // Deadline terdekat = tugas pertama (sudah urut by due_date ASC)
    final deadline = _next30Tasks.isNotEmpty ? _next30Tasks.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul section
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.sandy.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.calendar_month_rounded,
                  color: AppColors.sandy, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              'Klasifikasi Tugas 30 Hari ke Depan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 3 classification cards horizontal
        Row(
          children: [
            // Penting
            Expanded(
              child: _buildClassCard(
                icon: Icons.priority_high_rounded,
                label: 'Penting',
                count: penting.length,
                color: AppColors.important,
              ),
            ),
            const SizedBox(width: 10),
            // Biasa
            Expanded(
              child: _buildClassCard(
                icon: Icons.task_alt_rounded,
                label: 'Biasa',
                count: biasa.length,
                color: AppColors.skyBlue,
              ),
            ),
            const SizedBox(width: 10),
            // Deadline terdekat
            Expanded(
              child: _buildDeadlineCard(deadline),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildClassCard({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlineCard(Task? task) {
    String deadlineText = '-';
    if (task != null) {
      try {
        final d = DateTime.parse(task.dueDate);
        deadlineText = DateFormat('dd MMM', 'id_ID').format(d);
      } catch (_) {
        deadlineText = task.dueDate;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.steel.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.alarm_rounded,
              color: AppColors.steel, size: 22),
          const SizedBox(height: 8),
          Text(
            deadlineText,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.steel,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Terdekat',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}