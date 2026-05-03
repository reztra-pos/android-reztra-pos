part of 'printer_service.dart';

extension PrinterServiceInvoice on PrinterService {
  // Future<void> printInvoiceRaw(InvoicePrintModel invoicePrintModel) async {
  //   final ip = invoicePrintModel.printDetails?.printerIpAddress;
  //   if (ip == null || !isConnected(ip)) {
  //     throw Exception('Printer $ip not connected');
  //   }
  //   final saleInfo = invoicePrintModel.saleInfo;
  //   if (saleInfo == null) return;

  //   await _sendCanvasReceipt(ip, () => _buildInvoiceCanvas(invoicePrintModel));
  // }

  // /// Debug-only: renders the invoice receipt to a PNG without a printer.
  // Future<Uint8List> buildInvoicePreview(InvoicePrintModel model) =>
  //     _buildInvoiceCanvas(model);

  // // Cached pre-rendered text components
  // static ui.Image? _cachedInvoiceTitle;
  // static double _invoiceTitleHeight = 0;

  // Future<Uint8List> _buildInvoiceCanvas(InvoicePrintModel model) async {
  //   final saleInfo = model.saleInfo!;
  //   final recorder = ui.PictureRecorder();
  //   final canvas = ui.Canvas(recorder);
  //   canvas.drawRect(
  //     const Rect.fromLTWH(0, 0, _printerWidth, 6000),
  //     Paint()..color = Colors.white,
  //   );

  //   double y = _padding;

  //   // Parallelize image resolution (Logo & QR)
  //   final logoUrl = saleInfo.invoiceLogo;
  //   final qrData = saleInfo.qrCode;

  //   // final results = await Future.wait([
  //   //   if (logoUrl != null && logoUrl.isNotEmpty)
  //   //     resolveLogoImage(logoUrl, targetWidth: 280)
  //   //   else
  //   //     Future.value(null),
  //   //   if (qrData != null && qrData.isNotEmpty)
  //   //     resolveBase64Image(qrData, targetWidth: 300)
  //   //   else
  //   //     Future.value(null),
  //   final results = await Future.wait([
  //     if (logoUrl != null && logoUrl.isNotEmpty)
  //       resolveLogoImage(logoUrl, targetWidth: 280)
  //     else
  //       Future.value(null),
  //     if (qrData != null && qrData.isNotEmpty)
  //       resolveBase64Image(qrData, targetWidth: 300)
  //     else
  //       Future.value(null),
  //   ]);

  //   final logoImg = results[0];
  //   final qrImg = results[1];

  //   // Logo
  //   if (logoImg != null) {
  //     y += _drawImage(canvas, y, image: logoImg);
  //   }

  //   // Firm names
  //   if (saleInfo.firmName1 != null) {
  //     y += _paint(canvas, saleInfo.firmName1!, y: y, fs: _fsBold, bold: true);
  //   }
  //   if (saleInfo.firmName2 != null) {
  //     y += _paint(canvas, saleInfo.firmName2!, y: y, fs: _fsBold, bold: true);
  //   }
  //   y += 6;

  //   // Store details
  //   y += _paintRow(
  //     canvas,
  //     'VAT NO',
  //     saleInfo.vatNo ?? '',
  //     'الرقم الضريبي',
  //     y: y,
  //     fs: _fsSm,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'CR NO',
  //     saleInfo.crNo ?? '',
  //     'رقم السجل',
  //     y: y,
  //     fs: _fsSm,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'PHONE NO',
  //     saleInfo.phone ?? '',
  //     'رقم الهاتف',
  //     y: y,
  //     fs: _fsSm,
  //   );
  //   if (saleInfo.address != null) {
  //     y += _paint(canvas, saleInfo.address!, y: y, fs: _fsSm);
  //   }
  //   y += 6;

  //   // Invoice title - Pre-rendered & cached
  //   if (_cachedInvoiceTitle == null) {
  //     final titleRecorder = ui.PictureRecorder();
  //     final titleCanvas = ui.Canvas(titleRecorder);
  //     final height = _paintRowInvoiceTitle(
  //       titleCanvas,
  //       'SIMPLIFIED TAX INVOICE',
  //       'فاتورة ضريبية مبسطة',
  //       y: 0,
  //       bold: true,
  //       fs: _fsSm,
  //     );
  //     final titlePicture = titleRecorder.endRecording();
  //     _cachedInvoiceTitle = await titlePicture.toImage(
  //       _printerWidth.toInt(),
  //       height.toInt(),
  //     );
  //     _invoiceTitleHeight = height;
  //   }

