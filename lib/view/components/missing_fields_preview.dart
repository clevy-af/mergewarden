import 'package:flutter/material.dart';
import 'package:mergewarden/utils/colors.dart';
import 'package:mergewarden/utils/hive_provider.dart';


class InspectedNodeEntry {
  final String path;
  final String keyLabel;
  final int depth;
  final dynamic value;
  final bool isMissing;
  final bool isContainerOpen;
  final String? containerToken; // '{', '}', '[', ']'

  const InspectedNodeEntry({
    required this.path,
    required this.keyLabel,
    required this.depth,
    this.value,
    this.isMissing = false,
    this.isContainerOpen = false,
    this.containerToken,
  });
  InspectedNodeEntry.fromJson(Map data):
        path=data['path'],
        depth=data['depth'],
        value=data['value'],
        isMissing=data['isMissing'],
        isContainerOpen=data['isContainerOpen'],
        containerToken=data['containerToken'],
        keyLabel=data['keyLabel'];

  Map toJson()=>{
    'path':path,
    'depth':depth,
    'value':value.toString(),
    'isMissing':isMissing,
    'isContainerOpen':isContainerOpen,
    'containerToken':containerToken,
    'keyLabel':keyLabel,
  };

}

class ProgressiveMissingInspector extends StatefulWidget {
  final String title;
  final dynamic node;
  final Set<String> requiredKeys;
  final void Function(String missingSummary)? onCopyMissing;

  const ProgressiveMissingInspector({
    super.key,
    required this.title,
    required this.node,
    this.requiredKeys = const {'id', 'stage', 'name', 'title', 'rows', 'columns'},
    this.onCopyMissing,
  });

  @override
  State<ProgressiveMissingInspector> createState() => _ProgressiveMissingInspectorState();
}

class _ProgressiveMissingInspectorState extends State<ProgressiveMissingInspector> {
  List<InspectedNodeEntry> _entries = [];
  List<String> _missingPaths = [];
  bool _isLoading = true;
  int _scanToken = 0;

  @override
  void initState() {
    super.initState();
    _startProgressiveScan();
  }

