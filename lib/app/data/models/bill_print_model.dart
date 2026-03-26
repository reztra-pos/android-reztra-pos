// To parse this JSON data, do
//
//     final billPrintModel = billPrintModelFromJson(jsonString);

import 'dart:convert';

BillPrintModel billPrintModelFromJson(String str) =>
    BillPrintModel.fromJson(json.decode(str));

String billPrintModelToJson(BillPrintModel data) => json.encode(data.toJson());

class BillPrintModel {
  String? printerServerUrl;
  SaleInfo? saleInfo;
  String? rawSaleInfo;
  String? printType;
  PrintDetails? printDetails;

  BillPrintModel({
    this.printerServerUrl,
    this.saleInfo,
    this.rawSaleInfo,
    this.printType,
    this.printDetails,
  });

  factory BillPrintModel.fromJson(Map<String, dynamic> json) => BillPrintModel(
    printerServerUrl: json["printer_server_url"],
    saleInfo: json["sale_info"] == null
        ? null
        : SaleInfo.fromJson(json["sale_info"]),
    rawSaleInfo: (json["print_bytes"] is String) ? json["print_bytes"] : null,
    printType: json["print_type"],
    printDetails: json["print_details"] == null
        ? null
        : PrintDetails.fromJson(json["print_details"]),
  );

  Map<String, dynamic> toJson() => {
    "printer_server_url": printerServerUrl,
    "sale_info": saleInfo?.toJson(),
    "print_bytes": rawSaleInfo,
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
  String? dateTime;
  String? deliveryPartnerRefNo;
  String? deliveryPartnerName;
  String? orderType;
  String? ordersTableText;
  String? orderNo;
  dynamic subTotal;
  dynamic taxAmt;
  dynamic totalPayable;
  String? invoiceFooter;
  List<Item>? items;

  SaleInfo({
    this.invoiceLogo,
    this.firmName1,
    this.firmName2,
    this.vatNo,
    this.crNo,
    this.phone,
    this.address,
    this.saleNo,
    this.dateTime,
    this.deliveryPartnerRefNo,
    this.deliveryPartnerName,
    this.orderType,
    this.ordersTableText,
    this.orderNo,
    this.subTotal,
    this.taxAmt,
    this.totalPayable,
    this.invoiceFooter,
    this.items,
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
    dateTime: json["date_time"],
    deliveryPartnerRefNo: json["delivery_partner_ref_no"],
    deliveryPartnerName: json["delivery_partner_name"],
    orderType: json["order_type"],
    ordersTableText: json["orders_table_text"],
    orderNo: json["order_no"],
    subTotal: json["sub_total"],
    taxAmt: json["tax_amt"],
    totalPayable: json["total_payable"],
    invoiceFooter: json["invoice_footer"],
    items: json["items"] == null
        ? []
        : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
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
    "date_time": dateTime,
    "delivery_partner_ref_no": deliveryPartnerRefNo,
    "delivery_partner_name": deliveryPartnerName,
    "order_type": orderType,
    "orders_table_text": ordersTableText,
    "order_no": orderNo,
    "sub_total": subTotal,
    "tax_amt": taxAmt,
    "total_payable": totalPayable,
    "invoice_footer": invoiceFooter,
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
  };
}

class Item {
  String? name;
  String? name2;
  String? note;
  String? modifiers;
  String? mPrice;
  dynamic price;
  dynamic qty;
  dynamic total;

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
    "total": total,
  };
}
