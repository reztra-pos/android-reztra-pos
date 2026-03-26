// To parse this JSON data, do
//
//     final invoicePrintModel = invoicePrintModelFromJson(jsonString);

import 'dart:convert';

import 'package:pos_web_view/app/data/models/invoice_print_model.dart';

UniversalPrintModel invoicePrintModelFromJson(String str) =>
    UniversalPrintModel.fromJson(json.decode(str));

String invoicePrintModelToJson(UniversalPrintModel data) =>
    json.encode(data.toJson());

class UniversalPrintModel {
  String? printerServerUrl;
  String? rawPrintData;
  String? printType;
  PrintDetails? printDetails;

  UniversalPrintModel({
    this.printerServerUrl,
    this.rawPrintData,
    this.printType,
    this.printDetails,
  });

  factory UniversalPrintModel.fromJson(Map<String, dynamic> json) =>
      UniversalPrintModel(
        printerServerUrl: json["printer_server_url"],
        rawPrintData: (json["print_bytes"] is String)
            ? json["print_bytes"]
            : null,
        printType: json["print_type"],
        printDetails: json["print_details"] == null
            ? null
            : PrintDetails.fromJson(json["print_details"]),
      );

  Map<String, dynamic> toJson() => {
    "printer_server_url": printerServerUrl,
    "print_type": printType,
    "raw_print_data": rawPrintData,
    "print_details": printDetails?.toJson(),
  };
}