  @override
  void didUpdateWidget(covariant ProgressiveMissingInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node != widget.node || oldWidget.title != widget.title) {
      _startProgressiveScan();
    }
  }

  bool _isMissing(dynamic value) {
    if (value == null) return true;
    if (value is String && value.trim().isEmpty) return true;
    if (value is String && value.trim()=='null') return true;
    if (value is Iterable && value.isEmpty) return true;
    if (value is Map && value.isEmpty) return true;
    return false;
  }

  Future<void> _startProgressiveScan() async {
    final token = ++_scanToken;
    _missingPaths=(HiveProvider.session.get('missingPaths') as List?)
        ?.map((e) => e.toString(),).toList()??[];

    _entries=(HiveProvider.session.get('entries') as List?)
        ?.map((e) => InspectedNodeEntry.fromJson(e),).toList()??[];
// print(_entries);
    if(_entries.isNotEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }
    // setState(() {
    //    _entries.clear();
    //    _missingPaths.clear();
    //   _isLoading = true;
    // });

    final stack = <_PendingItem>[
      _PendingItem(current: widget.node, keyLabel: '', path: '', depth: 0),
    ];

    const chunkSize = 30;
    int processedInChunk = 0;

    final batchEntries = <InspectedNodeEntry>[];
    final batchMissing = <String>[];

    while (stack.isNotEmpty) {
      if (token != _scanToken || !mounted) return;

      final item = stack.removeLast();
      processedInChunk++;

      if (item.current is Map) {
        final map = item.current as Map;
        batchEntries.add(InspectedNodeEntry(
          path: item.path,
          keyLabel: item.keyLabel,
          depth: item.depth,
          isContainerOpen: true,
          containerToken: item.keyLabel.isEmpty ? '{' : '${item.keyLabel}: {',
        ));

        // Push closing brace first so it appears after children in LIFO stack
        stack.add(_PendingItem(
          current: _ClosingToken('}'),
          keyLabel: item.keyLabel,
          path: item.path,
          depth: item.depth,
        ));

        final entriesList = map.entries.toList().reversed;
        for (final e in entriesList) {
          final k = e.key.toString();
          final nextPath = item.path.isEmpty ? k : '${item.path}.$k';
          stack.add(_PendingItem(
            current: e.value,
            keyLabel: k,
            path: nextPath,
            depth: item.depth + 1,
          ));
        }
      } else if (item.current is List) {
        final list = item.current as List;
        if (list.isEmpty) {
          final missing = _isMissing(list);
          if (missing) batchMissing.add(item.path);
          batchEntries.add(InspectedNodeEntry(
            path: item.path,
            keyLabel: item.keyLabel,
            depth: item.depth,
            value: '[]',
            isMissing: missing,
          ));
        } else {
          batchEntries.add(InspectedNodeEntry(
            path: item.path,
            keyLabel: item.keyLabel,
            depth: item.depth,
            isContainerOpen: true,
            containerToken: '${item.keyLabel}: [',
          ));

          stack.add(_PendingItem(
            current: _ClosingToken(']'),
            keyLabel: item.keyLabel,
            path: item.path,
            depth: item.depth,
          ));

          for (var i = list.length - 1; i >= 0; i--) {
            stack.add(_PendingItem(
              current: list[i],
              keyLabel: '[$i]',
              path: '${item.path}[$i]',
              depth: item.depth + 1,
            ));
          }
        }
      } else if (item.current is _ClosingToken) {
        batchEntries.add(InspectedNodeEntry(
          path: item.path,
          keyLabel: item.keyLabel,
          depth: item.depth,
          isContainerOpen: false,
          containerToken: (item.current as _ClosingToken).token,
        ));
      } else {
        final missing = _isMissing(item.current);
        if (missing) batchMissing.add(item.path);
        batchEntries.add(InspectedNodeEntry(
          path: item.path,
          keyLabel: item.keyLabel,
          depth: item.depth,
          value: item.current,
          isMissing: missing,
        ));
      }

      if (processedInChunk >= chunkSize) {
        processedInChunk = 0;
        setState(() {
          _entries.addAll(batchEntries);
          _missingPaths.addAll(batchMissing);
        });
        batchEntries.clear();
        batchMissing.clear();
        await Future<void>.delayed(Duration.zero);
      }
    }

    if (token != _scanToken || !mounted) return;
    setState(() {
      _entries.addAll(batchEntries);
      _missingPaths.addAll(batchMissing);
      _isLoading = false;
    });
    // print({'batchMissing:':batchMissing.length,'batchEntries:':_entries.length});

    await HiveProvider.session.put('entries', batchEntries.map( (e) => e.toJson(),).toList());
    await HiveProvider.session.put('missingPaths', batchMissing);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
    margin: const EdgeInsets.all(14),
      color: cCard,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.title} · ${_missingPaths.length} missing out of ${_entries.length}',
                    style: const TextStyle(
                      color: cCreme,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cCreme,
                      ),
                    ),
                  ),
                if (widget.onCopyMissing != null)
                  TextButton.icon(
                    onPressed: () => widget.onCopyMissing!(_missingPaths.join('\n')),
                    icon: const Icon(Icons.copy, size: 16, color: cCreme),
                    label: const Text('Copy Paths', style: TextStyle(color: cCreme)),
                  ),

                CloseButton(color: Colors.white,)
              ],
            ),
            const SizedBox(height: 8),


               Expanded(
                 child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _entries.length,
                  itemBuilder: (context, index) => _buildRow(_entries[index]),
                             ),
               ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(InspectedNodeEntry entry) {
    final padding = EdgeInsets.only(left: entry.depth * 14.0, top: 2, bottom: 2);

    if (entry.containerToken != null) {
      return Padding(
        padding: padding,
        child: Text(
          entry.containerToken!,
          style: TextStyle(
            fontFamily: 'monospace',
            color:  Colors.black ,
            fontWeight: FontWeight.w600 ,
            fontSize: 15
          ),
        ),
      );
    }

    final isReq = widget.requiredKeys.contains(entry.keyLabel);
    final displayVal = entry.value is String &&entry.value.toString().isNotEmpty ? '${entry.value}' : null;

    return Padding(
      padding: padding,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          Text(
            '${entry.keyLabel}:',
            style: TextStyle(
              fontFamily: 'monospace',
              color: Colors.black,
              fontWeight: isReq ? FontWeight.w700 : FontWeight.w400,
                fontSize: 15
            ),
          ),
          if(displayVal!=null)
          Text(
            displayVal,
            style: TextStyle(
              fontFamily: 'monospace',
              color: Colors.white,
                fontSize: 15
            ),
          )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: cRed,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isReq ? 'REQUIRED' : 'MISSING',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color:  Colors.black,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingItem {
  final dynamic current;
  final String keyLabel;
  final String path;
  final int depth;

  _PendingItem({
    required this.current,
    required this.keyLabel,
    required this.path,
    required this.depth,
  });
}

class _ClosingToken {
  final String token;
  _ClosingToken(this.token);
}