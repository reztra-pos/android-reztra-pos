import 'package:flutter/material.dart';
import 'package:pos_web_view/app/services/bluetooth_printer_service.dart';

/// Modal dialog that lets the user pick a paired Bluetooth printer and
/// connects to it. Returns the connected MAC on success, or `null` if the
/// user cancels.
///
/// Pairing itself happens on the device side (Android Bluetooth settings) —
/// this dialog only enumerates already-paired devices.
class BluetoothPickerDialog extends StatefulWidget {
  final String? expectedAddress;
  final String? title;

  const BluetoothPickerDialog({
    super.key,
    this.expectedAddress,
    this.title,
  });

  @override
  State<BluetoothPickerDialog> createState() => _BluetoothPickerDialogState();
}

class _BluetoothPickerDialogState extends State<BluetoothPickerDialog> {
  final _bt = BluetoothPrinterService();
  List<Map<String, String>> _devices = [];
  Map<String, String>? _selected;
  bool _loading = false;
  bool _connecting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final list = await _bt.getPairedDevices();
    if (!mounted) return;

    Map<String, String>? preselect;
    if (widget.expectedAddress != null) {
      for (final d in list) {
        if (d['address'] == widget.expectedAddress) {
          preselect = d;
          break;
        }
      }
    }
    preselect ??= list.isNotEmpty ? list.first : null;

    setState(() {
      _devices = list;
      _selected = preselect;
      _loading = false;
    });
  }

  Future<void> _connect() async {
    final selected = _selected;
    if (selected == null) return;
    setState(() {
      _connecting = true;
      _error = null;
    });
    try {
      await _bt.connectBluetooth(selected['address']!);
      if (!mounted) return;
      Navigator.of(context).pop(selected['address']);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Connect failed: $e';
        _connecting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _loading || _connecting;
    return AlertDialog(
      title: Text(widget.title ?? 'Bluetooth Printer'),
      content: SizedBox(
        width: double.maxFinite,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.expectedAddress != null &&
                      widget.expectedAddress!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Expected: ${widget.expectedAddress}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  const Text('Select a paired printer:'),
                  const SizedBox(height: 8),
                  if (_devices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No paired devices found.\n'
                        'Pair the printer in Android Bluetooth settings, then refresh.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: DropdownButton<Map<String, String>>(
                        value: _selected,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        items: _devices.map((d) {
                          return DropdownMenuItem(
                            value: d,
                            child: Text(
                              '${d['name']} (${d['address']})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: busy
                            ? null
                            : (val) => setState(() => _selected = val),
                      ),
                    ),
                  if (_connecting)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('Connecting...'),
                        ],
                      ),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : _loadDevices,
          child: const Text('Refresh'),
        ),
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: (busy || _selected == null) ? null : _connect,
          child: const Text('Connect'),
        ),
      ],
    );
  }
}
