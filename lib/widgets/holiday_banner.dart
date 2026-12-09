import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/holiday_model.dart';
import '../utils/date_helper.dart';

class HolidayBanner extends StatelessWidget {
  final HolidayModel holiday;
  final VoidCallback? onTap;

  const HolidayBanner({super.key, required this.holiday, this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color badgeColor = holiday.isNationalHoliday
        ? AppColors.error
        : AppColors.warning;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.celebration_outlined,
                  color: badgeColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      holiday.name,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateHelper.formatFullDate(holiday.date)} • ${holiday.categoryLabel}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.secondaryText,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
