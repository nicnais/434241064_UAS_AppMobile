import 'package:flutter/material.dart';

import '../main.dart';
import '../models/ticket.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _attachmentController = TextEditingController();
  TicketCategory _category = TicketCategory.service;
  TicketPriority _priority = TicketPriority.medium;
  final List<String> _attachments = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _attachmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Create Tiket', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        const Text('Buat permintaan layanan atau laporan masalah.'),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Judul tiket',
                      prefixIcon: Icon(Icons.title),
                      border: OutlineInputBorder(),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TicketCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: TicketCategory.values.map((item) {
                      return DropdownMenuItem(
                          value: item, child: Text(item.label));
                    }).toList(),
                    onChanged: (value) => setState(() => _category = value!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TicketPriority>(
                    initialValue: _priority,
                    decoration: const InputDecoration(
                      labelText: 'Prioritas',
                      prefixIcon: Icon(Icons.priority_high),
                      border: OutlineInputBorder(),
                    ),
                    items: TicketPriority.values.map((item) {
                      return DropdownMenuItem(
                          value: item, child: Text(item.label));
                    }).toList(),
                    onChanged: (value) => setState(() => _priority = value!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi masalah',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _attachmentController,
                          decoration: const InputDecoration(
                            labelText: 'Nama file/gambar',
                            prefixIcon: Icon(Icons.attach_file),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Upload file',
                        onPressed: _addAttachment,
                        icon: const Icon(Icons.upload_file),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Kamera',
                        onPressed: () {
                          setState(() {
                            _attachments.add(
                              'camera-${DateTime.now().millisecondsSinceEpoch}.jpg',
                            );
                          });
                        },
                        icon: const Icon(Icons.photo_camera_outlined),
                      ),
                    ],
                  ),
                  if (_attachments.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final attachment in _attachments)
                            InputChip(
                              avatar:
                                  const Icon(Icons.insert_drive_file, size: 18),
                              label: Text(attachment),
                              onDeleted: () {
                                setState(() => _attachments.remove(attachment));
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: controller.isBusy ? null : _submit,
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Kirim Tiket'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _addAttachment() {
    final value = _attachmentController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _attachments.add(value);
      _attachmentController.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = AppScope.of(context);
    final error = await controller.createTicket(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _category,
      priority: _priority,
      attachments: List.unmodifiable(_attachments),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Tiket berhasil dibuat.')),
    );
    if (error == null) {
      _titleController.clear();
      _descriptionController.clear();
      _attachmentController.clear();
      setState(() {
        _category = TicketCategory.service;
        _priority = TicketPriority.medium;
        _attachments.clear();
      });
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Wajib diisi.';
    return null;
  }
}
