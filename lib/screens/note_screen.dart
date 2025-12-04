import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/note.dart';
import '../widgets/form_input_field.dart';
import '../widgets/crud_button.dart';
import '../widgets/entity_list_tile.dart';
import '../widgets/section_title.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  List<Note> _notes = [];
  Note? _editing;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final notes = await DatabaseHelper.instance.getNotes();
    setState(() => _notes = notes);
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      if (_editing == null) {
        await DatabaseHelper.instance.insertNote(
          Note(content: _contentController.text.trim()),
        );
      } else {
        await DatabaseHelper.instance.updateNote(
          Note(id: _editing!.id, content: _contentController.text.trim()),
        );
        _editing = null;
      }
      _contentController.clear();
      _refresh();
    }
  }

  void _edit(Note n) {
    setState(() {
      _editing = n;
      _contentController.text = n.content;
    });
  }

  Future<void> _delete(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notas')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SectionTitle(text: 'Formulario de Nota'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      FormInputField(
                        controller: _contentController,
                        label: 'Contenido',
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Ingrese contenido'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      CrudButton(onPressed: _save, isEditing: _editing != null),
                    ],
                  ),
                ),
              ),
            ),
            SectionTitle(text: 'Lista de Notas'),
            ..._notes.map(
              (n) => Card(
                child: EntityListTile(
                  title: n.content,
                  onEdit: () => _edit(n),
                  onDelete: () => _delete(n.id!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