  //   canvas.drawImage(_cachedInvoiceTitle!, Offset(0, y), Paint());
  //   y += _invoiceTitleHeight;
  //   y += 6;

  //   // Invoice details
  //   y += _paintRow(
  //     canvas,
  //     'Invoice No',
  //     saleInfo.saleNo ?? '',
  //     'رقم الفاتورة',
  //     y: y,
  //     fs: _fsSm,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'Date',
  //     '${saleInfo.date}\n${saleInfo.timeInv}',
  //     'تاريخ الفاتورة',
  //     y: y,
  //     fs: _fsSm,
  //     // centerFrac: 2 / 3,
  //     // rightFrac: 0.5 / 3,
  //     // leftFrac: 0.5 / 3,
  //   );
  //   // y += _paint(
  //   //   canvas,
  //   //   saleInfo.timeInv ?? "",
  //   //   y: y,
  //   //   fs: _fsSm,
  //   //   align: TextAlign.center,
  //   // );

  //   y += _paintRow(
  //     canvas,
  //     'Order No',
  //     saleInfo.orderNo ?? '',
  //     'رقم الطلب',
  //     y: y,
  //     fs: _fsSm + 1,
  //     bold: true,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'Order Type',
  //     saleInfo.saleType ?? '',
  //     'نوع الطلب',
  //     y: y,
  //     fs: _fsSm,
  //   );

  //   if (saleInfo.saleType == 'Delivery') {
  //     y += _paintRow(
  //       canvas,
  //       '',
  //       saleInfo.deliveryPartnerName ?? '',
  //       '',
  //       y: y,
  //       fs: _fsSm,
  //     );
  //     y += _paintRow(
  //       canvas,
  //       'Reference No',
  //       saleInfo.deliveryPartnerRefNo ?? '',
  //       'الرقم المرجعي',
  //       y: y,
  //       fs: _fsSm,
  //     );
  //   }

  //   // Customer details
  //   if (saleInfo.customerId != null &&
  //       saleInfo.customerId != '1' &&
  //       saleInfo.saleType != 'Delivery') {
  //     y += 4;
  //     y += _paintRow(
  //       canvas,
  //       'Customer Detail',
  //       '',
  //       'تفاصيل العميل',
  //       y: y,
  //       bold: true,
  //       fs: _fsSm,
  //     );
  //     if (saleInfo.customerName?.isNotEmpty ?? false) {
  //       y += _paint(canvas, saleInfo.customerName!, y: y, fs: _fsSm);
  //     }
  //     if (saleInfo.customerTrnNumber?.isNotEmpty ?? false) {
  //       y += _paintRow(
  //         canvas,
  //         'TRN',
  //         saleInfo.customerTrnNumber!,
  //         'الرقم الضريبي',
  //         y: y,
  //         fs: _fsSm,
  //       );
  //     }
  //   }

  //   y += 4;
  //   _drawHr(canvas, y);
  //   y += 14;

  //   // Items header — 4 columns: Product | Price | Qty | Total
  //   y += _paintFourRow(
  //     canvas,
  //     'Product',
  //     'Price',
  //     'Qty',
  //     'Total',
  //     y: y,
  //     bold: true,
  //     fs: _fsSm,
  //   );
  //   _drawHr(canvas, y);
  //   y += 14;

  //   // Items
  //   final items = saleInfo.items ?? [];
  //   for (int i = 0; i < items.length; i++) {
  //     final item = items[i];
  //     final arabicName = item.name2?.isNotEmpty == true ? item.name2! : '';
  //     final englishName = '${i + 1}. ${item.name ?? ''}';
  //     final price = item.price?.replaceAll('﷼', '') ?? '0';
  //     final qty = '${item.qty ?? 0}';
  //     final total = item.total?.replaceAll('﷼', '') ?? '0';

  //     // Row 1: Arabic name — full width, RTL right-aligned
  //     if (arabicName.isNotEmpty) {
  //       y += _paint(
  //         canvas,
  //         arabicName,
  //         y: y,
  //         fs: _fsSm,
  //         align: TextAlign.right,
  //       );
  //     }

  //     // Row 2: English name — full width, LTR left-aligned
  //     y += _paint(canvas, englishName, y: y, fs: _fsSm, align: TextAlign.left);

  //     // Row 3: blank | Price | Qty | Total
  //     y += _paintFourRow(canvas, '', price, qty, total, y: y, fs: _fsSm);

