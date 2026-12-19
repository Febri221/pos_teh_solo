
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportDateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  const ReportDateSelector({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _isToday =>
      DateUtils.isSameDay(selectedDate, _today);

  bool get _isYesterday =>
      DateUtils.isSameDay(
        selectedDate,
        _today.subtract(const Duration(days: 1)),
      );

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: _today,
      helpText: 'Pilih tanggal laporan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF087B57),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF3E2723),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onDateChanged(picked);
    }
  }

  void _changeDay(int difference) {
    final nextDate = selectedDate.add(
      Duration(days: difference),
    );

    if (nextDate.isAfter(_today)) return;

    onDateChanged(nextDate);
  }

  Widget _shortcutButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFEDF4ED)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? const Color(0xFF4C9875)
                  : const Color(0xFFE8E5DF),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected
                  ? const Color(0xFF1E6B45)
                  : const Color(0xFF795548),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8E5DF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tanggal laporan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF795548),
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              _arrowButton(
                icon: Icons.arrow_back,
                onTap: () => _changeDay(-1),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFE8E5DF),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat(
                            'MM/dd/yyyy',
                          ).format(selectedDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3E2723),
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: Color(0xFF795548),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 5),

              _arrowButton(
                icon: Icons.arrow_forward,
                onTap: () => _changeDay(1),
                disabled: _isToday || selectedDate.isAfter(_today),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              _shortcutButton(
                label: 'Hari ini',
                selected: _isToday,
                onTap: () => onDateChanged(_today),
              ),

              const SizedBox(width: 6),

              _shortcutButton(
                label: 'Kemarin',
                selected: _isYesterday,
                onTap: () => onDateChanged(
                  _today.subtract(const Duration(days: 1)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _arrowButton({
    required IconData icon,
    required VoidCallback onTap,
    bool disabled = false,
  }) {
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 38,
        decoration: BoxDecoration(
          color: disabled
              ? const Color(0xFFF5F5F5)
              : Colors.white,
          border: Border.all(
            color: const Color(0xFFE8E5DF),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: disabled
              ? const Color(0xFFCCCCCC)
              : const Color(0xFF795548),
        ),
      ),
    );
  }
}
