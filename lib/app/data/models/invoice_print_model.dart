// To parse this JSON data, do
//
//     final invoicePrintModel = invoicePrintModelFromJson(jsonString);

import 'dart:convert';

InvoicePrintModel invoicePrintModelFromJson(String str) =>
    InvoicePrintModel.fromJson(json.decode(str));

String invoicePrintModelToJson(InvoicePrintModel data) =>
    json.encode(data.toJson());

class InvoicePrintModel {
  String? printerServerUrl;
  SaleInfo? saleInfo;
  String? rawSaleInfo;
  String? printType;
  PrintDetails? printDetails;

  InvoicePrintModel({
    this.printerServerUrl,
    this.saleInfo,
    this.rawSaleInfo,
    this.printType,
    this.printDetails,
  });

  factory InvoicePrintModel.fromJson(Map<String, dynamic> json) =>
      InvoicePrintModel(
        printerServerUrl: json["printer_server_url"],
        saleInfo: (json["sale_info"] is Map)
            ? SaleInfo.fromJson(json["sale_info"])
            : null,
        rawSaleInfo: (json["print_bytes"] is String)
            ? json["print_bytes"]
            : null,
        printType: json["print_type"],
        printDetails: json["print_details"] == null
            ? null
            : PrintDetails.fromJson(json["print_details"]),
      );

  Map<String, dynamic> toJson() => {
    "printer_server_url": printerServerUrl,
    "sale_info": rawSaleInfo ?? saleInfo?.toJson(),
    "print_type": printType,
    "print_details": printDetails?.toJson(),
  };
}

class PrintDetails {
  String? type;
  String? printerIpAddress;
  String? printerPort;
  String? path;
  String? profile;
  String? saleNo;

  PrintDetails({
    this.type,
    this.printerIpAddress,
    this.printerPort,
    this.path,
    this.profile,
    this.saleNo,
  });

  factory PrintDetails.fromJson(Map<String, dynamic> json) => PrintDetails(
    type: json["type"],
    printerIpAddress: json["printer_ip_address"],
    printerPort: json["printer_port"],
    path: json["path"],
    profile: json["profile_"],
    saleNo: json["sale_no"],
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "printer_ip_address": printerIpAddress,
    "printer_port": printerPort,
    "path": path,
    "profile_": profile,
    "sale_no": saleNo,
  };
}

class SaleInfo {
  String? invoiceLogo;
  String? firmName1;
  String? firmName2;
  String? vatNo;
  String? crNo;
  String? phone;
  String? address;
  String? saleNo;
  String? date;
  String? timeInv;
  String? orderNo;
  String? customerId;
  String? customerName;
  String? customerTrnNumber;
  String? deliveryPartnerRefNo;
  String? saleType;
  String? deliveryPartnerName;
  String? subTotal;
  String? taxAmt;
  String? totalPayable;
  String? givenAmount;
  String? changeAmount;
  String? payments;
  String? invoiceFooter;
  String? qrCode;
  List<Item>? items;
  Refund? refund;

  SaleInfo({
    this.invoiceLogo,
    this.firmName1,
    this.firmName2,
    this.vatNo,
    this.crNo,
    this.phone,
    this.address,
    this.saleNo,
    this.date,
    this.timeInv,
    this.orderNo,
    this.customerId,
    this.customerName,
    this.customerTrnNumber,
    this.deliveryPartnerRefNo,
    this.saleType,
    this.deliveryPartnerName,
    this.subTotal,
    this.taxAmt,
    this.totalPayable,
    this.givenAmount,
    this.changeAmount,
    this.payments,
    this.invoiceFooter,
    this.qrCode,
    this.items,
    this.refund,
  });

  factory SaleInfo.fromJson(Map<String, dynamic> json) => SaleInfo(
    invoiceLogo: json["invoice_logo"],
    firmName1: json["firm_name_1"],
    firmName2: json["firm_name_2"],
    vatNo: json["vat_no"],
    crNo: json["cr_no"],
    phone: json["phone"],
    address: json["address"],
    saleNo: json["sale_no"],
    date: json["date"],
    timeInv: json["time_inv"],
    orderNo: json["order_no"],
    customerId: json["customer_id"],
    customerName: json["customer_name"],
    customerTrnNumber: json["customer_trn_number"],
    deliveryPartnerRefNo: json["delivery_partner_ref_no"],
    saleType: json["sale_type"],
    deliveryPartnerName: json["delivery_partner_name"],
    subTotal: json["sub_total"],
    taxAmt: json["tax_amt"],
    totalPayable: json["total_payable"],
    givenAmount: json["given_amount"],
    changeAmount: json["change_amount"],
    payments: json["payments"],
    invoiceFooter: json["invoice_footer"],
    qrCode: json["qr_code"],
    items: json["items"] == null
        ? []
        : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
    refund: json["refund"] == null ? null : Refund.fromJson(json["refund"]),
  );

  Map<String, dynamic> toJson() => {
    "invoice_logo": invoiceLogo,
    "firm_name_1": firmName1,
    "firm_name_2": firmName2,
    "vat_no": vatNo,
    "cr_no": crNo,
    "phone": phone,
    "address": address,
    "sale_no": saleNo,
    "date": date,
    "time_inv": timeInv,
    "order_no": orderNo,
    "customer_id": customerId,
    "customer_name": customerName,
    "customer_trn_number": customerTrnNumber,
    "delivery_partner_ref_no": deliveryPartnerRefNo,
    "sale_type": saleType,
    "delivery_partner_name": deliveryPartnerName,
    "sub_total": subTotal,
    "tax_amt": taxAmt,
    "total_payable": totalPayable,
    "given_amount": givenAmount,
    "change_amount": changeAmount,
    "payments": payments,
    "invoice_footer": invoiceFooter,
    "qr_code": qrCode,
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
    "refund": refund?.toJson(),
  };
}

class Item {
  String? name;
  String? name2;
  String? note;
  String? modifiers;
  String? mPrice;
  String? price;
  int? qty;
  String? total;

  Item({
    this.name,
    this.name2,
    this.note,
    this.modifiers,
    this.mPrice,
    this.price,
    this.qty,
    this.total,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    name: json["name"],
    name2: json["name2"],
    note: json["note"],
    modifiers: json["modifiers"],
    mPrice: json["m_price"],
    price: json["price"],
    qty: json["qty"],
    total: json["total"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "name2": name2,
    "note": note,
    "modifiers": modifiers,
    "m_price": mPrice,
    "price": price,
    "qty": qty,
  };
}

class Refund {
  List<Item>? items;
  String? total;
  String? payment;

  Refund({this.items, this.total, this.payment});

  factory Refund.fromJson(Map<String, dynamic> json) => Refund(
    items: json["items"] == null
        ? []
        : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
    total: json["total"],
    payment: json["payment"],
  );

  Map<String, dynamic> toJson() => {
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
    "total": total,
    "payment": payment,
  };
}
