part of 'printer_service.dart';

extension PrinterServiceBill on PrinterService {
  Future<void> printBillRaw(
    BillPrintModel billPrintModel, {
    String? overrideIp,
  }) async {
    final ip = overrideIp ?? billPrintModel.printDetails?.printerIpAddress;
    if (ip == null ||
        (!PrinterService.isInbuilt(ip) &&
            !PrinterService.isBluetooth(ip) &&
            !isConnected(ip))) {
      throw Exception('Printer $ip not connected');
    }
    if (billPrintModel.saleInfo == null) return;
    await _sendCanvasReceipt(ip, () => _buildBillCanvas(billPrintModel));
  }

  /// Debug-only: renders the bill receipt to a PNG without a printer.
  Future<Uint8List> buildBillPreview(BillPrintModel model) =>
      _buildBillCanvas(model);

  Future<Uint8List> _buildBillCanvas(BillPrintModel model) async {
    final saleInfo = model.saleInfo!;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _printerWidth, 6000),
      Paint()..color = Colors.white,
    );

    double y = _padding;

    final logoUrl = saleInfo.invoiceLogo;

    final results = await Future.wait([
      if (logoUrl != null && logoUrl.isNotEmpty)
        resolveLogoImage(logoUrl)
      else
        Future.value(null),
    ]);

    final logoImg = results[0];

    // Logo
    if (logoImg != null) {
      y += _drawImage(canvas, y, image: logoImg);
    }

    // Firm names
    if (saleInfo.firmName1 != null) {
      y += _paint(canvas, saleInfo.firmName1!, y: y, fs: _fsBold, bold: true);
    }
    if (saleInfo.firmName2 != null) {
      y += _paint(canvas, saleInfo.firmName2!, y: y, fs: _fsBold, bold: true);
    }
    y += 6;

    // Store details
    y += _paintRow(
      canvas,
      'VAT NO',
      saleInfo.vatNo ?? '',
      'الرقم الضريبي',
      y: y,
      fs: _fsSm,
    );
    y += _paintRow(
      canvas,
      'CR NO',
      saleInfo.crNo ?? '',
      'رقم السجل',
      y: y,
      fs: _fsSm,
    );
    y += _paintRow(
      canvas,
      'PHONE NO',
      saleInfo.phone ?? '',
      'رقم الهاتف',
      y: y,
      fs: _fsSm,
    );
    if (saleInfo.address != null) {
      y += _paint(canvas, saleInfo.address!, y: y, fs: _fsSm);
    }
    y += 6;

    // Bill title
    y += _paintRowInvoiceTitle(
      canvas,
      'DRAFT INVOICE',
      'مسودة الفاتورة',
      y: y,
      bold: true,
      fs: _fsSm,
    );
    y += 6;

    // Bill details
    y += _paintRow(
      canvas,
      'Draft No',
      saleInfo.saleNo ?? '',
      'رقم الفاتورة',
      y: y,
      fs: _fsSm,
    );
    String dateTime = saleInfo.dateTime ?? "";

    List<String> parts = dateTime.split(' ');

    String date = parts[0]; // 2026-03-06
    String time = parts.sublist(1).join(' '); // 8:53:30 PM
    y += _paintRow(
      canvas,
      'Date',
      '$date\n$time',
      'تاريخ الفاتورة',
      y: y,
      fs: _fsSm,
    );
    y += _paintRow(
      canvas,
      'Order Type',
      saleInfo.orderType ?? '',
      'نوع الطلب',
      y: y,
      fs: _fsSm,
    );

    if (saleInfo.ordersTableText?.isNotEmpty == true) {
      y += _paintRow(
        canvas,
        'Table Name',
        saleInfo.ordersTableText!,
        'اسم الجدول',
        y: y,
        fs: _fsSm,
      );
    }
    if (saleInfo.orderType == 'Delivery') {
      y += _paintRow(
        canvas,
        'Reference No',
        saleInfo.deliveryPartnerRefNo ?? '',
        'الرقم المرجعي',
        y: y,
        fs: _fsSm,
      );
    }
    y += _paintRow(
      canvas,
      'Order No',
      saleInfo.orderNo ?? '',
      'رقم الطلب',
      y: y,
      bold: true,
      fs: _fsSm,
    );
    y += 4;

    _drawHr(canvas, y);
    y += 14;

    // Items header — 4 columns: Product | Price | Qty | Total
    y += _paintFourRow(
      canvas,
      'Product',
      'Price',
      'Qty',
      'Total',
      y: y,
      bold: true,
      fs: _fsSm,
    );
    _drawHr(canvas, y);
    y += 14;

    // Items
    final items = saleInfo.items ?? [];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final arabicName = item.name2?.isNotEmpty == true ? item.name2! : '';
      final englishName = '${i + 1}. ${item.name ?? ''}';
      final price = item.price.toString();
      final qty = '${item.qty ?? 0}';
      final total = item.total.toString();

      // Row 1: Arabic name — full width, RTL right-aligned
      if (arabicName.isNotEmpty) {
        y += _paint(
          canvas,
          arabicName,
          y: y,
          fs: _fsSm,
          align: TextAlign.right,
        );
      }

      // Row 2: English name — full width, LTR left-aligned
      y += _paint(canvas, englishName, y: y, fs: _fsSm, align: TextAlign.left);

      // Row 3: blank | Price | Qty | Total
      y += _paintFourRow(canvas, '', price, qty, total, y: y, fs: _fsSm);

      if (item.modifiers?.isNotEmpty == true) {
        y += _paint(
          canvas,
          '  + ${item.modifiers}',
          y: y,
          fs: _fsSm - 2,
          align: TextAlign.left,
        );
      }
      if (item.mPrice?.isNotEmpty == true) {
        y += _paint(
          canvas,
          '  Mod price: ${item.mPrice}',
          y: y,
          fs: _fsSm - 2,
          align: TextAlign.left,
        );
      }
    }

    y += 4;
    _drawHr(canvas, y);
    y += 14;

    // Totals
    y += _paintRow(
      canvas,
      'Total',
      '${saleInfo.subTotal ?? 0}',
      'الإجمالي بدون ضريبة',
      y: y,
      bold: true,
      fs: _fsSm,
    );
    y += _paintRow(
      canvas,
      'Tax',
      '${saleInfo.taxAmt ?? 0}',
      'قيمة الضريبة',
      y: y,
      bold: true,
      fs: _fsSm,
    );
    y += _paintRow(
      canvas,
      'Grand Total',
      '${saleInfo.totalPayable ?? 0}',
      'المبلغ الإجمالي',
      y: y,
      bold: true,
      fs: _fs,
    );
    _drawHr(canvas, y);
    y += 14;

    // Draft notice
    y += _paint(
      canvas,
      'هذه مسودة فاتورة أولية، يرجى استلام الفاتورة\nالأصلية من أمين الصندوق',
      y: y,
      fs: _fsSm + 1,
    );
    y += _paint(
      canvas,
      'This is a primary draft invoice, please collect\noriginal invoice from cashier',
      y: y,
      fs: _fsSm + 1,
    );

    if (saleInfo.invoiceFooter?.isNotEmpty == true) {
      y += _paint(canvas, saleInfo.invoiceFooter!, y: y, fs: _fsSm + 1);
    }

    y += _padding;
    return _finalize(recorder, y);
  }

  Future<void> printBillBytesRaw(
    BillPrintModel billPrintModel, {
    String? overrideIp,
  }) async {
    final ip = overrideIp ?? billPrintModel.printDetails?.printerIpAddress;

    if (ip == null ||
        (!PrinterService.isInbuilt(ip) &&
            !PrinterService.isBluetooth(ip) &&
            !isConnected(ip))) {
      throw Exception('Printer $ip not connected');
    }

    final base64Bytes = billPrintModel.rawSaleInfo;
    if (base64Bytes == null || base64Bytes.isEmpty) {
      throw Exception('No raw bytes provided in saleInfo');
    }

    try {
      String normalized = base64Bytes.trim();
      normalized = normalized.replaceAll(r'\/', '/');
      if (normalized.startsWith('data:')) {
        normalized = normalized.substring(normalized.indexOf(',') + 1);
      }
      normalized = normalized.replaceAll(RegExp(r'\s+'), '');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }

      final bytes = base64Decode(normalized);

      if (PrinterService.isInbuilt(ip)) {
        await _sunmiPrinter.printRawBytes(Uint8List.fromList(bytes));
        return;
      }

      if (PrinterService.isBluetooth(ip)) {
        await _bluetoothPrinter.printRawBytes(Uint8List.fromList(bytes));
        return;
      }

      _sockets[ip]!.add(bytes);
      await _sockets[ip]!.flush();
    } catch (e) {
      throw Exception('Failed to decode or print bill bytes: $e');
    }
  }

  Future<void> printUniversalBytesRaw(
    UniversalPrintModel universalPrintModel, {
    String? overrideIp,
  }) async {
    final ip =
        overrideIp ?? universalPrintModel.printDetails?.printerIpAddress;

    if (ip == null ||
        (!PrinterService.isInbuilt(ip) &&
            !PrinterService.isBluetooth(ip) &&
            !isConnected(ip))) {
      throw Exception('Printer $ip not connected');
    }

    final base64Bytes = universalPrintModel.rawPrintData;
    if (base64Bytes == null || base64Bytes.isEmpty) {
      throw Exception('No raw bytes provided in saleInfo');
    }

    try {
      String normalized = base64Bytes.trim();
      normalized = normalized.replaceAll(r'\/', '/');
      if (normalized.startsWith('data:')) {
        normalized = normalized.substring(normalized.indexOf(',') + 1);
      }
      normalized = normalized.replaceAll(RegExp(r'\s+'), '');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }

      final bytes = base64Decode(normalized);

      if (PrinterService.isInbuilt(ip)) {
        await _sunmiPrinter.printRawBytes(Uint8List.fromList(bytes));
        return;
      }

      if (PrinterService.isBluetooth(ip)) {
        await _bluetoothPrinter.printRawBytes(Uint8List.fromList(bytes));
        return;
      }

      _sockets[ip]!.add(bytes);
      await _sockets[ip]!.flush();
    } catch (e) {
      throw Exception('Failed to decode or print universal bytes: $e');
    }
  }
}
