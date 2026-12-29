import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/chat_controller.dart';
import '../../../core/utils/validators.dart';

/// Modal dialog allowing the user to create a new public or private channel.
class CreateChannelDialog extends StatefulWidget {
  const CreateChannelDialog({super.key});

  @override
  State<CreateChannelDialog> createState() => _CreateChannelDialogState();
}

class _CreateChannelDialogState extends State<CreateChannelDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool _isPrivate = false;
  String? _duplicateError;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _duplicateError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final chat = Get.find<ChatController>();
    final created = chat.createChannel(
      name: _nameController.text,
      description: _descController.text,
      isPrivate: _isPrivate,
    );

    if (created) {
      Navigator.of(context).pop(true);
    } else {
      setState(
        () => _duplicateError = 'A channel with that name already exists.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Create a channel',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                validator: Validators.channelName,
                decoration: const InputDecoration(
                  labelText: 'Channel name',
                  hintText: 'e.g. mobile-team',
                  prefixIcon: Icon(Icons.tag),
                ),
              ),
              if (_duplicateError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _duplicateError!,
                  style: const TextStyle(
                    color: AppColors.unreadBadge,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'What is this channel about?',
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Make private',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Displays a lock icon beside the channel name.',
                  style: TextStyle(fontSize: 12),
                ),
                value: _isPrivate,
                onChanged: (v) => setState(() => _isPrivate = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(backgroundColor: AppColors.aubergine),
          child: const Text('Create'),
        ),
      ],
    );
  }
}
