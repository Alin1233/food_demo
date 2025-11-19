import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DebugLogsViewer extends StatelessWidget {
  final String logs;

  const DebugLogsViewer({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
    // Automatically hide if not in debug mode or if logs are empty
    if (!kDebugMode || logs.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        const Divider(),
        ExpansionTile(
          title: const Text(
            "Debug Logs",
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          initiallyExpanded: false,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.black87,
              child: SingleChildScrollView(
                child: SelectableText(
                  logs,
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontFamily: 'Courier',
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
