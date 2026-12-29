import '../../localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:logging/logging.dart';
import '../../providers/models/enum/event_type.dart';
import '../../providers/models/event.dart';
import '../../providers/tontine_provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/menu_widget.dart';
import '../../widgets/responsive_padding.dart';
import '../../utils/responsive_helper.dart';
import 'package:intl/intl.dart';
import '../services/dto/event_dto.dart';
import '../../providers/event_provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../services/local_notification_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/dialog_utils.dart';
import '../../widgets/tontine_closed_banner.dart';
import '../../providers/auth_provider.dart';
import '../../services/hidden_members.dart';
import '../../widgets/content_actions.dart';

class EventView extends StatefulWidget {
  static const routeName = '/event';
  const EventView({super.key});

  @override
  State<EventView> createState() => _EventViewState();
}

class _EventViewState extends State<EventView>
    with HiddenMembersListener {
  DateTime selectedDate = DateTime.now();
  final localNotificationService = LocalNotificationService();
  final _logger = Logger('EventView');
  bool _isCreatingEvent = false;
  EventType? _selectedTypeFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final eventProvider = Provider.of<EventProvider>(context, listen: false);
      final tontineProvider = Provider.of<TontineProvider>(
        context,
        listen: false,
      );
      if (tontineProvider.currentTontine != null) {
        eventProvider.loadEvents(tontineProvider.currentTontine!.id);
        _logger.info('eventProvider.events: ${eventProvider.events}');
      }
    });
  }

  List<Event> _getEventsForSelectedDate(List<Event> events) {
    return events.where((event) {
      return DateUtils.isSameDay(event.startDate, selectedDate);
    }).toList();
  }

  Color _getChipColor(EventType type) {
    switch (type) {
      case EventType.MEETING:
        return AppColors.secondary;
      case EventType.BIRTHDAY:
        return const Color(0xFFAD1457);
      case EventType.PARTY:
        return AppColors.tertiary;
      case EventType.WEDDING:
        return AppColors.primary;
      case EventType.CONFERENCE:
        return AppColors.info;
      case EventType.WORKSHOP:
        return AppColors.warning;
      case EventType.SEMINAR:
        return Colors.purple;
      case EventType.FUNERAL:
        return AppColors.textSecondary;
      case EventType.ILLNESS:
        return AppColors.error;
      case EventType.NEWBORN:
        return AppColors.success;
      case EventType.GRIEF:
        return Colors.brown;
      case EventType.OTHER:
        return AppColors.textSecondary;
    }
  }

  IconData _getEventIcon(EventType type) {
    switch (type) {
      case EventType.MEETING:
        return Icons.business_center;
      case EventType.BIRTHDAY:
        return Icons.cake;
      case EventType.PARTY:
        return Icons.celebration;
      case EventType.WEDDING:
        return Icons.favorite;
      case EventType.CONFERENCE:
        return Icons.school;
      case EventType.WORKSHOP:
        return Icons.build;
      case EventType.SEMINAR:
        return Icons.record_voice_over;
      case EventType.FUNERAL:
        return Icons.church;
      case EventType.ILLNESS:
        return Icons.medical_services;
      case EventType.NEWBORN:
        return Icons.child_care;
      case EventType.GRIEF:
        return Icons.psychology;
      case EventType.OTHER:
        return Icons.event;
    }
  }

  Map<DateTime, List<Event>> _groupEventsByDay(List<Event> events) {
    final Map<DateTime, List<Event>> groupedEvents = {};
    for (var event in events) {
      final day = DateTime(
        event.startDate.year,
        event.startDate.month,
        event.startDate.day,
      );
      if (groupedEvents.containsKey(day)) {
        groupedEvents[day]!.add(event);
      } else {
        groupedEvents[day] = [event];
      }
    }
    return groupedEvents;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TontineProvider, EventProvider>(
      builder: (context, tontineProvider, eventProvider, child) {
        final events = HiddenMembers.instance.visible(
          context.watch<AuthProvider>().currentUser?.id,
          eventProvider.events,
          (event) => event.author,
        );
        final eventsForDay = _getEventsForSelectedDate(events);
        final filteredEvents = _selectedTypeFilter == null
            ? eventsForDay
            : eventsForDay
                  .where((event) => event.type == _selectedTypeFilter)
                  .toList();
        final availableTypes = events
            .map((event) => event.type)
            .toSet()
            .toList();

        final canCreate = tontineProvider.canWriteToCurrentTontine;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppHeader(title: l10n.events, showBack: true),
          body: Column(
            children: [
              if (tontineProvider.isCurrentTontineClosed)
                const TontineClosedBanner(),
              // Toute la page défile : le calendrier seul remplit un petit écran.
              Expanded(
                child: ListView(
                  // Le bouton « + » ne cache pas le dernier événement.
                  padding: const EdgeInsets.only(bottom: 88),
                  children: [
                    _buildCalendarSection(context, events),
                    _buildDayHeader(context, filteredEvents.length),
                    if (availableTypes.isNotEmpty) ...[
                      ResponsiveSpacing(height: 8),
                      _buildTypeFilterChips(context, availableTypes),
                    ],
                    ResponsiveSpacing(height: 8),
                    if (eventProvider.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    else if (filteredEvents.isEmpty)
                      _buildEmptyDayState(
                        context,
                        tontineProvider,
                        eventProvider,
                      )
                    else
                      Padding(
                        padding: ResponsiveHelper.getAdaptivePadding(
                          context,
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: Column(
                          children: [
                            for (final event in filteredEvents)
                              _buildEventCard(
                                context,
                                event,
                                tontineProvider,
                                eventProvider,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: canCreate
              ? FloatingActionButton(
                  heroTag: 'event_fab',
                  backgroundColor: AppColors.primary,
                  onPressed: _isCreatingEvent
                      ? null
                      : () => _showCreateEventDialog(
                          context,
                          tontineProvider,
                          eventProvider,
                        ),
                  child: _isCreatingEvent
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.add, color: Colors.white),
                )
              : null,
          bottomNavigationBar: const MenuWidget(),
        );
      },
    );
  }

  /// Carte du calendrier avec en-tête section et style TableCalendar épuré.
  Widget _buildCalendarSection(BuildContext context, List<Event> events) {
    final margin = ResponsiveHelper.getAdaptivePadding(
      context,
      horizontal: 16.0,
      vertical: 12.0,
    );
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 8.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 20.0);

    return Card(
      margin: margin,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: iconPadding,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.calendar_month,
                    color: AppColors.primary,
                    size: iconSize,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.calendar,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Sept colonnes : au-delà, les jours se chevauchent.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: TableCalendar<Event>(
                daysOfWeekHeight: 24,
                // Le glissement vertical fait défiler la page.
                availableGestures: AvailableGestures.horizontalSwipe,
                locale: Localizations.localeOf(context).toString(),
                startingDayOfWeek: StartingDayOfWeek.monday,
                calendarBuilders: CalendarBuilders<Event>(
                  defaultBuilder: (context, date, _) {
                    final hasEvent = isAnyEventThisDay(date, events);
                    return Container(
                      margin: const EdgeInsets.all(3),
                      alignment: Alignment.center,
                      decoration: hasEvent
                          ? BoxDecoration(
                              color: AppColors.primary.withAlpha(30),
                              shape: BoxShape.circle,
                            )
                          : null,
                      child: Text(
                        date.day.toString(),
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                    );
                  },
                ),
                firstDay: DateTime.utc(2010, 10, 16),
                lastDay: DateTime.utc(2030, 3, 14),
                focusedDay: selectedDate,
                selectedDayPredicate: (day) => isSameDay(day, selectedDate),
                eventLoader: (day) {
                  return _groupEventsByDay(events)[day] ?? [];
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    selectedDate = selectedDay;
                  });
                },
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  weekendTextStyle: const TextStyle(
                    color: AppColors.textPrimary,
                  ),
                  defaultTextStyle: const TextStyle(
                    color: AppColors.textPrimary,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 1,
                  markerSize: 6,
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(color: Colors.white),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(40),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  markerMargin: const EdgeInsets.only(top: 1),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  weekendStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                calendarFormat: CalendarFormat.month,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  leftChevronIcon: Icon(
                    Icons.chevron_left,
                    color: AppColors.primary,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ligne "Événements du dd/MM/yyyy" avec chip du nombre d'événements.
  Widget _buildDayHeader(BuildContext context, int count) {
    return Padding(
      padding: ResponsiveHelper.getAdaptivePadding(
        context,
        horizontal: 16.0,
        vertical: 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.eventsOn(formatDate(selectedDate)),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Chips de filtre horizontal par type d'événement ("Tous" + types présents).
  Widget _buildTypeFilterChips(BuildContext context, List<EventType> types) {
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(36),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: ResponsiveHelper.getAdaptivePadding(
          context,
          horizontal: 16.0,
          vertical: 0,
        ),
        children: [
          _buildFilterChip(
            label: l10n.all,
            selected: _selectedTypeFilter == null,
            color: AppColors.textSecondary,
            onTap: () => setState(() => _selectedTypeFilter = null),
          ),
          ...types.map(
            (type) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildFilterChip(
                label: type.displayName,
                selected: _selectedTypeFilter == type,
                color: _getChipColor(type),
                icon: _getEventIcon(type),
                onTap: () => setState(() => _selectedTypeFilter = type),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Color color,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withAlpha(20) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? color : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// État vide simplifié pour un jour sans événement.
  Widget _buildEmptyDayState(
    BuildContext context,
    TontineProvider tontineProvider,
    EventProvider eventProvider,
  ) {
    return Padding(
      padding: ResponsiveHelper.getAdaptivePadding(
        context,
        horizontal: 24.0,
        vertical: 12.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_busy,
              size: ResponsiveHelper.getAdaptiveIconSize(context, base: 32.0),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noEvents,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.on(formatDate(selectedDate)),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isCreatingEvent
                ? null
                : () => _showCreateEventDialog(
                    context,
                    tontineProvider,
                    eventProvider,
                  ),
            icon: _isCreatingEvent
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.add),
            label: Text(_isCreatingEvent ? l10n.creating : l10n.addAnEvent),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Carte d'un événement : icône par type, titre, horaires, description,
  /// chip de type et nombre de participants.
  Widget _buildEventCard(
    BuildContext context,
    Event event,
    TontineProvider tontineProvider,
    EventProvider eventProvider,
  ) {
    final color = _getChipColor(event.type);
    final timeFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              _showEventDetails(context, event, tontineProvider, eventProvider),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getEventIcon(event.type),
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event.endDate != null
                                ? '${timeFormat.format(event.startDate)} - ${timeFormat.format(event.endDate!)}'
                                : timeFormat.format(event.startDate),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (event.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          event.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withAlpha(20),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: color, width: 1),
                            ),
                            child: Text(
                              event.type.displayName,
                              style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.people,
                            size: 14,
                            color: AppColors.secondaryDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${event.participants?.length ?? 0}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool isAnyEventThisDay(DateTime date, List<Event> events) {
    return events.any((event) => DateUtils.isSameDay(event.startDate, date));
  }

  /// Empêche les doubles soumissions (bouton FAB + dialogue).
  void _setEventSubmissionInProgress(bool inProgress) {
    if (!mounted) return;
    setState(() => _isCreatingEvent = inProgress);
  }

  /// Vérifie si un événement identique existe déjà (même titre + même jour).
  bool _isEventAlreadySubmitted(List<Event> events, CreateEventDto dto) {
    final title = dto.title.trim().toLowerCase();
    final start = dto.startDate;
    if (title.isEmpty || start == null) return false;
    return events.any(
      (e) =>
          e.title.trim().toLowerCase() == title &&
          DateUtils.isSameDay(e.startDate, start),
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
        ),
      ],
    );
  }

  Widget _buildStyledDropdown<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          initialValue: value,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime? date,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
              color: AppColors.surface,
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    date != null ? formatDate(date) : l10n.notSet,
                    style: TextStyle(
                      color: date != null
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantsSelector({
    required List<int> selectedParticipants,
    required List<dynamic> members,
    required void Function(List<int>) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.participantsOptional,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
            color: AppColors.surface,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.selectTheParticipants,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: members.map((member) {
                  final isSelected = selectedParticipants.contains(member.id);
                  return FilterChip(
                    label: Text('${member.firstname} ${member.lastname}'),
                    selected: isSelected,
                    onSelected: (selected) {
                      final newParticipants = List<int>.from(
                        selectedParticipants,
                      );
                      if (selected) {
                        newParticipants.add(member.id);
                      } else {
                        newParticipants.remove(member.id);
                      }
                      onChanged(newParticipants);
                    },
                    selectedColor: AppColors.primary.withAlpha(30),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              if (selectedParticipants.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.participantsSelected(selectedParticipants.length),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showCreateEventDialog(
    BuildContext context,
    TontineProvider tontineProvider,
    EventProvider eventProvider,
  ) {
    if (_isCreatingEvent) return;

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime startDate = DateTime.now();
    DateTime? endDate;
    EventType selectedType = EventType.MEETING;
    List<int> selectedParticipants = [];

    final messenger = ScaffoldMessenger.of(context);
    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.add_circle,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.newEvent,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    // Content
                    Flexible(
                      child: SingleChildScrollView(
                        padding: ResponsiveHelper.getAdaptivePadding(
                          context,
                          all: 20.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Titre
                            _buildStyledTextField(
                              controller: titleController,
                              label: l10n.eventTitle,
                              hint: l10n.eGMonthlyMeeting,
                              icon: Icons.title,
                            ),
                            ResponsiveSpacing(height: 16),

                            // Description
                            _buildStyledTextField(
                              controller: descriptionController,
                              label: l10n.description,
                              hint: l10n.describeTheEvent,
                              icon: Icons.description,
                              maxLines: 3,
                            ),
                            ResponsiveSpacing(height: 16),

                            // Type d'événement
                            _buildStyledDropdown<EventType>(
                              value: selectedType,
                              label: l10n.eventType,
                              icon: Icons.category,
                              items: EventType.values.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _getEventIcon(type),
                                        color: _getChipColor(type),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(type.displayName),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedType = value!;
                                });
                              },
                            ),
                            ResponsiveSpacing(height: 16),

                            // Date de début
                            _buildDateSelector(
                              label: l10n.startDate,
                              date: startDate,
                              icon: Icons.calendar_today,
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: startDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime(2101),
                                );
                                if (date != null) {
                                  setDialogState(() {
                                    startDate = date;
                                  });
                                }
                              },
                            ),
                            ResponsiveSpacing(height: 16),

                            // Date de fin (optionnel)
                            _buildDateSelector(
                              label: l10n.endDateOptional,
                              date: endDate,
                              icon: Icons.event_available,
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: endDate ?? startDate,
                                  firstDate: startDate,
                                  lastDate: DateTime(2101),
                                );
                                if (date != null) {
                                  setDialogState(() {
                                    endDate = date;
                                  });
                                }
                              },
                            ),
                            ResponsiveSpacing(height: 16),

                            // Participants
                            _buildParticipantsSelector(
                              selectedParticipants: selectedParticipants,
                              members:
                                  tontineProvider.currentTontine?.members ?? [],
                              onChanged: (participants) {
                                setDialogState(() {
                                  selectedParticipants = participants;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Footer avec boutons
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: Text(l10n.cancel),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _isCreatingEvent
                                  ? null
                                  : () async {
                                      if (_isCreatingEvent) return;

                                      if (titleController.text.isEmpty ||
                                          descriptionController.text.isEmpty) {
                                        showAppSnackBar(
                                          context,
                                          message: l10n
                                              .pleaseFillInAllTheRequiredFields,
                                          backgroundColor: AppColors.warning,
                                        );
                                        return;
                                      }

                                      final eventDto = CreateEventDto(
                                        tontineId:
                                            tontineProvider.currentTontine!.id,
                                        title: titleController.text.trim(),
                                        type: selectedType,
                                        description: descriptionController.text
                                            .trim(),
                                        startDate: startDate,
                                        endDate: endDate,
                                        participants:
                                            selectedParticipants.isNotEmpty
                                            ? selectedParticipants
                                            : null,
                                      );

                                      if (_isEventAlreadySubmitted(
                                        eventProvider.events,
                                        eventDto,
                                      )) {
                                        showAppSnackBar(
                                          context,
                                          message: l10n
                                              .anEventWithThisTitleAlreadyExists,
                                          backgroundColor: AppColors.warning,
                                        );
                                        return;
                                      }

                                      _setEventSubmissionInProgress(true);
                                      setDialogState(() {});

                                      try {
                                        await eventProvider.createEvent(
                                          eventDto,
                                        );
                                        if (!context.mounted) return;
                                        Navigator.pop(context);
                                        messenger.showSnackBar(
                                          SnackBar(
                                            content: Text(l10n.eventCreated),
                                            backgroundColor: AppColors.success,
                                          ),
                                        );
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        showAppSnackBar(
                                          context,
                                          message: l10n.error(errorText(e)),
                                          backgroundColor: AppColors.error,
                                        );
                                      } finally {
                                        _setEventSubmissionInProgress(false);
                                      }
                                    },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: _isCreatingEvent
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(l10n.creating),
                                      ],
                                    )
                                  : Text(l10n.createTheEvent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEventDetails(
    BuildContext context,
    Event event,
    TontineProvider tontineProvider,
    EventProvider eventProvider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _getChipColor(event.type),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getEventIcon(event.type),
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          event.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow(l10n.type, event.type.displayName),
                        _buildDetailRow(l10n.description, event.description),
                        _buildDetailRow(
                          l10n.startDate,
                          formatDateTime(event.startDate),
                        ),
                        if (event.endDate != null)
                          _buildDetailRow(
                            l10n.endDate,
                            formatDateTime(event.endDate!),
                          ),
                        _buildDetailRow(
                          l10n.author,
                          '${event.author.firstname} ${event.author.lastname}',
                        ),
                        if (event.participants != null &&
                            event.participants!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            l10n.participants(event.participants!.length),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...event.participants!.map(
                            (participant) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.person,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${participant.firstname} ${participant.lastname}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const Divider(height: 24),
                        ContentActions(
                          type: l10n.event,
                          contentId: event.id,
                          tontineId: tontineProvider.currentTontine?.id,
                          author: event.author,
                          accountId:
                              context.read<AuthProvider>().currentUser?.id,
                        ),
                      ],
                    ),
                  ),
                ),
                // Footer avec boutons
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditEventDialog(
                              context,
                              event,
                              tontineProvider,
                              eventProvider,
                            );
                          },
                          icon: const Icon(Icons.edit),
                          label: Text(l10n.edit),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showDeleteConfirmation(
                              context,
                              event,
                              tontineProvider,
                              eventProvider,
                            );
                          },
                          icon: const Icon(Icons.delete),
                          label: Text(l10n.deleteLabel),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditEventDialog(
    BuildContext context,
    Event event,
    TontineProvider tontineProvider,
    EventProvider eventProvider,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.editingIsNotAvailableYet),
        backgroundColor: AppColors.warning,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    Event event,
    TontineProvider tontineProvider,
    EventProvider eventProvider,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.confirmDeletion),
          content: Text(l10n.doYouReallyWantToDeleteThe(event.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  Navigator.pop(context);
                  await eventProvider.deleteEvent(
                    tontineProvider.currentTontine!.id,
                    event.id,
                  );
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.eventDeletedSuccessfully),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.deletionFailed2(errorText(e))),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              child: Text(l10n.deleteLabel),
            ),
          ],
        );
      },
    );
  }
}
