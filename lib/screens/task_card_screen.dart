import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../model/task_model.dart';

// ============================================================
// TaskCard: Widget kartu untuk setiap tugas di list
// - Warna merah soft untuk penting
// - Warna biru sky untuk biasa
// - Checkbox toggle selesai
// ============================================================

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback? onOpenDetail;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final isPenting = task.kategori == 'penting';

    // Warna kategori: merah soft (penting) vs biru sky (biasa)
    final categoryColor =
        isPenting ? AppColors.important : AppColors.skyBlue;

    final isDone = task.isDone == 1;
    final hasDescription = task.deskripsi.trim().isNotEmpty;

    // Format tanggal tampilan
    String formattedDate = task.dueDate;
    try {
      final date = DateTime.parse(task.dueDate);
      formattedDate = DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (_) {}

    final detailHandler = onOpenDetail ?? onToggle;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDone ? AppColors.white.withOpacity(0.6) : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone ? AppColors.divider : categoryColor.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withOpacity(isDone ? 0.03 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        onTap: detailHandler,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // ── Checkbox custom ──
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDone ? categoryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color:
                          isDone ? categoryColor : AppColors.divider,
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 16)
                      : null,
                ),
              ),

              const SizedBox(width: 14),

              // ── Konten tugas ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul tugas
                    Text(
                      task.judul,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDone
                            ? AppColors.textHint
                            : AppColors.textPrimary,
                        // Coret jika selesai
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.textHint,
                      ),
                    ),

                    // Deskripsi (jika ada)
                    if (hasDescription) ...[
                      const SizedBox(height: 2),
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

                    // Baris bawah: deadline + badge kategori
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint,
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Badge kategori dengan warna sesuai
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isPenting ? 'Penting' : 'Biasa',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: categoryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Panah kanan
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: categoryColor.withOpacity(0.5),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}