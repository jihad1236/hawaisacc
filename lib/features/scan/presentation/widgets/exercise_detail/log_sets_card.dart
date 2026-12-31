import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/scan/controller/exercise_detail_controller.dart';

import 'exercise_detail_colors.dart';
import 'exercise_section_card.dart';

/// Editable table to log reps / weight per set, with an "Add Set" button.
class LogSetsCard extends StatelessWidget {
  const LogSetsCard({
    super.key,
    required this.sets,
    required this.onRepsChanged,
    required this.onWeightChanged,
    required this.onToggleDone,
    required this.onAddSet,
  });

  final RxList<InlineWorkoutSetRow> sets;
  final void Function(int index, String value) onRepsChanged;
  final void Function(int index, String value) onWeightChanged;
  final void Function(int index) onToggleDone;
  final VoidCallback onAddSet;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return ExerciseSectionCard(
      title: 'Log Your Sets',
      icon: Icons.edit_note_rounded,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: c.cardAlt,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                _HeaderCell('SET', flex: 2, align: TextAlign.left, color: c.title),
                _HeaderCell('REPS', flex: 3, color: c.title),
                _HeaderCell('KG', flex: 3, color: c.title),
                _HeaderCell('DONE', flex: 2, color: c.title),
              ],
            ),
          ),
          SizedBox(height: 6.h),
          Obx(
            () => Column(
              children: [
                for (var i = 0; i < sets.length; i++)
                  _SetRow(
                    row: sets[i],
                    onRepsChanged: (v) => onRepsChanged(i, v),
                    onWeightChanged: (v) => onWeightChanged(i, v),
                    onToggleDone: () => onToggleDone(i),
                  ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: OutlinedButton.icon(
              onPressed: onAddSet,
              icon: Icon(
                Icons.add_rounded,
                color: AppColors.accent,
                size: 20.sp,
              ),
              label: Text(
                'Add Set',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: c.primarySoft,
                side: BorderSide(color: c.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(
    this.text, {
    required this.flex,
    required this.color,
    this.align = TextAlign.center,
  });

  final String text;
  final int flex;
  final Color color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: color,
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.row,
    required this.onRepsChanged,
    required this.onWeightChanged,
    required this.onToggleDone,
  });

  final InlineWorkoutSetRow row;
  final ValueChanged<String> onRepsChanged;
  final ValueChanged<String> onWeightChanged;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Set ${row.setNumber}',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: c.title,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: _NumberField(
              fieldKey: ValueKey('reps_${row.setNumber}'),
              initialValue: row.reps,
              onChanged: onRepsChanged,
              decimal: false,
            ),
          ),
          Expanded(
            flex: 3,
            child: _NumberField(
              fieldKey: ValueKey('weight_${row.setNumber}'),
              initialValue: row.weightKg,
              onChanged: onWeightChanged,
              decimal: true,
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: GestureDetector(
                onTap: onToggleDone,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 28.r,
                  height: 28.r,
                  decoration: BoxDecoration(
                    color: row.isCompleted
                        ? ExerciseDetailColors.primary
                        : c.inputFill,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: row.isCompleted
                          ? ExerciseDetailColors.primary
                          : AppColors.grey,
                      width: 1.6,
                    ),
                  ),
                  child: row.isCompleted
                      ? Icon(Icons.check_rounded, size: 18.sp, color: AppColors.onPrimary)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.initialValue,
    required this.onChanged,
    required this.decimal,
  });

  final Key fieldKey;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(color: c.border),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: SizedBox(
        height: 38.h,
        child: TextFormField(
          key: fieldKey,
          initialValue: initialValue,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          textAlign: TextAlign.center,
          onChanged: onChanged,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: c.title,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: c.inputFill,
            contentPadding: EdgeInsets.zero,
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(
                color: ExerciseDetailColors.primary,
                width: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
