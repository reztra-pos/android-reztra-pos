import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:pos_web_view/app/services/sunmi_printer_service.dart';

class PrinterServiceTest {
  Socket? _socket;

  bool get isConnected => _socket != null;

  // ─── Connection ───────────────────────────────────────────────────────────

  Future<void> connect(String ip, int port) async {
    try {
      if (isConnected) await disconnect();
      _socket = await Socket.connect(
        ip,
        port,
        timeout: const Duration(seconds: 5),
      );
    } catch (e) {
      throw Exception('Failed to connect: $e');
    }
  }

  Future<void> disconnect() async {
    if (_socket != null) {
      await _socket!.close();
      _socket = null;
    }
  }

  // ─── Demo Receipt (English only, ESC/POS text) ────────────────────────────

  Future<void> printDemoReceiptRaw() async {
    if (!isConnected) throw Exception('Printer not connected');

    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    List<int> bytes = [];

    bytes += generator.reset();
    bytes += generator.text(
      'DEMO RECEIPT',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        width: PosTextSize.size2,
        height: PosTextSize.size2,
      ),
    );
    bytes += generator.feed(1);
    bytes += generator.text(
      'This is a test print.',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.feed(1);
    bytes += generator.hr();
    bytes += generator.row([
      PosColumn(
        text: 'Item',
        width: 6,
        styles: const PosStyles(align: PosAlign.left, bold: true),
      ),
      PosColumn(
        text: 'Qty',
        width: 3,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
      PosColumn(
        text: 'Total',
        width: 3,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);
    bytes += generator.hr();
    bytes += generator.row([
      PosColumn(text: 'Sample Item 1', width: 6),
      PosColumn(
        text: '1',
        width: 3,
        styles: const PosStyles(align: PosAlign.right),
      ),
      PosColumn(
        text: '10.00',
        width: 3,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Sample Item 2', width: 6),
      PosColumn(
        text: '2',
        width: 3,
        styles: const PosStyles(align: PosAlign.right),
      ),
      PosColumn(
        text: '20.00',
        width: 3,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);
    bytes += generator.feed(1);
    bytes += generator.hr();
    bytes += generator.row([
      PosColumn(text: '', width: 6),
      PosColumn(
        text: 'Total:',
        width: 3,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
      PosColumn(
        text: '30.00',
        width: 3,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);
    bytes += generator.feed(1);
    bytes += generator.text(
      'Thank you!',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.feed(2);
    bytes += generator.cut();

    _socket!.add(bytes);
    await _socket!.flush();
  }

  Future<Uint8List> buildDemoBytesPreview(String base64Bytes) async {
    // ESC/POS raw bytes can't directly be converted to an image.
    // Usually demo bytes contains the exact ESC/POS command stream.

    // Fallback if it's not simply an image stream
    const double width = 576;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, 500),
      Paint()..color = Colors.white,
    );

    final TextPainter tp = TextPainter(
      text: const TextSpan(
        text: 'RAW ESC/POS DATA\n(Cannot preview exact hardware commands)',
        style: TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout(maxWidth: width - 40);
    tp.paint(canvas, Offset((width - tp.width) / 2, 200));

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), 500);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  Future<void> printDemoBytesRaw(String base64Bytes) async {
    if (!isConnected) throw Exception('Printer not connected');

    try {
      String normalized = base64Bytes.trim();

      // Remove JSON escaped slashes
      normalized = normalized.replaceAll(r'\/', '/');

      // Remove possible data URI prefix
      if (normalized.startsWith('data:')) {
        normalized = normalized.substring(normalized.indexOf(',') + 1);
      }

      // Remove whitespace / newlines
      normalized = normalized.replaceAll(RegExp(r'\s+'), '');

      // Fix missing base64 padding
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }

      final bytes = base64Decode(normalized);

      _socket!.add(bytes);
      await _socket!.flush();
    } catch (e) {
      throw Exception('Failed to decode or print demo bytes: $e');
    }
  }

  // ─── Mixed Arabic+English Image Receipt ──────────────────────────────────

  /// Renders a full receipt as a bitmap and sends it as image data.
  /// Flutter's TextPainter handles Arabic shaping automatically —
  /// no arabic_reshaper package needed.
  /// Debug-only: renders the mixed text receipt to a PNG without a printer.
  Future<Uint8List> buildMixedImagePreview() => _generateReceiptImage();

  Future<void> printMixedImageReceipt() async {
    if (!isConnected) throw Exception('Printer not connected');

    // 1. Render receipt to image
    final imageBytes = await _generateReceiptImage();

    // 2. Decode to img.Image
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw Exception('Failed to decode receipt image');

    // 3. Resize to printer width (576 dots for 80mm)
    final resized = decoded.width != 576
        ? img.copyResize(decoded, width: 576)
        : decoded;

    // 4. Send via ESC/POS
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    List<int> bytes = [];

    bytes += generator.reset();
    bytes += generator.image(resized);

    // QR Code at bottom
    bytes += generator.feed(1);
    bytes += generator.qrcode(
      'https://demo.store/receipt/12345',
      size: QRSize.size6,
      cor: QRCorrection.H,
    );

    bytes += generator.feed(2);
    bytes += generator.cut();

    _socket!.add(bytes);
    await _socket!.flush();
  }

  // ─── Canvas Renderer ──────────────────────────────────────────────────────

  /// Paints a mixed Arabic+English receipt on a canvas and returns PNG bytes.
  Future<Uint8List> _generateReceiptImage() async {
    const double width = 576;
    const double fontSize = 26;
    const double boldSize = 30;
    const double smallSize = 22;
    const double padding = 20;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    // White background (will determine actual height after layout)
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, 3000), bgPaint);

    double y = padding;

    // ── Logo ─────────────────────────────────────────────────────────────────
    try {
      final logoData = await rootBundle.load('assets/images/logo.webp');
      final logoBytes = logoData.buffer.asUint8List();
      final codec = await ui.instantiateImageCodec(
        logoBytes,
        targetWidth: 200, // center at ~200px wide on 576px canvas
      );
      final frame = await codec.getNextFrame();
      final logoImg = frame.image;
      final destRect = Rect.fromLTWH(
        (width - logoImg.width.toDouble()) / 2,
        y,
        logoImg.width.toDouble(),
        logoImg.height.toDouble(),
      );
      canvas.drawImage(logoImg, destRect.topLeft, Paint());
      y += logoImg.height + 12;
    } catch (_) {
      // logo not found — skip silently
    }

    // ── helpers ──────────────────────────────────────────────────────────────

    double drawText(
      String text, {
      double fontSize = 26,
      bool bold = false,
      ui.TextDirection dir = ui.TextDirection.ltr,
      TextAlign align = TextAlign.center,
      double maxWidth = width - 40,
      double leftOffset = 20,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: Colors.black,
          ),
        ),
        textDirection: dir,
        textAlign: align,
      )..layout(maxWidth: maxWidth);

      double dx = leftOffset;
      if (align == TextAlign.center) {
        dx = (width - painter.width) / 2;
      } else if (align == TextAlign.right) {
        dx = width - painter.width - leftOffset;
      }

      painter.paint(canvas, Offset(dx, y));
      return painter.height;
    }

    void drawHr() {
      final p = Paint()
        ..color = Colors.black
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(padding, y + 6),
        Offset(width - padding, y + 6),
        p,
      );
      y += 16;
    }

    // Draws a 3-column row: left(English LTR) | center | right(Arabic RTL)
    void drawRow(
      String left,
      String center,
      String right, {
      bool bold = false,
      double fs = 26,
    }) {
      final colWidth = (width - padding * 2) / 3;

      // Left
      final lp = TextPainter(
        text: TextSpan(
          text: left,
          style: TextStyle(
            fontSize: fs,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: Colors.black,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: colWidth);
      lp.paint(canvas, Offset(padding, y));

      // Center
      final cp = TextPainter(
        text: TextSpan(
          text: center,
          style: TextStyle(
            fontSize: fs,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: Colors.black,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: colWidth);
      cp.paint(
        canvas,
        Offset(padding + colWidth + (colWidth - cp.width) / 2, y),
      );

      // Right (Arabic)
      final rp = TextPainter(
        text: TextSpan(
          text: right,
          style: TextStyle(
            fontSize: fs,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: Colors.black,
          ),
        ),
        textDirection: ui.TextDirection.rtl,
      )..layout(maxWidth: colWidth);
      rp.paint(canvas, Offset(width - padding - rp.width, y));

      y +=
          [lp.height, cp.height, rp.height].reduce((a, b) => a > b ? a : b) + 8;
    }

    // ── Receipt Layout ────────────────────────────────────────────────────────

    // Store name
    y += drawText(
      'DEMO STORE / متجر تجريبي',
      fontSize: boldSize,
      bold: true,
      dir: ui.TextDirection.rtl,
    );
    y += 8;

    y += drawText('Arabic + English Image Print Test', fontSize: smallSize);
    y += 16;

    drawHr();

    // Header rows
    drawRow('Invoice No', '12345', 'رقم الفاتورة');
    drawRow('Date', '06-03-2026', 'التاريخ');
    drawRow('Order Type', 'Dine In', 'نوع الطلب');
    drawRow('Waiter', 'Ahmed', 'النادل');

    y += 4;
    drawHr();

    // Table header
    drawRow('Product', 'Qty / Kمية', 'المنتج', bold: true, fs: smallSize);
    drawHr();

    // Items
    drawRow('Coffee', '1 x 10.00', 'قهوة');
    drawRow('Tea', '2 x 5.00', 'شاي');
    drawRow('Water', '3 x 2.00', 'مياه');
    drawRow('Orange Juice', '1 x 8.00', 'عصير برتقال');
    drawRow('Burger', '2 x 15.00', 'برغر');
    drawRow('French Fries', '2 x 6.00', 'بطاطس مقلية');
    drawRow('Chicken Wrap', '1 x 12.00', 'دجاج رول');
    drawRow('Cheesecake', '1 x 9.00', 'كيك بالجبن');
    drawRow('Mineral Water', '4 x 1.50', 'ماء معدني');
    drawRow('Ice Cream', '2 x 7.00', 'آيس كريم');

    y += 4;
    drawHr();

    // Totals
    drawRow('Subtotal', '27.00', 'المجموع', bold: true);
    drawRow('Tax 15%', '4.05', 'ضريبة', bold: true);
    drawRow('Grand Total', '31.05', 'الإجمالي', bold: true);

    y += 4;
    drawHr();

    // Footer
    y += drawText(
      'شكراً لزيارتكم',
      fontSize: boldSize,
      bold: true,
      dir: ui.TextDirection.rtl,
    );
    y += 4;
    y += drawText('Thank you for visiting!', fontSize: fontSize, bold: true);
    y += padding;

    // ── Render ────────────────────────────────────────────────────────────────

    final picture = recorder.endRecording();
    final uiImage = await picture.toImage(width.toInt(), y.toInt());
    final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  // ─── Sunmi inbuilt printer helpers ──────────────────────────────────────────

  /// Decodes [base64Bytes] and sends them to the Sunmi inbuilt printer.
  Future<void> printDemoBytesViaInbuilt(
    String base64Bytes,
    SunmiPrinterService sunmiPrinter,
  ) async {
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
    await sunmiPrinter.printRawBytes(Uint8List.fromList(bytes));
  }

  /// Generates a simple ESC/POS test page and sends it to the Sunmi inbuilt printer.
  Future<void> printTestPageViaInbuilt(SunmiPrinterService sunmiPrinter) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    List<int> bytes = [];

    bytes += generator.reset();
    bytes += generator.text(
      'SUNMI INBUILT PRINTER TEST',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        width: PosTextSize.size2,
        height: PosTextSize.size2,
      ),
    );
    bytes += generator.feed(1);
    bytes += generator.hr();
    bytes += generator.text(
      'Inbuilt printer is working!',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.feed(1);
    bytes += generator.text(
      'Model: Sunmi T2',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.feed(2);
    bytes += generator.cut();

    await sunmiPrinter.printRawBytes(Uint8List.fromList(bytes));
  }

  // ─── Arabic Test (CP864 — for codepage diagnostics only) ─────────────────

  Future<void> printArabicTestRaw() async {
    if (!isConnected) throw Exception('Printer not connected');

    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    List<int> bytes = [];

    bytes += generator.reset();
    bytes += generator.text(
      '=== ARABIC CODEPAGE TEST ===',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.feed(1);

    // Switch to CP864
    bytes += [0x1B, 0x74, 28];
    bytes += _arabicLine('مرحبا');
    bytes += generator.feed(1);
    bytes += _arabicLine('اختبار الطباعة');
    bytes += generator.feed(1);
    bytes += _arabicLine('1234567890');

    // Switch back to CP437
    bytes += [0x1B, 0x74, 0x00];
    bytes += generator.feed(1);
    bytes += generator.hr();
    bytes += generator.text(
      'If you see Arabic above = CP864 OK',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      'If you see ??? = No Arabic support',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.feed(2);
    bytes += generator.cut();

    _socket!.add(bytes);
    await _socket!.flush();
  }

  /// Debug-only: renders a visual approximation of the Arabic CodePage Test to PNG.
  Future<Uint8List> buildArabicTestPreview() async {
    const double width = 576;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, 1000),
      Paint()..color = Colors.white,
    );

    double y = 40;

    double drawText(String text, {double fs = 24, bool bold = false}) {
      final p = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fs,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: Colors.black,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: width - 40);
      p.paint(canvas, Offset((width - p.width) / 2, y));
      return p.height;
    }

    y += drawText('=== ARABIC CODEPAGE TEST ===', bold: true, fs: 28);
    y += 40;

    // Reverse because CP864 raw printing expects RTL characters reversed to LTR
    y += drawText(
      String.fromCharCodes('مرحبا'.runes.toList().reversed),
      fs: 28,
    );
    y += 24;
    y += drawText(
      String.fromCharCodes('اختبار الطباعة'.runes.toList().reversed),
      fs: 28,
    );
    y += 24;
    y += drawText('1234567890', fs: 28);

    y += 60;
    canvas.drawLine(
      Offset(20, y),
      Offset(width - 20, y),
      Paint()
        ..color = Colors.black
        ..strokeWidth = 2,
    );
    y += 20;

    y += drawText('If you see Arabic above = CP864 OK');
    y += 20;
    y += drawText('If you see ??? = No Arabic support');

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), (y + 60).toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  List<int> _arabicLine(String text) {
    const Map<int, int> cp864Map = {
      0x0621: 0xC1,
      0x0622: 0xC2,
      0x0623: 0xC3,
      0x0624: 0xC4,
      0x0625: 0xC5,
      0x0626: 0xC6,
      0x0627: 0xC7,
      0x0628: 0xC8,
      0x0629: 0xC9,
      0x062A: 0xCA,
      0x062B: 0xCB,
      0x062C: 0xCC,
      0x062D: 0xCD,
      0x062E: 0xCE,
      0x062F: 0xCF,
      0x0630: 0xD0,
      0x0631: 0xD1,
      0x0632: 0xD2,
      0x0633: 0xD3,
      0x0634: 0xD4,
      0x0635: 0xD5,
      0x0636: 0xD6,
      0x0637: 0xD7,
      0x0638: 0xD8,
      0x0639: 0xD9,
      0x063A: 0xDA,
      0x0641: 0xE1,
      0x0642: 0xE2,
      0x0643: 0xE3,
      0x0644: 0xE4,
      0x0645: 0xE5,
      0x0646: 0xE6,
      0x0647: 0xE7,
      0x0648: 0xE8,
      0x0649: 0xE9,
      0x064A: 0xEA,
    };
    final reversed = String.fromCharCodes(text.runes.toList().reversed);
    final encoded = <int>[];
    for (final rune in reversed.runes) {
      encoded.add(cp864Map[rune] ?? (rune < 0x80 ? rune : 0x3F));
    }
    final padded = List<int>.filled(
      ((48 - encoded.length) / 2).floor().clamp(0, 48),
      0x20,
    );
    return [...padded, ...encoded, 0x0A];
  }
}
