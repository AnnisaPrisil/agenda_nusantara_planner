import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../database/db_helper.dart';
import '../model/task_model.dart';
import '../widgets/task_card.dart';

// ============================================================
// TaskScreen: Halaman Tugas (menu kedua bottom nav)
// - Filter tab: Semua | Penting | Biasa
// - FAB untuk buka modal tambah tugas
// - Modal dengan: judul, deskripsi, kategori, datepicker
// - Swipe to delete
// ============================================================

class TaskScreen extends StatefulWidget {
  final VoidCallback onTaskChanged; // dipanggil ke beranda agar refresh

  const TaskScreen({super.key, required this.onTaskChanged});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  List<Task> _allTasks = [];
  String _selectedFilter = 'Semua'; // Semua | Penting | Biasa
  bool _isLoading = true;

  final List<String> _filters = ['Semua', 'Penting', 'Biasa'];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final db = DBHelper();
    final tasks = await db.getAllTasks();
    setState(() {
      _allTasks = tasks;
      _isLoading = false;
    });
  }

  // Ambil list sesuai filter aktif
  List<Task> get _filteredTasks {
    if (_selectedFilter == 'Penting') {
      return _allTasks.where((t) => t.kategori == 'penting').toList();
    } else if (_selectedFilter == 'Biasa') {
      return _allTasks.where((t) => t.kategori == 'biasa').toList();
    }
    return _allTasks;
  }

  // Toggle status selesai
  Future<void> _toggleDone(Task task) async {
    final db = DBHelper();
    await db.toggleTaskDone(task.id!, task.isDone == 1 ? 0 : 1);
    _loadTasks();
    widget.onTaskChanged();
  }

  // Hapus tugas dengan konfirmasi
  Future<void> _deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Tugas?',
          style: TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        content: Text(
          '"${task.judul}" akan dihapus permanen.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade500,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper().deleteTask(task.id!);
      _loadTasks();
      widget.onTaskChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tugas berhasil dihapus'),
          backgroundColor: Colors.red.shade500,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  // Buka modal tambah tugas
  void _showAddTaskModal() {
    final initialKategori = _selectedFilter == 'Penting'
        ? 'penting'
        : _selectedFilter == 'Biasa'
            ? 'biasa'
            : 'none';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTaskModal(
        onSaved: () {
          _loadTasks();
          widget.onTaskChanged();
        },
        initialKategori: initialKategori,
        lockKategori: true,
      ),
    );
  }

  void _showTaskDetail(Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskDetailSheet(task: task),
    );
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _parseDueDate(Task task) {
    try {
      return DateTime.parse(task.dueDate);
    } catch (_) {
      return DateTime.now();
    }
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<Task> _sortByDate(List<Task> tasks) {
    final sorted = List<Task>.from(tasks);
    sorted.sort((a, b) => _parseDueDate(a).compareTo(_parseDueDate(b)));
    return sorted;
  }

  List<Task> _getTodayPending(List<Task> tasks) {
    final today = _dateOnly(DateTime.now());
    final result = tasks.where((task) {
      final date = _dateOnly(_parseDueDate(task));
      final isDone = task.isDone == 1;
      return !isDone && (date.isBefore(today) || _isSameDate(date, today));
    }).toList();
    return _sortByDate(result);
  }

  List<Task> _getUpcoming(List<Task> tasks) {
    final today = _dateOnly(DateTime.now());
    final result = tasks.where((task) {
      final date = _dateOnly(_parseDueDate(task));
      final isDone = task.isDone == 1;
      return !isDone && date.isAfter(today);
    }).toList();
    return _sortByDate(result);
  }

  List<Task> _getDoneToday(List<Task> tasks) {
    final today = _dateOnly(DateTime.now());
    final result = tasks.where((task) {
      final date = _dateOnly(_parseDueDate(task));
      final isDone = task.isDone == 1;
      return isDone && _isSameDate(date, today);
    }).toList();
    return _sortByDate(result);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTasks;
    final todayPending = _getTodayPending(filtered);
    final upcoming = _getUpcoming(filtered);
    final doneToday = _getDoneToday(filtered);
    final isAll = _selectedFilter == 'Semua';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.skyBlue,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Tugas Saya'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadTasks,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter Tab horizontal ──
          _buildFilterTabs(),

          // ── Teks motivasi (hanya di tab Semua) ──
          if (_selectedFilter == 'Semua')
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.aqua.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppColors.aqua.withOpacity(0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.tips_and_updates_rounded,
                        color: AppColors.skyBlue, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Segera kerjakan tugasmu jangan ditunda',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── List tugas ──
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.skyBlue))
                : filtered.isEmpty
                    ? _buildEmptyStateForFilter()
                    : RefreshIndicator(
                        onRefresh: _loadTasks,
                        color: AppColors.skyBlue,
                        child: isAll
                            ? _buildGroupedList(
                                todayPending: todayPending,
                                upcoming: upcoming,
                                doneToday: doneToday,
                              )
                            : _buildFlatList(filtered),
                      ),
          ),
        ],
      ),

      // ── FAB tambah tugas ──
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskModal,
        backgroundColor: AppColors.skyBlue,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  // ── Filter tab capsule ────────────────────────────────────
  Widget _buildFilterTabs() {
    return Container(
      color: AppColors.skyBlue,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: _filters.map((filter) {
          final isActive = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isActive ? AppColors.white : AppColors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? AppColors.skyBlue
                      : AppColors.white,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGroupedList({
    required List<Task> todayPending,
    required List<Task> upcoming,
    required List<Task> doneToday,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
      children: [
        _buildGroupHeader('Hari ini', todayPending.length),
        if (todayPending.isEmpty)
          _buildSectionEmpty('Belum ada tugas untuk dikerjakan hari ini')
        else
          ...todayPending.map(_buildDismissibleTask).toList(),
        const SizedBox(height: 16),
        _buildUpcomingSection(upcoming),
        const SizedBox(height: 16),
        _buildGroupHeader('Selesai Hari Ini', doneToday.length),
        if (doneToday.isEmpty)
          _buildSectionEmpty('Belum ada tugas selesai hari ini')
        else
          ...doneToday.map(_buildDismissibleTask).toList(),
      ],
    );
  }

  Widget _buildFlatList(List<Task> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        return _buildDismissibleTask(tasks[index]);
      },
    );
  }

  Widget _buildUpcomingSection(List<Task> tasks) {
    return Theme(
      data:
          Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 8),
        title: _buildGroupHeaderRow('Yang akan datang', tasks.length),
        trailing: const Icon(Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary),
        children: tasks.isEmpty
            ? [_buildSectionEmpty('Belum ada tugas yang akan datang')]
            : tasks.map(_buildDismissibleTask).toList(),
      ),
    );
  }

  Widget _buildGroupHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _buildGroupHeaderRow(title, count),
    );
  }

  Widget _buildGroupHeaderRow(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        _buildCountChip(count),
      ],
    );
  }

  Widget _buildCountChip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(
        count.toString(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildSectionEmpty(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textHint,
        ),
      ),
    );
  }

  Widget _buildDismissibleTask(Task task) {
    return Dismissible(
      key: Key(task.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline_rounded,
                color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text(
              'Hapus',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        await _deleteTask(task);
        return false;
      },
      child: _buildTaskItem(task),
    );
  }

  Widget _buildTaskItem(Task task) {
    final isPenting = task.kategori == 'penting';
    final isBiasa = task.kategori == 'biasa';
    final categoryLabel =
      isPenting ? 'Penting' : isBiasa ? 'Biasa' : 'Tidak ada kategori';
    final categoryColor = isPenting
      ? AppColors.important
      : isBiasa
        ? AppColors.skyBlue
        : AppColors.steel;
    final isDone = task.isDone == 1;
    final hasDescription = task.deskripsi.trim().isNotEmpty;
    final dueDate = _parseDueDate(task);
    final isOverdue = _dateOnly(dueDate)
        .isBefore(_dateOnly(DateTime.now())) && !isDone;

    return GestureDetector(
      onTap: () => _showTaskDetail(task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDone
              ? AppColors.white.withOpacity(0.8)
              : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: isDone,
              onChanged: (_) => _toggleDone(task),
              shape: const CircleBorder(),
              activeColor: categoryColor,
              checkColor: Colors.white,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.judul,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDone
                                ? AppColors.textHint
                                : AppColors.textPrimary,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      _buildCategoryBadge(categoryLabel, categoryColor),
                    ],
                  ),
                  if (hasDescription) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.deskripsi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDone
                            ? AppColors.textHint
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 12, color: AppColors.textHint),
                      const SizedBox(width: 6),
                      Text(
                        _formatDate(dueDate),
                        style: TextStyle(
                          fontSize: 11,
                          color: isOverdue
                              ? AppColors.important
                              : AppColors.textHint,
                          fontWeight:
                              isOverdue ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat('dd-MM', 'id_ID').format(date);
    } catch (_) {
      return date.toIso8601String().substring(0, 10);
    }
  }

  Widget _buildEmptyStateForFilter() {
    if (_selectedFilter == 'Penting') {
      return _buildEmptyIllustration(
        asset: 'assets/images/icontask1.png',
        title: 'Belum ada tugas penting',
        message: 'Tugas penting akan muncul di sini',
      );
    }

    if (_selectedFilter == 'Biasa') {
      return _buildEmptyIllustration(
        asset: 'assets/images/icontask2.png',
        title: 'Belum ada tugas biasa',
        message: 'Tambahkan tugas agar daftar ini terisi',
      );
    }

    return _buildEmptyState();
  }

  Widget _buildEmptyIllustration({
    required String asset,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 70,
            color: AppColors.textHint.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada tugas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tekan tombol + untuk menambah tugas',
            style: TextStyle(fontSize: 13, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// _AddTaskModal: Modal popup tambah tugas
// ============================================================

class _AddTaskModal extends StatefulWidget {
  final VoidCallback onSaved;
  final String initialKategori;
  final bool lockKategori;

  const _AddTaskModal({
    required this.onSaved,
    required this.initialKategori,
    required this.lockKategori,
  });

  @override
  State<_AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<_AddTaskModal> {
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();

  late String _selectedKategori;
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedKategori = widget.initialKategori;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _openDatePickerSheet() async {
    final today = DateTime.now();
    DateTime tempDate = _selectedDate ?? DateTime(today.year, today.month, today.day);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  CalendarDatePicker(
                    key: ValueKey(tempDate),
                    initialDate: tempDate,
                    firstDate: DateTime(today.year, today.month, today.day),
                    lastDate: DateTime(2030),
                    onDateChanged: (date) {
                      setModalState(() => tempDate = date);
                      setState(() => _selectedDate = date);
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildQuickChip(
                        label: 'Hari ini',
                        date: DateTime(today.year, today.month, today.day),
                        selected: tempDate,
                        onSelected: (date) {
                          setModalState(() => tempDate = date);
                          setState(() => _selectedDate = date);
                        },
                      ),
                      _buildQuickChip(
                        label: 'Besok',
                        date: DateTime(today.year, today.month, today.day)
                            .add(const Duration(days: 1)),
                        selected: tempDate,
                        onSelected: (date) {
                          setModalState(() => tempDate = date);
                          setState(() => _selectedDate = date);
                        },
                      ),
                      _buildQuickChip(
                        label: '3 Hari Kemudian',
                        date: DateTime(today.year, today.month, today.day)
                            .add(const Duration(days: 3)),
                        selected: tempDate,
                        onSelected: (date) {
                          setModalState(() => tempDate = date);
                          setState(() => _selectedDate = date);
                        },
                      ),
                      _buildQuickChip(
                        label: '5 Hari Kemudian',
                        date: DateTime(today.year, today.month, today.day)
                            .add(const Duration(days: 5)),
                        selected: tempDate,
                        onSelected: (date) {
                          setModalState(() => tempDate = date);
                          setState(() => _selectedDate = date);
                        },
                      ),
                      _buildQuickChip(
                        label: 'Hari Minggu ini',
                        date: _getSundayThisWeek(today),
                        selected: tempDate,
                        onSelected: (date) {
                          setModalState(() => tempDate = date);
                          setState(() => _selectedDate = date);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('BATAL'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _selectedDate = tempDate);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.skyBlue,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('SELESAI'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  DateTime _getSundayThisWeek(DateTime today) {
    final base = DateTime(today.year, today.month, today.day);
    final daysToSunday = DateTime.sunday - base.weekday;
    return base.add(Duration(days: daysToSunday));
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildQuickChip({
    required String label,
    required DateTime date,
    required DateTime selected,
    required ValueSetter<DateTime> onSelected,
  }) {
    final isSelected = _isSameDate(date, selected);
    return GestureDetector(
      onTap: () => onSelected(date),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.skyBlue.withOpacity(0.2)
              : AppColors.background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.skyBlue : AppColors.divider,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.skyBlue : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  // Simpan tugas ke SQLite
  Future<void> _saveTask() async {
    final judul = _judulController.text.trim();
    if (judul.isEmpty) {
      _showSnack('Judul tugas tidak boleh kosong', isError: true);
      return;
    }
    if (_selectedDate == null) {
      _showSnack('Pilih tanggal deadline terlebih dahulu', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final task = Task(
      judul: judul,
      deskripsi: _deskripsiController.text.trim(),
      dueDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
      kategori: _selectedKategori,
      createdAt: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    await DBHelper().insertTask(task);

    setState(() => _isLoading = false);

    widget.onSaved();

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Tugas berhasil ditambahkan!'),
        backgroundColor: AppColors.skyBlue,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? Colors.red.shade600 : AppColors.skyBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Agar keyboard tidak menutup modal
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),

            // Judul modal
            const Text(
              'Tambah Tugas Baru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 20),

            // ── Pilihan kategori ──
            _buildLabel('KATEGORI'),
            const SizedBox(height: 8),
            widget.lockKategori
                ? _buildLockedKategori()
                : Row(
                    children: [
                      _buildKategoriChip(
                          'biasa', 'Biasa', AppColors.skyBlue),
                      const SizedBox(width: 10),
                      _buildKategoriChip(
                          'penting', 'Penting', AppColors.important),
                    ],
                  ),

            const SizedBox(height: 18),

            // ── Input judul ──
            _buildLabel('JUDUL TUGAS'),
            const SizedBox(height: 8),
            TextField(
              controller: _judulController,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Contoh: Kerjakan laporan',
                filled: true,
                fillColor: AppColors.background,
                prefixIcon:
                    const Icon(Icons.title_rounded, color: AppColors.skyBlue, size: 20),
              ),
            ),

            const SizedBox(height: 16),

            // ── Input deskripsi ──
            _buildLabel('DESKRIPSI'),
            const SizedBox(height: 8),
            TextField(
              controller: _deskripsiController,
              maxLines: 3,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Tambahkan deskripsi...',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.skyBlue, width: 1.5),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Deadline ──
            _buildLabel('DEADLINE'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _openDatePickerSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedDate != null
                        ? AppColors.skyBlue
                        : AppColors.divider,
                    width: _selectedDate != null ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      color: _selectedDate != null
                          ? AppColors.skyBlue
                          : AppColors.textHint,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _selectedDate != null
                          ? DateFormat('dd MMMM yyyy', 'id_ID')
                              .format(_selectedDate!)
                          : 'Pilih tanggal',
                      style: TextStyle(
                        color: _selectedDate != null
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_drop_down_rounded,
                        color: AppColors.textHint),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Tombol Simpan ──
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveTask,
                icon: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(_isLoading ? 'Menyimpan...' : 'SIMPAN TUGAS'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.skyBlue,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Chip pilih kategori
  Widget _buildKategoriChip(
      String value, String label, Color color) {
    final isSelected = _selectedKategori == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedKategori = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Icon(Icons.check_circle_rounded,
                  color: AppColors.white, size: 14),
            if (isSelected) const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedKategori() {
    final label = _kategoriLabel(_selectedKategori);
    final color = _kategoriColor(_selectedKategori);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.label_rounded, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _kategoriLabel(String value) {
    if (value == 'penting') return 'Penting';
    if (value == 'biasa') return 'Biasa';
    return 'Tidak ada kategori';
  }

  Color _kategoriColor(String value) {
    if (value == 'penting') return AppColors.important;
    if (value == 'biasa') return AppColors.skyBlue;
    return AppColors.steel;
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 1.2,
      ),
    );
  }
}