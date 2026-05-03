import 'dart:convert';
import 'dart:io';

import 'dart:ui' as ui;

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'package:pos_web_view/app/data/models/bill_print_model.dart';
import 'package:pos_web_view/app/data/models/invoice_print_model.dart';
import 'package:pos_web_view/app/data/models/universal_print_model.dart';
import '../data/models/kot_print_model.dart';

import 'bluetooth_printer_service.dart';
import 'sunmi_printer_service.dart';

part 'printer_service_kot.dart';
part 'printer_service_invoice.dart';
part 'printer_service_bill.dart';

// ─── Canvas Drawing Primitives ────────────────────────────────────────────

const double _printerWidth = 576;
const double _padding = 18;
const double _fs = 24.0;
const double _fsBold = 28.0;
const double _fsSm = 20.0;

bool _hasArabic(String text) =>
    RegExp(r'[\u0600-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]').hasMatch(text);

double _paint(
  ui.Canvas canvas,
  String text, {
  required double y,
  double fs = _fs,
  bool bold = false,
  TextAlign align = TextAlign.center,
  double maxWidth = _printerWidth - _padding * 2,
  double leftOffset = _padding,
}) {
  if (text.trim().isEmpty) return 0;
  final isArabic = _hasArabic(text);
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: fs,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: Colors.black,
      ),
    ),
    textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
    textAlign: align,
  )..layout(maxWidth: maxWidth);

  double dx = leftOffset;
  if (align == TextAlign.center) {
    dx = (_printerWidth - painter.width) / 2;
  } else if (align == TextAlign.right) {
    dx = _printerWidth - painter.width - leftOffset;
  }
  painter.paint(canvas, Offset(dx, y));
  return painter.height + 4;
}

void _drawHr(ui.Canvas canvas, double y) {
  canvas.drawLine(
    Offset(_padding, y + 4),
    Offset(_printerWidth - _padding, y + 4),
    Paint()
      ..color = Colors.black
      ..strokeWidth = 1,
  );
}

double _paintRow(
  ui.Canvas canvas,
  String left,
  String center,
  String right, {
  required double y,
  bool bold = false,
  double fs = _fs,
  double leftFrac = 1 / 3,
  double centerFrac = 1 / 3,
  double rightFrac = 1 / 3,
}) {
  final usable = _printerWidth - _padding * 2;
  final lw = usable * leftFrac;
  final cw = usable * centerFrac;
  final rw = usable * rightFrac;

  TextPainter p(String t, {TextAlign align = TextAlign.left}) {
    final isAr = _hasArabic(t);
    return TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontSize: fs,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: Colors.black,
        ),
      ),
      textDirection: isAr ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      textAlign: align,
    )..layout(maxWidth: lw > 0 ? lw : usable);
  }

  final lp = p(left);
  final cp = p(center, align: TextAlign.center)
    ..layout(maxWidth: cw > 0 ? cw : usable);
  final rp = TextPainter(
    text: TextSpan(
      text: right,
      style: TextStyle(
        fontSize: fs,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: Colors.black,
      ),
    ),
    textDirection: _hasArabic(right)
        ? ui.TextDirection.rtl
        : ui.TextDirection.ltr,
    textAlign: TextAlign.right,
  )..layout(maxWidth: rw > 0 ? rw : usable);

  lp.paint(canvas, Offset(_padding, y));
  cp.paint(canvas, Offset(_padding + lw + (cw - cp.width) / 2, y));
  rp.paint(canvas, Offset(_printerWidth - _padding - rp.width, y));

  final h = [lp.height, cp.height, rp.height].reduce((a, b) => a > b ? a : b);
  return h + 6;
}

