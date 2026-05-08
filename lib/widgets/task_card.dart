import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../model/task_model.dart';

class TaskCard extends StatelessWidget {
	final Task task;
	final VoidCallback onToggle;

	const TaskCard({super.key, required this.task, required this.onToggle});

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
				onTap: onToggle,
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