  //     if (item.modifiers?.isNotEmpty == true) {
  //       y += _paint(
  //         canvas,
  //         '  + ${item.modifiers}',
  //         y: y,
  //         fs: _fsSm - 2,
  //         align: TextAlign.left,
  //       );
  //     }
  //     if (item.mPrice?.isNotEmpty == true) {
  //       y += _paint(
  //         canvas,
  //         '  Mod price: ${item.mPrice}',
  //         y: y,
  //         fs: _fsSm - 2,
  //         align: TextAlign.left,
  //       );
  //     }
  //   }

  //   y += 4;
  //   _drawHr(canvas, y);
  //   y += 14;

  //   // Totals
  //   y += _paintRow(
  //     canvas,
  //     'Total',
  //     saleInfo.subTotal?.replaceAll('﷼', '') ?? '0',
  //     'الإجمالي بدون ضريبة',
  //     y: y,
  //     bold: true,
  //     fs: _fsSm,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'Tax',
  //     saleInfo.taxAmt?.replaceAll('﷼', '') ?? '0',
  //     'قيمة الضريبة',
  //     y: y,
  //     bold: true,
  //     fs: _fsSm,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'Grand Total',
  //     saleInfo.totalPayable?.replaceAll('﷼', '') ?? '0',
  //     'المبلغ الإجمالي',
  //     y: y,
  //     bold: true,
  //     fs: _fs,
  //   );
  //   y += 4;

  //   // Payment
  //   y += _paint(
  //     canvas,
  //     'Paid by: ${saleInfo.payments ?? ''}',
  //     y: y,
  //     fs: _fsSm,
  //     align: TextAlign.left,
  //   );
  //   y += _paintRow(
  //     canvas,
  //     'Amount: ${saleInfo.givenAmount?.replaceAll('﷼', '') ?? ''}',
  //     '',
  //     'Change: ${saleInfo.changeAmount?.replaceAll('﷼', '') ?? ''}',
  //     y: y,
  //     fs: _fsSm,
  //   );
  //   _drawHr(canvas, y);
  //   y += 14;

  //   // Refund section
  //   final refund = saleInfo.refund;
  //   if (refund?.items?.isNotEmpty == true) {
  //     y += _paintRow(
  //       canvas,
  //       'REFUND',
  //       '',
  //       'استرداد',
  //       y: y,
  //       bold: true,
  //       fs: _fsSm,
  //     );
  //     _drawHr(canvas, y);
  //     y += 14;
  //     for (int i = 0; i < refund!.items!.length; i++) {
  //       final item = refund.items![i];
  //       if (item.name2?.isNotEmpty == true) {
  //         y += _paint(
  //           canvas,
  //           item.name2!,
  //           y: y,
  //           fs: _fsSm,
  //           align: TextAlign.right,
  //         );
  //       }
  //       y += _paintRow(
  //         canvas,
  //         '${i + 1}. ${item.name ?? ''}',
  //         '${item.qty ?? 0}',
  //         '${item.total ?? 0}',
  //         y: y,
  //         fs: _fsSm,
  //         leftFrac: 0.5,
  //         centerFrac: 0.2,
  //         rightFrac: 0.3,
  //       );
  //     }
  //     _drawHr(canvas, y);
  //     y += 14;
  //     y += _paintRow(
  //       canvas,
  //       'Refund Total',
  //       '${refund.total ?? 0}',
  //       'الإجمالي',
  //       y: y,
  //       bold: true,
  //       fs: _fsSm,
  //     );
  //     y += _paint(
  //       canvas,
  //       'Paid by: ${refund.payment ?? ''}',
  //       y: y,
  //       fs: _fsSm,
  //       align: TextAlign.left,
  //     );
  //     _drawHr(canvas, y);
  //     y += 14;
  //   }

  //   // QR Code (image-based — base64)
  //   if (qrImg != null) {
  //     y += _drawImage(canvas, y, image: qrImg);
  //   }

  //   // Footer
  //   if (saleInfo.invoiceFooter?.isNotEmpty == true) {
  //     y += _paint(canvas, saleInfo.invoiceFooter!, y: y, fs: _fsSm);
  //   }

  //   y += _padding;
  //   return _finalize(recorder, y);
  // }

  Future<void> printInvoiceBytesRaw(
    InvoicePrintModel invoicePrintModel, {
    String? overrideIp,
  }) async {
    final ip = overrideIp ?? invoicePrintModel.printDetails?.printerIpAddress;

    if (ip == null ||
        (!PrinterService.isInbuilt(ip) &&
            !PrinterService.isBluetooth(ip) &&
            !isConnected(ip))) {
      throw Exception('Printer $ip not connected');
    }

    final base64Bytes = invoicePrintModel.rawSaleInfo;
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
      throw Exception('Failed to decode or print invoice bytes: $e');
    }
  }
}
