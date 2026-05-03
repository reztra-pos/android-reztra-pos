part of 'printer_service.dart';

extension PrinterServiceKot on PrinterService {
  Future<void> printKotRaw(
    KotPrintModel kot,
    int kitchenIndex, {
    String? overrideIp,
  }) async {
    if (kot.kitchens == null || kot.kitchens!.length <= kitchenIndex) return;
    final kitchen = kot.kitchens![kitchenIndex];
    final ip = overrideIp ?? kitchen.printerInfo?.ipAddress;

    if (ip == null ||
        (!PrinterService.isInbuilt(ip) &&
            !PrinterService.isBluetooth(ip) &&
            !isConnected(ip))) {
      throw Exception('Printer $ip not connected');
    }

    await _sendCanvasReceipt(ip, () => _buildKotCanvas(kot, kitchenIndex));
  }

  /// Debug-only: renders a KOT canvas for the given kitchen index to a PNG.
  Future<Uint8List> buildKotPreview(KotPrintModel kot, int kitchenIndex) =>
      _buildKotCanvas(kot, kitchenIndex);

  Future<Uint8List> _buildKotCanvas(KotPrintModel kot, int kitchenIndex) async {
    final kitchen = kot.kitchens![kitchenIndex];
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _printerWidth, 4000),
      Paint()..color = Colors.white,
    );

    double y = _padding;

    // Header
    y += _paint(
      canvas,
      'KOT: ${kitchen.kitchenName}',
      y: y,
      fs: _fsBold,
      bold: true,
    );
    // y += _paint(
    //   canvas,
    //   kitchen.kitchenName ?? '',
    //   y: y,
    //   fs: _fsBold,
    //   bold: true,
    // );
    y += 4;
    y += _paint(
      canvas,
      'Order Type: ${kot.saleType ?? ''}',
      y: y,
      fs: _fs,
      bold: true,
    );
    y += _paint(
      canvas,
      'Order No: ${kot.orderNo ?? ''}',
      y: y,
      fs: _fs,
      bold: true,
    );

    if (kot.saleType == 'Dine In' && (kot.tableDetails?.isNotEmpty ?? false)) {
      y += _paint(
        canvas,
        'Table: ${kot.tableDetails}',
        y: y,
        fs: _fs,
        bold: true,
      );
    }

    y += 6;
    y += _paint(
      canvas,
      'Customer: ${kot.customerName ?? ''}   Waiter: ${kot.waiterName ?? ''}',
      y: y,
      fs: _fsSm,
    );
    y += _paint(canvas, 'Date: ${kot.date ?? ''}', y: y, fs: _fsSm);

    if (kot.saleType == 'Delivery' &&
        (kot.deliveryPartnerRefNo?.isNotEmpty ?? false)) {
      y += _paint(
        canvas,
        'Ref No: ${kot.deliveryPartnerRefNo}',
        y: y,
        fs: _fsSm,
      );
    }

    y += 6;
    _drawHr(canvas, y);
    y += 14;

    // Items
    final items = kitchen.items as List? ?? [];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];

      // Secondary name (Arabic)
      final secName =
          '${item.parentSecondaryName ?? ''} ${item.secondaryName ?? ''}'
              .trim();
      if (secName.isNotEmpty) {
        y += _paint(canvas, secName, y: y, fs: _fsSm, align: TextAlign.right);
      }

      // Item name + qty row
      final name =
          '#${i + 1}. ${item.parentPrimaryName ?? ''} ${item.primaryName ?? ''}'
              .trim();
      y += _paintRow(
        canvas,
        name,
        '',
        'QTY: ${item.qty ?? 0}',
        y: y,
        bold: true,
        fs: _fs,
        leftFrac: 0.7,
        centerFrac: 0,
        rightFrac: 0.3,
      );

      if (item.modifiersName != null &&
          (item.modifiersName as String).isNotEmpty) {
        y += _paint(
          canvas,
          'Modifiers: ${item.modifiersName}',
          y: y,
          fs: _fsSm,
          align: TextAlign.left,
        );
      }
      if (item.note != null && (item.note as String).isNotEmpty) {
        y += _paint(
          canvas,
          'Note: ${item.note}',
          y: y,
          fs: _fsSm,
          align: TextAlign.left,
        );
      }
      y += 6;
    }

    y += _padding;
    return _finalize(recorder, y);
  }
}
