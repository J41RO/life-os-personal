import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../bloc/recurring/recurring_bloc.dart';
import '../../bloc/recurring/recurring_state.dart';
import '../../../domain/entities/recurring_transaction_entity.dart';
import '../../../core/utils/currency_formatter.dart';

class RecurringCalendarScreen extends StatefulWidget {
  final int userId;

  const RecurringCalendarScreen({super.key, required this.userId});

  @override
  State<RecurringCalendarScreen> createState() =>
      _RecurringCalendarScreenState();
}

class _RecurringCalendarScreenState extends State<RecurringCalendarScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  Map<DateTime, List<RecurringTransactionEntity>> _events = {};

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = _focusedDay;
  }

  /// Generates events for the currently visible month range
  void _generateEvents(List<RecurringTransactionEntity> transactions) {
    _events = {};

    // We project roughly 2 years back and 2 years forward just to be safe for scrolling
    // A better approach is to generate on page change, but for simple recurring this is fast enough.
    final now = DateTime.now();
    final startRange = DateTime(now.year - 1, now.month);
    final endRange = DateTime(now.year + 2, now.month);

    for (var tx in transactions) {
      if (!tx.isActive) continue;

      DateTime current = tx.nextRunDate;
      // If nextRunDate is far in future, we start there.
      // If nextRunDate is in past? We assume the logic handles "due" transactions separately.
      // The calendar shows PLANNED occurrences.
      // Ideally we should sync 'current' to startRange if tx started long ago?
      // For simplicity, we start at nextRunDate and go forward.

      // Safety break to prevent infinite loops
      int loops = 0;
      while (current.isBefore(endRange) && loops < 1000) {
        loops++;
        if (current.isAfter(startRange) || isSameDay(current, startRange)) {
          final dateKey = DateTime(current.year, current.month, current.day);
          if (_events[dateKey] == null) {
            _events[dateKey] = [];
          }
          _events[dateKey]!.add(tx);
        }

        switch (tx.frequency) {
          case Frequency.daily:
            current = current.add(const Duration(days: 1));
            break;
          case Frequency.weekly:
            current = current.add(const Duration(days: 7));
            break;
          case Frequency.biweekly:
            current = current.add(const Duration(days: 14));
            break;
          case Frequency.monthly:
            // Handle month overflow correctly
            current = DateTime(current.year, current.month + 1, current.day);
            break;
          case Frequency.quarterly:
            current = DateTime(current.year, current.month + 3, current.day);
            break;
          case Frequency.yearly:
            current = DateTime(current.year + 1, current.month, current.day);
            break;
        }
      }
    }
  }

  List<RecurringTransactionEntity> _getEventsForDay(DateTime day) {
    final dateKey = DateTime(day.year, day.month, day.day);
    return _events[dateKey] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario de Pagos'),
      ),
      body: BlocBuilder<RecurringBloc, RecurringState>(
        builder: (context, state) {
          if (state.status == RecurringStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Regenerate events when list changes
          _generateEvents(state.recurringTransactions);

          return Column(
            children: [
              TableCalendar<RecurringTransactionEntity>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: _getEventsForDay,
                calendarStyle: const CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Colors.blueAccent,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: Colors.deepPurple,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
              ),
              const Divider(),
              Expanded(
                child: _buildEventList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEventList() {
    final events = _getEventsForDay(_selectedDay);
    if (events.isEmpty) {
      return Center(
        child: Text(
          'Sin pagos para ${DateFormat.yMMMd().format(_selectedDay)}',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: events.length,
      itemBuilder: (context, index) {
        final tx = events[index];
        final isExpense = tx.type == 'expense';
        return ListTile(
          leading: Icon(
            isExpense ? Icons.arrow_outward : Icons.arrow_downward,
            color: isExpense ? Colors.red : Colors.green,
          ),
          title: Text(tx.description ?? tx.category?.name ?? 'Sin descripción'),
          subtitle: Text(tx.frequency.name.toUpperCase()),
          trailing: Text(
            CurrencyFormatter.format(tx.amount, currency: 'COP'),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isExpense ? Colors.red : Colors.green,
            ),
          ),
        );
      },
    );
  }
}
