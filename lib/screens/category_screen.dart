import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/category.dart';
import '../widgets/form_input_field.dart';
import '../widgets/crud_button.dart';
import '../widgets/entity_list_tile.dart';
import '../widgets/section_title.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  List<Category> _categories = [];
  Category? _editing;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final cats = await DatabaseHelper.instance.getCategories();
    setState(() => _categories = cats);
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      if (_editing == null) {
        await DatabaseHelper.instance.insertCategory(
          Category(name: _nameController.text.trim()),
        );
      } else {
        await DatabaseHelper.instance.updateCategory(
          Category(id: _editing!.id, name: _nameController.text.trim()),
        );
        _editing = null;
      }
      _nameController.clear();
      _refresh();
    }
  }

  void _edit(Category c) {
    setState(() {
      _editing = c;
      _nameController.text = c.name;
    });
  }

  Future<void> _delete(int id) async {
    await DatabaseHelper.instance.deleteCategory(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SectionTitle(text: 'Formulario de Categoría'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      FormInputField(
                        controller: _nameController,
                        label: 'Nombre',
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Ingrese un nombre'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      CrudButton(onPressed: _save, isEditing: _editing != null),
                    ],
                  ),
                ),
              ),
            ),
            SectionTitle(text: 'Lista de Categorías'),
            ..._categories.map(
              (c) => Card(
                child: EntityListTile(
                  title: c.name,
                  onEdit: () => _edit(c),
                  onDelete: () => _delete(c.id!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
