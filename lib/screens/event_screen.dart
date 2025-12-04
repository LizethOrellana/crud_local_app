import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/event.dart';
import '../models/category.dart';
import '../widgets/form_input_field.dart';
import '../widgets/crud_button.dart';
import '../widgets/entity_list_tile.dart';
import '../widgets/section_title.dart';

class EventScreen extends StatefulWidget {
  const EventScreen({super.key});

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  int? _selectedCategoryId;

  List<Event> _events = [];
  List<Category> _categories = [];
  Event? _editingEvent;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final events = await DatabaseHelper.instance.getEvents();
    final categories = await DatabaseHelper.instance.getCategories();
    setState(() {
      _events = events;
      _categories = categories;
    });
  }

  Future<void> _saveEvent() async {
    if (_formKey.currentState!.validate() && _selectedCategoryId != null) {
      if (_editingEvent == null) {
        await DatabaseHelper.instance.insertEvent(
          Event(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            date: _dateController.text.trim(),
            time: _timeController.text.trim(),
            categoryId: _selectedCategoryId!,
          ),
        );
      } else {
        await DatabaseHelper.instance.updateEvent(
          Event(
            id: _editingEvent!.id,
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            date: _dateController.text.trim(),
            time: _timeController.text.trim(),
            categoryId: _selectedCategoryId!,
          ),
        );
        _editingEvent = null;
      }
      _clearForm();
      _refreshData();
    }
  }

  void _clearForm() {
    _titleController.clear();
    _descController.clear();
    _dateController.clear();
    _timeController.clear();
    _selectedCategoryId = null;
  }

  void _editEvent(Event event) {
    setState(() {
      _editingEvent = event;
      _titleController.text = event.title;
      _descController.text = event.description;
      _dateController.text = event.date;
      _timeController.text = event.time;
      _selectedCategoryId = event.categoryId;
    });
  }

  Future<void> _deleteEvent(int id) async {
    await DatabaseHelper.instance.deleteEvent(id);
    _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eventos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SectionTitle(text: 'Formulario de Evento'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      FormInputField(
                        controller: _titleController,
                        label: 'Título',
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Ingrese un título'
                            : null,
                      ),
                      FormInputField(
                        controller: _descController,
                        label: 'Descripción',
                      ),
                      FormInputField(
                        controller: _dateController,
                        label: 'Fecha (YYYY-MM-DD)',
                        keyboardType: TextInputType.datetime,
                      ),
                      FormInputField(
                        controller: _timeController,
                        label: 'Hora (HH:mm)',
                        keyboardType: TextInputType.datetime,
                      ),
                      DropdownButtonFormField<int>(
                        value: _selectedCategoryId,
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedCategoryId = val),
                        decoration: const InputDecoration(
                          labelText: 'Categoría',
                        ),
                        validator: (val) =>
                            val == null ? 'Seleccione una categoría' : null,
                      ),
                      const SizedBox(height: 12),
                      CrudButton(
                        onPressed: _saveEvent,
                        isEditing: _editingEvent != null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SectionTitle(text: 'Lista de Eventos'),
            ..._events.map(
              (e) => Card(
                child: EntityListTile(
                  title: '${e.title} • ${e.date} ${e.time}',
                  subtitle: e.description,
                  onEdit: () => _editEvent(e),
                  onDelete: () => _deleteEvent(e.id!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
