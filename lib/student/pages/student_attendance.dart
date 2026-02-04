import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Color _primary(BuildContext context) => Theme.of(context).colorScheme.primary;
Color _accent(BuildContext context) => Theme.of(context).colorScheme.secondary;
Color _bg(BuildContext context) => Theme.of(context).colorScheme.background;
Color _surface(BuildContext context) => Theme.of(context).colorScheme.surface;
Color _onPrimary(BuildContext context) => Theme.of(context).colorScheme.onPrimary;
Color _onSurface(BuildContext context) => Theme.of(context).colorScheme.onSurface;
Color _onSurfaceVariant(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

// Attendance status enum and model
enum AttendanceStatus { present, absent, holiday }

class AttendanceRecord {
  final DateTime date;
  final AttendanceStatus status;
  final String? remarks;

  AttendanceRecord({required this.date, required this.status, this.remarks});
}

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({Key? key}) : super(key: key);

  @override
  State<StudentAttendanceScreen> createState() => _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  late DateTime _selectedMonth;
  late List<AttendanceRecord> _attendanceRecords;
  late List<DateTime> _availableMonths;

  @override
  void initState() {
    super.initState();
    // Only allow months including and prior to current month (up to 12 months back)
    DateTime now = DateTime.now();

    // Correction: Calculate dates by subtracting months-only logic.
    _availableMonths = [];
    for (int i = 0; i < 13; i++) {
      int year = now.year;
      int month = now.month - i;
      // Adjust year/month if month <= 0
      while (month <= 0) {
        year -= 1;
        month += 12;
      }
      _availableMonths.add(DateTime(year, month, 1));
    }

    // Make sure selectedMonth is always a value in _availableMonths
    _selectedMonth = _availableMonths.first;
    _attendanceRecords = _generateDummyAttendance(_selectedMonth);
  }

  List<AttendanceRecord> _generateDummyAttendance(DateTime month) {
    final List<AttendanceRecord> list = [];
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(month.year, month.month, d);
      if (date.weekday == DateTime.sunday) {
        list.add(AttendanceRecord(date: date, status: AttendanceStatus.holiday));
      } else if (d % 5 == 0) {
        list.add(
          AttendanceRecord(
            date: date,
            status: AttendanceStatus.absent,
            remarks: d == 10 ? "Medical leave" : null,
          ),
        );
      } else {
        list.add(AttendanceRecord(date: date, status: AttendanceStatus.present));
      }
    }
    return list;
  }

  void _onMonthChanged(DateTime newMonth) {
    setState(() {
      _selectedMonth = DateTime(newMonth.year, newMonth.month, 1);
      _attendanceRecords = _generateDummyAttendance(_selectedMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Compute summary
    final totalDays = _attendanceRecords.where((r) => r.status != AttendanceStatus.holiday).length;
    final presentDays = _attendanceRecords.where((r) => r.status == AttendanceStatus.present).length;
    final absentDays = _attendanceRecords.where((r) => r.status == AttendanceStatus.absent).length;
    final attendancePct = totalDays == 0 ? 0 : ((presentDays / totalDays) * 100).round();

    int selectedIdx = _availableMonths.indexWhere(
      (dt) => dt.year == _selectedMonth.year && dt.month == _selectedMonth.month);

    return Scaffold(
      backgroundColor: _bg(context),
      appBar: AppBar(
        backgroundColor: _primary(context),
        title: Text(
          'Attendance',
          style: TextStyle(
            color: _onPrimary(context),
            fontWeight: FontWeight.bold,
            overflow: TextOverflow.ellipsis,
          ),
          maxLines: 1,
        ),
        iconTheme: IconThemeData(color: _onPrimary(context)),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: _surface(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: _accent(context), width: 1.2),
                ),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem(context, 'Total\nDays', '$totalDays'),
                      _buildSummaryItem(context, 'Present', '$presentDays'),
                      _buildSummaryItem(context, 'Absent', '$absentDays'),
                      _buildSummaryItem(context, 'Percent', '$attendancePct%'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ---- MONTH SELECTOR ----
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: _onSurface(context),
                      size: 22,
                    ),
                    onPressed: (selectedIdx < _availableMonths.length - 1)
                        ? () {
                            final prev = _availableMonths[selectedIdx + 1];
                            _onMonthChanged(prev);
                          }
                        : null,
                  ),
                  Expanded(
                    child: Center(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<DateTime>(
                          value: _availableMonths.any((dt) =>
                                dt.year == _selectedMonth.year && dt.month == _selectedMonth.month)
                              ? _availableMonths.firstWhere((dt) =>
                                  dt.year == _selectedMonth.year && dt.month == _selectedMonth.month)
                              : _availableMonths.first,
                          menuMaxHeight: 260,
                          isDense: true,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 17,
                            overflow: TextOverflow.ellipsis,
                          ),
                          items: _availableMonths.map((date) {
                            return DropdownMenuItem<DateTime>(
                              value: date,
                              child: Text(
                                DateFormat('MMMM yyyy').format(date),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                  color: _onSurface(context),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) _onMonthChanged(val);
                          },
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: _onSurfaceVariant(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      color: _onSurface(context),
                      size: 22,
                    ),
                    onPressed: (selectedIdx > 0)
                        ? () {
                            final next = _availableMonths[selectedIdx - 1];
                            _onMonthChanged(next);
                          }
                        : null,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ---- ATTENDANCE CALENDAR GRID ----
              _AttendanceCalendarGrid(
                records: _attendanceRecords,
                month: _selectedMonth,
              ),

              const SizedBox(height: 20),

              // ---- DAILY STATUS LEGEND ----
              _AttendanceLegend(),

              const SizedBox(height: 22),

              // ---- DETAILED RECORDS ----
              Text(
                'Detailed Record',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _onSurface(context),
                      overflow: TextOverflow.ellipsis,
                    ),
                maxLines: 1,
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _attendanceRecords.length,
                itemBuilder: (context, idx) {
                  final record = _attendanceRecords[idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: _surface(context),
                      collapsedBackgroundColor: _surface(context),
                      title: Row(
                        children: [
                          Text(
                            DateFormat('dd MMM yyyy').format(record.date),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _onSurface(context),
                                ),
                          ),
                          const SizedBox(width: 8),
                          _statusChip(context, record.status),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetailRow(context, 'Status', _statusText(record.status)),
                              if (record.remarks != null)
                                _buildDetailRow(context, 'Remarks', record.remarks!),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Attendance summary helper
Widget _buildSummaryItem(BuildContext context, String label, String value) {
  final t = Theme.of(context).textTheme;
  return Column(
    children: [
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: t.titleLarge?.copyWith(
          color: _accent(context),
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: t.labelMedium?.copyWith(
          color: _onSurfaceVariant(context),
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

/// Calendar grid (SEPARATED for clarity)
class _AttendanceCalendarGrid extends StatelessWidget {
  final List<AttendanceRecord> records;
  final DateTime month;

  const _AttendanceCalendarGrid({
    Key? key,
    required this.records,
    required this.month,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);

    final startWeekday = firstDayOfMonth.weekday % 7; // Sun=0, Mon=1,...
    final totalCells = daysInMonth + startWeekday;
    final rows = (totalCells / 7).ceil();

    return Card(
      color: _surface(context),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
        child: Column(
          children: [
            // Days of the week header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (i) {
                final labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                return Expanded(
                  child: Center(
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            // Calendar grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 3,
                crossAxisSpacing: 3,
                childAspectRatio: 1,
              ),
              itemCount: rows * 7,
              itemBuilder: (context, idx) {
                final dayNum = idx - startWeekday + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const SizedBox();
                }
                final AttendanceRecord record = records[dayNum - 1];
                return AspectRatio(
                  aspectRatio: 1,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(7),
                    onTap: null,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: record.status == AttendanceStatus.absent
                              ? _accent(context)
                              : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dayNum.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: record.status == AttendanceStatus.present
                                  ? _onSurface(context)
                                  : record.status == AttendanceStatus.absent
                                      ? _accent(context)
                                      : Colors.grey.shade400,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          _statusDot(context, record.status),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusDot(BuildContext context, AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Container(
          width: 12, height: 12,
          decoration: BoxDecoration(
            color: _accent(context),
            shape: BoxShape.circle,
          ),
        );
      case AttendanceStatus.absent:
        return Container(
          width: 12, height: 12,
          decoration: BoxDecoration(
            border: Border.all(color: _accent(context), width: 2),
            shape: BoxShape.circle,
            color: Colors.transparent,
          ),
          child: Icon(Icons.close, color: _accent(context), size: 10),
        );
      case AttendanceStatus.holiday:
      default:
        return Container(
          width: 11, height: 11,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.10),
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.25),
              width: 1.2,
            ),
          ),
        );
    }
  }
}

// Attendance status chip for ExpansionTile
Widget _statusChip(BuildContext context, AttendanceStatus status) {
  final cs = Theme.of(context).colorScheme;
  switch (status) {
    case AttendanceStatus.present:
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          color: _accent(context),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          'Present',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: cs.onSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    case AttendanceStatus.absent:
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          border: Border.all(color: _accent(context), width: 1),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          'Absent',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: _accent(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    case AttendanceStatus.holiday:
    default:
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          'Holiday',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
  }
}

String _statusText(AttendanceStatus status) {
  switch (status) {
    case AttendanceStatus.present:
      return "Present";
    case AttendanceStatus.absent:
      return "Absent";
    case AttendanceStatus.holiday:
      return "Holiday";
  }
}

Widget _buildDetailRow(BuildContext context, String label, String value) {
  final t = Theme.of(context).textTheme;
  final cs = Theme.of(context).colorScheme;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 1.5),
    child: Row(
      children: [
        Text(
          "$label: ",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    ),
  );
}

// Daily status legend
class _AttendanceLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.start,
      spacing: 17,
      runSpacing: 5,
      children: [
        _legendItem(
          context,
          cs.surface,
          _accent(context),
          solid: true,
          label: 'Present',
        ),
        _legendItem(
          context,
          cs.surface,
          _accent(context),
          solid: false,
          label: 'Absent',
        ),
        _legendItem(
          context,
          cs.onSurfaceVariant.withOpacity(0.10),
          cs.outline.withOpacity(0.25),
          solid: true,
          label: 'Holiday',
        ),
      ],
    );
  }

  Widget _legendItem(
    BuildContext context,
    Color color,
    Color borderColor, {
    required bool solid,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14, height: 14,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: solid ? borderColor : color,
            shape: BoxShape.circle,
            border: solid
                ? null
                : Border.all(color: borderColor, width: 2.2),
          ),
          child: !solid && label == 'Absent'
              ? Icon(Icons.close, color: _accent(context), size: 11)
              : null,
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: _onSurfaceVariant(context),
              ),
        ),
      ],
    );
  }
}
