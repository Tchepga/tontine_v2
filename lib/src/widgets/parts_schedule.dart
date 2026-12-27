import '../localization/l10n.dart';
import '../theme/app_theme.dart';
import 'package:flutter/material.dart';
import '../providers/models/part.dart';

class PartsSchedule extends StatelessWidget {
  final List<Part> parts;

  const PartsSchedule({super.key, required this.parts});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              l10n.shareCalendar,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: parts.length,
              itemBuilder: (context, index) {
                final part = parts[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text('${part.order}'),
                  ),
                  title: Text(part.memberName),
                  subtitle: Text(
                    part.passageDate != null
                        ? l10n.payoutOn(formatDate(part.passageDate!))
                        : l10n.dateNotSet,
                  ),
                  trailing: part.isPassed
                      ? const Icon(Icons.check_circle, color: AppColors.success)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
} 