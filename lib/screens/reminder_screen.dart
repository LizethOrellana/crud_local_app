import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/reminder.dart';
import '../models/event.dart';
import '../widgets/form_input_field.dart';
import '../widgets/crud_button.dart';
import '../widgets/entity_list_tile.dart';
import '../widgets/section_title.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _timeController = TextEditingController();
  int? _selectedEventId;

  List<Reminder> _reminders = [];
  List<Event> _events = [];
  Reminder? _editing;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final reminders = await DatabaseHelper.instance.getReminders();
    final events = await DatabaseHelper.instance.getEvents();
    setState(() {
      _reminders = reminders;
      _events = events;
    });
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate() && _selectedEventId != null) {
      if (_editing == null) {
        await DatabaseHelper.instance.insertReminder(
          Reminder(
            note: _noteController.text.trim(),
            time: _timeController.text.trim(),
            eventId: _selectedEventId!,
          ),
        );
      } else {
        await DatabaseHelper.instance.updateReminder(
          Reminder(
            id: _editing!.id,
            note: _noteController.text.trim(),
            time: _timeController.text.trim(),
            eventId: _selectedEventId!,
          ),
        );
        _editing = null;
      }
      _clear();
      _refresh();
    }
  }

  void _clear() {
    _noteController.clear();
    _timeController.clear();
    _selectedEventId = null;
  }

  void _edit(Reminder r) {
    setState(() {
      _editing = r;
      _noteController.text = r.note;
      _timeController.text = r.time;
      _selectedEventId = r.eventId;
    });
  }

  Future<void> _delete(int id) async {
    await DatabaseHelper.instance.deleteReminder(id);
    _refresh();
  }

  String _eventTitle(int eventId) {
    return _events
        .firstWhere(
          (e) => e.id == eventId,
          orElse: () => Event(
            id: 0,
            title: 'Evento',
            description: '',
            date: '',
            time: '',
            categoryId: 0,
          ),
        )
        .title;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recordatorios')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SectionTitle(text: 'Formulario de Recordatorio'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      FormInputField(
                        controller: _noteController,
                        label: 'Nota',
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Ingrese una nota'
                            : null,
                      ),
                      FormInputField(
                        controller: _timeController,
                        label: 'Hora (HH:mm)',
                        keyboardType: TextInputType.datetime,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Ingrese una hora'
                            : null,
                      ),
                      DropdownButtonFormField<int>(
                        value: _selectedEventId,
                        items: _events
                            .map(
                              (e) => DropdownMenuItem<int>(
                                value: e.id,
                                child: Text(e.title),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedEventId = val),
                        decoration: const InputDecoration(
                          labelText: 'Evento asociado',
                        ),
                        validator: (val) =>
                            val == null ? 'Seleccione un evento' : null,
                      ),
                      const SizedBox(height: 12),
                      CrudButton(onPressed: _save, isEditing: _editing != null),
                    ],
                  ),
                ),
              ),
            ),
            SectionTitle(text: 'Lista de Recordatorios'),
            ..._reminders.map(
              (r) => Card(
                child: EntityListTile(
                  title: '${r.note} • ${r.time}',
                  subtitle: 'Evento: ${_eventTitle(r.eventId)}',
                  onEdit: () => _edit(r),
                  onDelete: () => _delete(r.id!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
