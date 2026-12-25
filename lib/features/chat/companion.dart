import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/llm_client.dart';
import '../../core/providers.dart';
import '../../core/ui/widgets.dart';
import '../servers/servers_controller.dart';

const _actions = {
  'documents': 'Search documents',
  'vision': 'Ask about an image',
  'page': 'Read a public HTTPS page',
  'summary': 'Summarize a public HTTPS page',
  'plugins': 'Search the MCP Registry',
  'tools': 'List connected tools',
  'tool': 'Run a connected tool',
  'focus': 'Switch window by exact title',
  'search': 'Search the web on PC',
  'reader': 'Open in Clowd Browser',
  'browser': 'Open in default browser',
  'calculator': 'Calculator',
  'notepad': 'Notepad',
  'paint': 'Paint',
  'explorer': 'File Explorer',
  'folder': 'Pick a folder on PC',
  'settings': 'Windows Settings',
  'display': 'Display settings',
  'sound': 'Sound settings',
};

Future<String?> requestDesktop(
  BuildContext context,
  WidgetRef ref,
  String serverId,
  String action,
  String value, {
  List<int>? image,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final abort = Completer<void>();
  final notice = messenger.showSnackBar(
    SnackBar(
      content: Text(
        action == 'vision'
            ? 'Approve on the PC and choose a projector. Slow CPUs can take up to an hour. Stopping here may leave the PC working.'
            : 'Waiting for the PC. Approve the request in Clowd.',
      ),
      duration: LlmClient.companionTimeout(action),
      action: action == 'vision'
          ? SnackBarAction(
              label: 'Stop waiting',
              onPressed: () {
                if (!abort.isCompleted) abort.complete();
              },
            )
          : null,
    ),
  );
  try {
    final http = ref.read(httpClientProvider);
    final conn = await ref
        .read(serverStatusProvider.notifier)
        .connect(serverId);
    if (!context.mounted || abort.isCompleted) return null;
    final result = await LlmClient(
      httpClient: http,
      baseUrl: conn.baseUrl,
      token: conn.token,
    ).companion(action, value, image: image, abortTrigger: abort.future);
    return abort.isCompleted ? null : result;
  } catch (e) {
    if (context.mounted && !abort.isCompleted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException
                ? e.message
                : 'The PC could not complete the request.',
          ),
        ),
      );
    }
    return null;
  } finally {
    if (!abort.isCompleted) {
      abort.complete();
      if (messenger.mounted) notice.close();
    }
  }
}

Future<String?> desktopPanel(
  BuildContext context,
  WidgetRef ref,
  String serverId,
) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    scrollControlDisabledMaxHeightRatio: 0.84,
    builder: (sheet) => SafeArea(
      child: ListView(
        children: [
          const ListTile(
            title: Text('Windows companion'),
            subtitle: Text(
              'Each request needs approval on the PC. Online searches share the query with the selected service.',
            ),
          ),
          for (final item in _actions.entries)
            ListTile(
              title: Text(item.value),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(sheet, item.key),
            ),
        ],
      ),
    ),
  );
  if (!context.mounted || action == null) return null;
  List<int>? image;
  var value = '';
  if (action == 'vision') {
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Image',
            extensions: ['jpg', 'jpeg', 'png', 'webp'],
            uniformTypeIdentifiers: [
              'public.jpeg',
              'public.png',
              'org.webmproject.webp',
            ],
            mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
          ),
        ],
      );
      if (file == null || !context.mounted) return null;
      if (await file.length() > 4 * 1024 * 1024) throw const FormatException();
      image = await file.readAsBytes();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Choose a readable JPEG, PNG or WebP up to 4 MiB.'),
          ),
        );
      }
      return null;
    }
  }
  if (!context.mounted) return null;
  if (action == 'tool') {
    final name = await promptText(
      context,
      title: 'Tool name',
      hint: 'calculator',
      confirmLabel: 'Next',
    );
    if (name == null || name.trim().isEmpty || !context.mounted) return null;
    final args = await promptText(
      context,
      title: 'JSON arguments',
      hint: '{"expression":"2+2"}',
      confirmLabel: 'Request',
    );
    if (args == null || !context.mounted) return null;
    try {
      final parsed = jsonDecode(args);
      if (parsed is! Map) throw const FormatException();
      value = jsonEncode({'name': name.trim(), 'arguments': parsed});
    } on FormatException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a JSON object with the tool arguments.'),
        ),
      );
      return null;
    }
  }
  if (const {
    'summary',
    'focus',
    'documents',
    'plugins',
    'search',
    'browser',
    'reader',
    'page',
    'vision',
  }.contains(action)) {
    value =
        (await promptText(
          context,
          title: _actions[action]!,
          hint: image == null ? null : 'Question for the active vision model',
          confirmLabel: image == null ? 'Request' : 'Send image to PC',
        ))?.trim() ??
        '';
    if (value.isEmpty || !context.mounted) return null;
  }
  final text = await requestDesktop(
    context,
    ref,
    serverId,
    action,
    value,
    image: image,
  );
  if (!context.mounted || text == null) return null;
  return showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(_actions[action]!),
      content: SingleChildScrollView(
        child: SelectableText(text.isEmpty ? 'No results.' : text),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Close'),
        ),
        if (text.isNotEmpty &&
            const {
              'documents',
              'vision',
              'tools',
              'tool',
              'summary',
              'plugins',
              'page',
            }.contains(action))
          TextButton(
            onPressed: () => Navigator.pop(dialog, text),
            child: const Text('Insert into draft'),
          ),
      ],
    ),
  );
}
