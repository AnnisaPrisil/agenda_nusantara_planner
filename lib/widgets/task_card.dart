import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../model/task_model.dart';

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
		final isBiasa = task.kategori == 'biasa';
		final categoryLabel = isPenting
				? 'Penting'
				: isBiasa
						? 'Biasa'
						: 'Tidak ada kategori';
		final categoryColor = isPenting
				? AppColors.orange
				: isBiasa
						? AppColors.teal
						: AppColors.steel;
		final isDone = task.isDone == 1;
		final hasDescription = task.deskripsi.trim().isNotEmpty;

		String formattedDate = task.dueDate;
		try {
			final date = DateTime.parse(task.dueDate);
			formattedDate = DateFormat('dd MMM yyyy', 'id_ID').format(date);
		} catch (_) {}

		final detailHandler = onOpenDetail ?? onToggle;

		return Container(
			margin: const EdgeInsets.only(bottom: 12),
			decoration: BoxDecoration(
				color: isDone ? AppColors.white.withOpacity(0.7) : AppColors.white,
				borderRadius: BorderRadius.circular(16),
				border: Border.all(
					color: isDone ? AppColors.divider : categoryColor.withOpacity(0.2),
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
											color: isDone ? categoryColor : AppColors.divider,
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
							Expanded(
								child: Column(
									crossAxisAlignment: CrossAxisAlignment.start,
									children: [
										Text(
											task.judul,
											style: TextStyle(
												fontSize: 14,
												fontWeight: FontWeight.w600,
												color:
														isDone ? AppColors.textHint : AppColors.textPrimary,
												decoration: isDone ? TextDecoration.lineThrough : null,
												decorationColor: AppColors.textHint,
											),
										),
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
										Row(
											children: [
												const Icon(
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
												Container(
													padding: const EdgeInsets.symmetric(
															horizontal: 6, vertical: 2),
													decoration: BoxDecoration(
														color: categoryColor.withOpacity(0.1),
														borderRadius: BorderRadius.circular(4),
													),
													child: Text(
														categoryLabel,
														style: TextStyle(
															fontSize: 10,
															fontWeight: FontWeight.w600,
															color: categoryColor,
														),
													),
												),
											],
										),
									],
								),
							),
							Icon(
								Icons.arrow_forward_ios_rounded,
								color: categoryColor,
								size: 16,
							),
						],
					),
				),
			),
		);
	}
}

class TaskDetailSheet extends StatelessWidget {
	final Task task;

	const TaskDetailSheet({super.key, required this.task});

	String _formatDate(String raw) {
		try {
			final date = DateTime.parse(raw);
			return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
		} catch (_) {
			return raw;
		}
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

	@override
	Widget build(BuildContext context) {
		final label = _kategoriLabel(task.kategori);
		final color = _kategoriColor(task.kategori);
		final hasDescription = task.deskripsi.trim().isNotEmpty;
		final isDone = task.isDone == 1;

		return Container(
			padding: EdgeInsets.fromLTRB(
				20,
				12,
				20,
				24 + MediaQuery.of(context).viewInsets.bottom,
			),
			decoration: const BoxDecoration(
				color: AppColors.white,
				borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
			),
			child: SingleChildScrollView(
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Center(
							child: Container(
								width: 40,
								height: 4,
								margin: const EdgeInsets.only(bottom: 12),
								decoration: BoxDecoration(
									color: AppColors.divider,
									borderRadius: BorderRadius.circular(4),
								),
							),
						),
						Row(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Expanded(
									child: Text(
										task.judul,
										style: const TextStyle(
											fontSize: 18,
											fontWeight: FontWeight.w700,
											color: AppColors.textPrimary,
										),
									),
								),
								const SizedBox(width: 8),
								Container(
									padding: const EdgeInsets.symmetric(
										horizontal: 8, vertical: 4),
									decoration: BoxDecoration(
										color: color.withOpacity(0.12),
										borderRadius: BorderRadius.circular(12),
									),
									child: Text(
										label,
										style: TextStyle(
											fontSize: 11,
											fontWeight: FontWeight.w700,
											color: color,
										),
									),
								),
							],
						),
						const SizedBox(height: 10),
						Row(
							children: [
								const Icon(
									Icons.calendar_today_rounded,
									size: 14,
									color: AppColors.textHint,
								),
								const SizedBox(width: 6),
								Text(
									_formatDate(task.dueDate),
									style: const TextStyle(
										fontSize: 12,
										color: AppColors.textSecondary,
										fontWeight: FontWeight.w600,
									),
								),
								const SizedBox(width: 12),
								Container(
									padding: const EdgeInsets.symmetric(
										horizontal: 8, vertical: 3),
									decoration: BoxDecoration(
										color: isDone
											? AppColors.aqua.withOpacity(0.2)
											: AppColors.background,
										borderRadius: BorderRadius.circular(10),
										border: Border.all(
											color: isDone
												? AppColors.aqua.withOpacity(0.6)
												: AppColors.divider,
										),
									),
									child: Text(
										isDone ? 'Selesai' : 'Belum selesai',
										style: TextStyle(
											fontSize: 10,
											fontWeight: FontWeight.w700,
											color: isDone
												? AppColors.skyBlue
												: AppColors.textSecondary,
										),
									),
								),
							],
						),
						const SizedBox(height: 16),
						const Text(
							'DESKRIPSI',
							style: TextStyle(
								fontSize: 11,
								fontWeight: FontWeight.w700,
								color: AppColors.textSecondary,
								letterSpacing: 1.1,
							),
						),
						const SizedBox(height: 6),
						Text(
							hasDescription ? task.deskripsi : 'Tidak ada deskripsi',
							style: TextStyle(
								fontSize: 13,
								color: hasDescription
									? AppColors.textPrimary
									: AppColors.textHint,
								height: 1.4,
							),
						),
					],
				),
			),
		);
	}
}