double _paintRowInvoiceTitle(
  ui.Canvas canvas,
  String leftText,
  String rightText, {
  required double y,
  bool bold = false,
  double fs = _fs,
}) {
  // Since TextPainter handles Arabic as RTL, putting the Arabic on the left side of the string
  // forces it to render visually on the right side of the English text.
  final combinedText = '$rightText / $leftText';
  return _paint(
    canvas,
    combinedText,
    y: y,
    fs: fs,
    bold: bold,
    align: TextAlign.center,
  );
}

/// Paints four columns across the printable width.
/// Column widths: 35% | 22% | 18% | 25%  (product | price | qty | total)
double _paintFourRow(
  ui.Canvas canvas,
  String col1,
  String col2,
  String col3,
  String col4, {
  required double y,
  bool bold = false,
  double fs = _fs,
}) {
  final usable = _printerWidth - _padding * 2;
  final w1 = usable * 0.35;
  final w2 = usable * 0.22;
  final w3 = usable * 0.18;
  final w4 = usable * 0.25;

  TextPainter make(String t, double maxW, TextAlign align) {
    final isAr = _hasArabic(t);
    return TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontSize: fs,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: Colors.black,
        ),
      ),
      textDirection: isAr ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      textAlign: align,
    )..layout(maxWidth: maxW > 0 ? maxW : usable);
  }

  final p1 = make(col1, w1, TextAlign.left);
  final p2 = make(col2, w2, TextAlign.center);
  final p3 = make(col3, w3, TextAlign.center);
  final p4 = make(col4, w4, TextAlign.right);

  final x1 = _padding;
  final x2 = x1 + w1;
  final x3 = x2 + w2;

  p1.paint(canvas, Offset(x1, y));
  p2.paint(canvas, Offset(x2 + (w2 - p2.width) / 2, y));
  p3.paint(canvas, Offset(x3 + (w3 - p3.width) / 2, y));
  p4.paint(canvas, Offset(_printerWidth - _padding - p4.width, y));

  final h = [
    p1.height,
    p2.height,
    p3.height,
    p4.height,
  ].reduce((a, b) => a > b ? a : b);
  return h + 6;
}

/// Runs in a background isolate: strips the data-URI prefix and decodes base64 → raw bytes.
Uint8List _decodeBase64Bytes(String base64Str) {
  final clean = base64Str.contains(',') ? base64Str.split(',').last : base64Str;
  return base64Decode(clean);
}

// ─── Background-isolate helpers ──────────────────────────────────────────────

/// Payload for the background isolate that fetches and/or reads the logo bytes.
class _FetchLogoPayload {
  final String url;
  final String cachePath; // Full path to the on-disk cache file
  _FetchLogoPayload({required this.url, required this.cachePath});
}

/// Runs in a background isolate:
/// • If the cache file already exists, reads it from disk.
/// • Otherwise downloads from [url] and writes the bytes to disk.
/// Returns the raw image bytes (PNG/JPEG).
Future<Uint8List?> _fetchLogoBytes(_FetchLogoPayload payload) async {
  final cacheFile = File(payload.cachePath);
  if (await cacheFile.exists()) {
    return cacheFile.readAsBytes();
  }
  final response = await http.get(Uri.parse(payload.url));
  if (response.statusCode != 200) return null;
  await cacheFile.writeAsBytes(response.bodyBytes);
  return response.bodyBytes;
}

// In-memory cache: fileName -> decoded ui.Image (lives for the app session)
final Map<String, ui.Image> _imageCache = {};

double _drawImage(ui.Canvas canvas, double y, {ui.Image? image}) {
  try {
    if (image == null) return 0;
    final dx = (_printerWidth - image.width) / 2;
    canvas.drawImage(image, Offset(dx, y), Paint());
    return image.height.toDouble() + 12;
  } catch (_) {
    return 0;
  }
}

