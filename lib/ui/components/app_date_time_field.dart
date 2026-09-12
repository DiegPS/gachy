import 'package:flutter/material.dart';

import '../../core/formatting/app_date_time_formatter.dart';
import 'app_button.dart';

class AppDateTimeField extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime>? onChanged;

  const AppDateTimeField({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label),
        const SizedBox(height: 6),
        AppButton(
          label: AppDateTimeFormatter.of(context).localDateTime(value),
          variant: AppButtonVariant.secondary,
          icon: const Icon(Icons.calendar_today_outlined),
          onPressed: onChanged == null
              ? null
              : () async {
                  final local = value.toLocal();
                  final date = await showDatePicker(
                    context: context,
                    initialDate: local,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (date == null || !context.mounted) return;
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(local),
                  );
                  if (time != null) {
                    onChanged!(
                      DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      ).toUtc(),
                    );
                  }
                },
        ),
      ],
    ),
  );
}