Future<Uint8List> _finalize(ui.PictureRecorder recorder, double height) async {
  final picture = recorder.endRecording();
  final uiImage = await picture.toImage(_printerWidth.toInt(), height.toInt());
  final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

// ─── Main Service ─────────────────────────────────────────────────────────

class PrinterService {
  ui.Image? logo;
  ui.Image? qrCode;

  final Map<String, Socket> _sockets = {};
  CapabilityProfile? _cachedProfile;
  final _sunmiPrinter = SunmiPrinterService();
  final _bluetoothPrinter = BluetoothPrinterService();

  /// Returns true if [ip] targets the Sunmi inbuilt printer.
  static bool isInbuilt(String? ip) => ip == 'inbuilt';

  /// Returns true if [ip] uses the generic Bluetooth sentinel (`bt:MAC`).
  static bool isBluetooth(String? ip) => ip != null && ip.startsWith('bt:');

  /// Strips the `bt:` prefix to recover the raw MAC.
  static String btAddressOf(String ip) => ip.substring(3);

  Future<bool> isSunmiAvailable() => _sunmiPrinter.isAvailable();

  /// Reconnects the Bluetooth SPP socket using a previously saved [address].
  Future<void> reconnectInbuilt(String address) =>
      _sunmiPrinter.connectBluetooth(address);

  bool isConnected(String ip) => _sockets.containsKey(ip);

  Future<CapabilityProfile> _getProfile() async {
    _cachedProfile ??= await CapabilityProfile.load();
    return _cachedProfile!;
  }

  /// Resolves [url] to a decoded [ui.Image], using a two-level cache:
  ///  1. In-memory [_imageCache] – instant, zero I/O.
  ///  2. On-disk PNG cache in the temp directory – avoids re-downloading.
  /// The HTTP download and file-I/O run in a background isolate via [compute],
  /// and only the lightweight codec step runs on the main thread.
  Future<ui.Image?> resolveLogoImage(
    String? url, {
    int targetWidth = 300,
  }) async {
    if (url == null || url.isEmpty) return null;
    final safeKey = base64UrlEncode(utf8.encode(url));
    final cacheKey = 'logo_${safeKey}_$targetWidth.png';

    // Level 1 – memory cache
    if (_imageCache.containsKey(cacheKey)) {
      final img = _imageCache[cacheKey]!;

      return img;
    }

    // Level 2 – disk cache + network (background isolate)
    final tempDir = await getTemporaryDirectory();
    final cachePath = '${tempDir.path}/$cacheKey';

    final bytes = await compute(
      _fetchLogoBytes,
      _FetchLogoPayload(url: url, cachePath: cachePath),
    );
    if (bytes == null) return null;

    // Codec decode on main thread (fast — just decompresses the already-fetched bytes)
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: targetWidth,
    );
    final frame = await codec.getNextFrame();
    final uiImg = frame.image;

    _imageCache[cacheKey] = uiImg; // promote to memory cache

    return uiImg;
  }

  /// Resolves [base64Str] to a decoded [ui.Image].
  /// The base64 decoding runs in a background isolate via [compute].
  Future<ui.Image?> resolveBase64Image(
    String? base64Str, {
    int targetWidth = 300,
  }) async {
    if (base64Str == null || base64Str.isEmpty) return null;
    try {
      final bytes = await compute(_decodeBase64Bytes, base64Str);
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: targetWidth,
      );
      final frame = await codec.getNextFrame();
      qrCode = frame.image;
      return frame.image;
    } catch (_) {
      return null;
    }
  }

  /// Pre-warms the logo image cache for [url] in the background so that the
  /// first invoice/bill print has zero cold-start image delay.
  /// Safe to call multiple times — subsequent calls are no-ops if already cached.
  Future<void> prewarmLogoCache(String url, {int targetWidth = 280}) async {
    try {
      await resolveLogoImage(url, targetWidth: targetWidth);
    } catch (_) {
      // Silent — prewarm is best-effort
    }
  }

  Future<void> connect(String ip, int port) async {
    if (isConnected(ip)) return; // Already connected!
    try {
      final socket = await Socket.connect(
        ip,
        port,
        timeout: const Duration(seconds: 5),
      );
      socket.setOption(SocketOption.tcpNoDelay, true);
      _sockets[ip] = socket;
    } catch (e) {
      throw Exception('Failed to connect to $ip: $e');
    }
  }

  Future<void> disconnect(String ip) async {
    if (_sockets.containsKey(ip)) {
      await _sockets[ip]!.close();
      _sockets.remove(ip);
    }
  }

  Future<void> disconnectAll() async {
    for (var socket in _sockets.values) {
      await socket.close();
    }
    _sockets.clear();
  }

  Future<void> printImage(String ip, Uint8List imageBytes) async {
    if (!isConnected(ip)) throw Exception('Printer $ip not connected');
    final profile = await _getProfile();

    // Process image in background isolate
    final bytes = await compute(
      _generateEscPosBytes,
      _EscPosPayload(pngBytes: imageBytes, profile: profile),
    );

    _sockets[ip]!.add(bytes);
    await _sockets[ip]!.flush();
  }

  Future<void> _sendCanvasReceipt(
    String ip,
    Future<Uint8List> Function() buildCanvas, {
    String? qrData,
  }) async {
    // ── Inbuilt Sunmi printer path ──
    if (isInbuilt(ip)) {
      final available = await _sunmiPrinter.isAvailable();
      if (!available) throw Exception('Sunmi inbuilt printer not available');
      final pngBytes = await buildCanvas();
      final profile = await _getProfile();
      final bytes = await compute(
        _generateEscPosBytes,
        _EscPosPayload(pngBytes: pngBytes, profile: profile, qrData: qrData),
      );
      await _sunmiPrinter.printRawBytes(Uint8List.fromList(bytes));
      return;
    }

    // ── Generic Bluetooth printer path ──
    // Caller (controller) is responsible for ensuring connection beforehand.
    if (isBluetooth(ip)) {
      final pngBytes = await buildCanvas();
      final profile = await _getProfile();
      final bytes = await compute(
        _generateEscPosBytes,
        _EscPosPayload(pngBytes: pngBytes, profile: profile, qrData: qrData),
      );
      await _bluetoothPrinter.printRawBytes(Uint8List.fromList(bytes));
      return;
    }

    // ── TCP/IP network printer path (unchanged) ──
    if (!isConnected(ip)) throw Exception('Printer $ip not connected');
    final pngBytes = await buildCanvas();
    final profile = await _getProfile();

    // Process heavy image conversion to ESC/POS bytes in a background isolate
    final bytes = await compute(
      _generateEscPosBytes,
      _EscPosPayload(pngBytes: pngBytes, profile: profile, qrData: qrData),
    );

    _sockets[ip]!.add(bytes);
    await _sockets[ip]!.flush();
  }
}

// ─── Background Isolate Image Processing ────────────────────────────────────

class _EscPosPayload {
  final Uint8List pngBytes;
  final CapabilityProfile profile;
  final String? qrData;

  _EscPosPayload({required this.pngBytes, required this.profile, this.qrData});
}

/// Runs on a background isolate to decode pixels and generate 1-bit monochrome ESC/POS data
List<int> _generateEscPosBytes(_EscPosPayload payload) {
  final decoded = img.decodeImage(payload.pngBytes);
  if (decoded == null) throw Exception('Failed to decode receipt image');

  final resized = decoded.width != 576
      ? img.copyResize(decoded, width: 576)
      : decoded;

  final generator = Generator(PaperSize.mm80, payload.profile);
  List<int> bytes = [];

  bytes += generator.reset();
  bytes += generator.image(resized);

  if (payload.qrData != null && payload.qrData!.isNotEmpty) {
    bytes += generator.feed(1);
    bytes += generator.qrcode(
      payload.qrData!,
      size: QRSize.size6,
      cor: QRCorrection.H,
    );
  }

  bytes += generator.feed(2);
  bytes += generator.cut();

  return bytes;
}
