// To parse this JSON data, do
//
//     final kotPrintModel = kotPrintModelFromJson(jsonString);

import 'dart:convert';

KotPrintModel kotPrintModelFromJson(String str) =>
    KotPrintModel.fromJson(json.decode(str));

String kotPrintModelToJson(KotPrintModel data) => json.encode(data.toJson());

class KotPrintModel {
  String? printType;
  bool? status;
  int? saleId;
  String? statusMessage;
  List<KitchenData>? kitchens;
  String? saleType;
  String? orderNo;
  String? customerName;
  String? isSelfOrder;
  String? deliveryPartnerName;
  String? deliveryPartnerRefNo;
  String? waiterName;
  String? saleNo;
  String? date;
  String? tableDetails;
  String? tableId;
  OrderDetails? orderDetails;

  KotPrintModel({
    this.printType,
    this.status,
    this.saleId,
    this.statusMessage,
    this.kitchens,
    this.saleType,
    this.orderNo,
    this.customerName,
    this.isSelfOrder,
    this.deliveryPartnerName,
    this.deliveryPartnerRefNo,
    this.waiterName,
    this.saleNo,
    this.date,
    this.tableDetails,
    this.tableId,
    this.orderDetails,
  });

  factory KotPrintModel.fromJson(Map<String, dynamic> json) => KotPrintModel(
    printType: json["print_type"],
    status: json["status"],
    saleId: json["sale_id"],
    statusMessage: json["status_message"],
    kitchens: json["kitchens"] == null
        ? null
        : (json["kitchens"] as Map<String, dynamic>).values
              .map((e) => KitchenData.fromJson(e as Map<String, dynamic>))
              .toList(),
    saleType: json["sale_type"],
    orderNo: json["order_no"],
    customerName: json["customer_name"],
    isSelfOrder: json["is_self_order"],
    deliveryPartnerName: json["delivery_partner_name"],
    deliveryPartnerRefNo: json["delivery_partner_ref_no"],
    waiterName: json["waiter_name"],
    saleNo: json["sale_no"],
    date: json["date"],
    tableDetails: json["table_details"],
    tableId: json["table_id"],
    orderDetails: json["orderDetails"] == null
        ? null
        : OrderDetails.fromJson(json["orderDetails"]),
  );

  Map<String, dynamic> toJson() => {
    "print_type": printType,
    "status": status,
    "sale_id": saleId,
    "status_message": statusMessage,
    "kitchens": kitchens == null
        ? null
        : {
            for (int i = 0; i < kitchens!.length; i++)
              (i + 1).toString(): kitchens![i].toJson(),
          },
    "sale_type": saleType,
    "order_no": orderNo,
    "customer_name": customerName,
    "is_self_order": isSelfOrder,
    "delivery_partner_name": deliveryPartnerName,
    "delivery_partner_ref_no": deliveryPartnerRefNo,
    "waiter_name": waiterName,
    "sale_no": saleNo,
    "date": date,
    "table_details": tableDetails,
    "table_id": tableId,
    "orderDetails": orderDetails?.toJson(),
  };
}

// The Kitchens wrapper class is removed.

class KitchenData {
  PrinterInfo? printerInfo;
  String? kitchenName;
  List<KitchenItem>? items;

  KitchenData({this.printerInfo, this.kitchenName, this.items});

  factory KitchenData.fromJson(Map<String, dynamic> json) => KitchenData(
    printerInfo: json["printer_info"] == null
        ? null
        : PrinterInfo.fromJson(json["printer_info"]),
    kitchenName: json["kitchen_name"],
    items: json["items"] == null
        ? []
        : List<KitchenItem>.from(
            json["items"]!.map((x) => KitchenItem.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "printer_info": printerInfo?.toJson(),
    "kitchen_name": kitchenName,
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
  };
}

class KitchenItem {
  String? primaryName;
  String? parentPrimaryName;
  String? secondaryName;
  String? parentSecondaryName;
  String? note;
  String? parentId;
  String? modifiersName;

  dynamic parentInfo;
  int? qty;
  ItemItem? item;

  KitchenItem({
    this.primaryName,
    this.parentPrimaryName,
    this.secondaryName,
    this.parentSecondaryName,
    this.note,
    this.parentId,
    this.modifiersName,
    this.parentInfo,
    this.qty,
    this.item,
  });

  factory KitchenItem.fromJson(Map<String, dynamic> json) => KitchenItem(
    primaryName: json["primary_name"],
    parentPrimaryName: json["parent_primary_name"],
    secondaryName: json["secondary_name"],
    parentSecondaryName: json["parent_secondary_name"],
    note: json["note"],
    parentId: json["parent_id"],
    modifiersName: json["modifiers_name"],
    parentInfo: json["parentInfo"],
    qty: json["qty"],
    item: json["item"] == null ? null : ItemItem.fromJson(json["item"]),
  );

  Map<String, dynamic> toJson() => {
    "primary_name": primaryName,
    "parent_primary_name": parentPrimaryName,
    "secondary_name": secondaryName,
    "parent_secondary_name": parentSecondaryName,
    "note": note,
    "parent_id": parentId,
    "modifiers_name": modifiersName,
    "parentInfo": parentInfo,
    "qty": qty,
    "item": item?.toJson(),
  };
}

class ItemItem {
  String? foodMenuId;
  String? isPrint;
  String? isKotPrint;
  String? menuName;
  String? kitchenId;
  String? kitchenName;
  String? isFree;
  String? roundingAmountHidden;
  List<ItemVat>? itemVat;
  String? menuDiscountValue;
  String? discountType;
  String? menuPriceWithoutDiscount;
  String? menuUnitPrice;
  String? qty;
  String? tmpQty;
  String? pQty;
  String? itemPreviousId;
  String? itemCookingDoneTime;
  String? itemCookingStartTime;
  String? itemCookingStatus;
  String? itemType;
  String? menuPriceWithDiscount;
  String? itemDiscountAmount;
  String? modifiersId;
  String? modifiersName;
  String? modifiersPrice;
  String? modifierVat;
  String? itemNote;
  String? menuComboItems;

  ItemItem({
    this.foodMenuId,
    this.isPrint,
    this.isKotPrint,
    this.menuName,
    this.kitchenId,
    this.kitchenName,
    this.isFree,
    this.roundingAmountHidden,
    this.itemVat,
    this.menuDiscountValue,
    this.discountType,
    this.menuPriceWithoutDiscount,
    this.menuUnitPrice,
    this.qty,
    this.tmpQty,
    this.pQty,
    this.itemPreviousId,
    this.itemCookingDoneTime,
    this.itemCookingStartTime,
    this.itemCookingStatus,
    this.itemType,
    this.menuPriceWithDiscount,
    this.itemDiscountAmount,
    this.modifiersId,
    this.modifiersName,
    this.modifiersPrice,
    this.modifierVat,
    this.itemNote,
    this.menuComboItems,
  });

  factory ItemItem.fromJson(Map<String, dynamic> json) => ItemItem(
    foodMenuId: json["food_menu_id"],
    isPrint: json["is_print"],
    isKotPrint: json["is_kot_print"],
    menuName: json["menu_name"],
    kitchenId: json["kitchen_id"],
    kitchenName: json["kitchen_name"],
    isFree: json["is_free"],
    roundingAmountHidden: json["rounding_amount_hidden"],
    itemVat: json["item_vat"] == null
        ? []
        : List<ItemVat>.from(json["item_vat"]!.map((x) => ItemVat.fromJson(x))),
    menuDiscountValue: json["menu_discount_value"],
    discountType: json["discount_type"],
    menuPriceWithoutDiscount: json["menu_price_without_discount"],
    menuUnitPrice: json["menu_unit_price"],
    qty: json["qty"],
    tmpQty: json["tmp_qty"],
    pQty: json["p_qty"],
    itemPreviousId: json["item_previous_id"],
    itemCookingDoneTime: json["item_cooking_done_time"],
    itemCookingStartTime: json["item_cooking_start_time"],
    itemCookingStatus: json["item_cooking_status"],
    itemType: json["item_type"],
    menuPriceWithDiscount: json["menu_price_with_discount"],
    itemDiscountAmount: json["item_discount_amount"],
    modifiersId: json["modifiers_id"],
    modifiersName: json["modifiers_name"],
    modifiersPrice: json["modifiers_price"],
    modifierVat: json["modifier_vat"],
    itemNote: json["item_note"],
    menuComboItems: json["menu_combo_items"],
  );

  Map<String, dynamic> toJson() => {
    "food_menu_id": foodMenuId,
    "is_print": isPrint,
    "is_kot_print": isKotPrint,
    "menu_name": menuName,
    "kitchen_id": kitchenId,
    "kitchen_name": kitchenName,
    "is_free": isFree,
    "rounding_amount_hidden": roundingAmountHidden,
    "item_vat": itemVat == null
        ? []
        : List<dynamic>.from(itemVat!.map((x) => x.toJson())),
    "menu_discount_value": menuDiscountValue,
    "discount_type": discountType,
    "menu_price_without_discount": menuPriceWithoutDiscount,
    "menu_unit_price": menuUnitPrice,
    "qty": qty,
    "tmp_qty": tmpQty,
    "p_qty": pQty,
    "item_previous_id": itemPreviousId,
    "item_cooking_done_time": itemCookingDoneTime,
    "item_cooking_start_time": itemCookingStartTime,
    "item_cooking_status": itemCookingStatus,
    "item_type": itemType,
    "menu_price_with_discount": menuPriceWithDiscount,
    "item_discount_amount": itemDiscountAmount,
    "modifiers_id": modifiersId,
    "modifiers_name": modifiersName,
    "modifiers_price": modifiersPrice,
    "modifier_vat": modifierVat,
    "item_note": itemNote,
    "menu_combo_items": menuComboItems,
  };
}

class ItemVat {
  String? taxFieldId;
  String? taxFieldCompanyId;
  String? taxFieldName;
  String? taxFieldPercentage;
  String? itemVatAmountForUnitItem;
  String? itemVatAmountForAllQuantity;

  ItemVat({
    this.taxFieldId,
    this.taxFieldCompanyId,
    this.taxFieldName,
    this.taxFieldPercentage,
    this.itemVatAmountForUnitItem,
    this.itemVatAmountForAllQuantity,
  });

  factory ItemVat.fromJson(Map<String, dynamic> json) => ItemVat(
    taxFieldId: json["tax_field_id"],
    taxFieldCompanyId: json["tax_field_company_id"],
    taxFieldName: json["tax_field_name"],
    taxFieldPercentage: json["tax_field_percentage"],
    itemVatAmountForUnitItem: json["item_vat_amount_for_unit_item"],
    itemVatAmountForAllQuantity: json["item_vat_amount_for_all_quantity"],
  );

  Map<String, dynamic> toJson() => {
    "tax_field_id": taxFieldId,
    "tax_field_company_id": taxFieldCompanyId,
    "tax_field_name": taxFieldName,
    "tax_field_percentage": taxFieldPercentage,
    "item_vat_amount_for_unit_item": itemVatAmountForUnitItem,
    "item_vat_amount_for_all_quantity": itemVatAmountForAllQuantity,
  };
}

class PrinterInfo {
  String? type;
  String? shareName;
  String? ipAddress;
  String? port;

  PrinterInfo({this.type, this.shareName, this.ipAddress, this.port});

  factory PrinterInfo.fromJson(Map<String, dynamic> json) => PrinterInfo(
    type: json["type"],
    shareName: json["share_name"],
    ipAddress: json["ip_address"],
    port: json["port"],
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "share_name": shareName,
    "ip_address": ipAddress,
    "port": port,
  };
}

class OrderDetails {
  String? saleNo;
  String? waiterAppStatus;
  String? hiddenGivenAmount;
  String? hiddenChangeAmount;
  String? randomCode;
  String? tokenNumber;
  String? customerId;
  String? customerAddress;
  String? customerGstNumber;
  String? status;
  String? userName;
  String? userId;
  String? customerName;
  String? deliveryPartnerId;
  String? deliveryPartnerRefNo;
  String? deliveryPartnerName;
  String? selfOrderTableId;
  String? selfOrderTablePerson;
  String? roundingAmountHidden;
  String? previousDueTmp;
  String? waiterId;
  String? waiterName;
  DateTime? openInvoiceDateHidden;
  String? totalItemsInCart;
  String? totalItemsInCartQty;
  String? subTotal;
  DateTime? saleDate;
  String? dateTime;
  String? orderTime;
  String? chargeType;
  String? totalVat;
  String? totalPayable;
  String? totalItemDiscountAmount;
  String? subTotalWithDiscount;
  String? subTotalDiscountAmount;
  String? totalDiscountAmount;
  String? deliveryCharge;
  String? tipsAmount;
  String? deliveryChargeActualCharge;
  String? tipsAmountActualCharge;
  String? subTotalDiscountValue;
  String? subTotalDiscountType;
  String? orderType;
  String? orderStatus;
  List<SaleVatObject>? saleVatObjects;
  List<dynamic>? ordersTable;
  String? totalOrdersTable;
  String? ordersTableText;
  List<ItemItem>? items;

  OrderDetails({
    this.saleNo,
    this.waiterAppStatus,
    this.hiddenGivenAmount,
    this.hiddenChangeAmount,
    this.randomCode,
    this.tokenNumber,
    this.customerId,
    this.customerAddress,
    this.customerGstNumber,
    this.status,
    this.userName,
    this.userId,
    this.customerName,
    this.deliveryPartnerId,
    this.deliveryPartnerRefNo,
    this.deliveryPartnerName,
    this.selfOrderTableId,
    this.selfOrderTablePerson,
    this.roundingAmountHidden,
    this.previousDueTmp,
    this.waiterId,
    this.waiterName,
    this.openInvoiceDateHidden,
    this.totalItemsInCart,
    this.totalItemsInCartQty,
    this.subTotal,
    this.saleDate,
    this.dateTime,
    this.orderTime,
    this.chargeType,
    this.totalVat,
    this.totalPayable,
    this.totalItemDiscountAmount,
    this.subTotalWithDiscount,
    this.subTotalDiscountAmount,
    this.totalDiscountAmount,
    this.deliveryCharge,
    this.tipsAmount,
    this.deliveryChargeActualCharge,
    this.tipsAmountActualCharge,
    this.subTotalDiscountValue,
    this.subTotalDiscountType,
    this.orderType,
    this.orderStatus,
    this.saleVatObjects,
    this.ordersTable,
    this.totalOrdersTable,
    this.ordersTableText,
    this.items,
  });

  factory OrderDetails.fromJson(Map<String, dynamic> json) => OrderDetails(
    saleNo: json["sale_no"],
    waiterAppStatus: json["waiter_app_status"],
    hiddenGivenAmount: json["hidden_given_amount"],
    hiddenChangeAmount: json["hidden_change_amount"],
    randomCode: json["random_code"],
    tokenNumber: json["token_number"],
    customerId: json["customer_id"],
    customerAddress: json["customer_address"],
    customerGstNumber: json["customer_gst_number"],
    status: json["status"],
    userName: json["user_name"],
    userId: json["user_id"],
    customerName: json["customer_name"],
    deliveryPartnerId: json["delivery_partner_id"],
    deliveryPartnerRefNo: json["delivery_partner_ref_no"],
    deliveryPartnerName: json["delivery_partner_name"],
    selfOrderTableId: json["self_order_table_id"],
    selfOrderTablePerson: json["self_order_table_person"],
    roundingAmountHidden: json["rounding_amount_hidden"],
    previousDueTmp: json["previous_due_tmp"],
    waiterId: json["waiter_id"],
    waiterName: json["waiter_name"],
    openInvoiceDateHidden: json["open_invoice_date_hidden"] == null
        ? null
        : DateTime.parse(json["open_invoice_date_hidden"]).toLocal(),
    totalItemsInCart: json["total_items_in_cart"],
    totalItemsInCartQty: json["total_items_in_cart_qty"],
    subTotal: json["sub_total"],
    saleDate: json["sale_date"] == null
        ? null
        : DateTime.parse(json["sale_date"]).toLocal(),
    dateTime: json["date_time"],
    orderTime: json["order_time"],
    chargeType: json["charge_type"],
    totalVat: json["total_vat"],
    totalPayable: json["total_payable"],
    totalItemDiscountAmount: json["total_item_discount_amount"],
    subTotalWithDiscount: json["sub_total_with_discount"],
    subTotalDiscountAmount: json["sub_total_discount_amount"],
    totalDiscountAmount: json["total_discount_amount"],
    deliveryCharge: json["delivery_charge"],
    tipsAmount: json["tips_amount"],
    deliveryChargeActualCharge: json["delivery_charge_actual_charge"],
    tipsAmountActualCharge: json["tips_amount_actual_charge"],
    subTotalDiscountValue: json["sub_total_discount_value"],
    subTotalDiscountType: json["sub_total_discount_type"],
    orderType: json["order_type"],
    orderStatus: json["order_status"],
    saleVatObjects: json["sale_vat_objects"] == null
        ? []
        : List<SaleVatObject>.from(
            json["sale_vat_objects"]!.map((x) => SaleVatObject.fromJson(x)),
          ),
    ordersTable: json["orders_table"] == null
        ? []
        : List<dynamic>.from(json["orders_table"]!.map((x) => x)),
    totalOrdersTable: json["total_orders_table"],
    ordersTableText: json["orders_table_text"],
    items: json["items"] == null
        ? []
        : List<ItemItem>.from(json["items"]!.map((x) => ItemItem.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "sale_no": saleNo,
    "waiter_app_status": waiterAppStatus,
    "hidden_given_amount": hiddenGivenAmount,
    "hidden_change_amount": hiddenChangeAmount,
    "random_code": randomCode,
    "token_number": tokenNumber,
    "customer_id": customerId,
    "customer_address": customerAddress,
    "customer_gst_number": customerGstNumber,
    "status": status,
    "user_name": userName,
    "user_id": userId,
    "customer_name": customerName,
    "delivery_partner_id": deliveryPartnerId,
    "delivery_partner_ref_no": deliveryPartnerRefNo,
    "delivery_partner_name": deliveryPartnerName,
    "self_order_table_id": selfOrderTableId,
    "self_order_table_person": selfOrderTablePerson,
    "rounding_amount_hidden": roundingAmountHidden,
    "previous_due_tmp": previousDueTmp,
    "waiter_id": waiterId,
    "waiter_name": waiterName,
    "open_invoice_date_hidden":
        "${openInvoiceDateHidden!.year.toString().padLeft(4, '0')}-${openInvoiceDateHidden!.month.toString().padLeft(2, '0')}-${openInvoiceDateHidden!.day.toString().padLeft(2, '0')}",
    "total_items_in_cart": totalItemsInCart,
    "total_items_in_cart_qty": totalItemsInCartQty,
    "sub_total": subTotal,
    "sale_date":
        "${saleDate!.year.toString().padLeft(4, '0')}-${saleDate!.month.toString().padLeft(2, '0')}-${saleDate!.day.toString().padLeft(2, '0')}",
    "date_time": dateTime,
    "order_time": orderTime,
    "charge_type": chargeType,
    "total_vat": totalVat,
    "total_payable": totalPayable,
    "total_item_discount_amount": totalItemDiscountAmount,
    "sub_total_with_discount": subTotalWithDiscount,
    "sub_total_discount_amount": subTotalDiscountAmount,
    "total_discount_amount": totalDiscountAmount,
    "delivery_charge": deliveryCharge,
    "tips_amount": tipsAmount,
    "delivery_charge_actual_charge": deliveryChargeActualCharge,
    "tips_amount_actual_charge": tipsAmountActualCharge,
    "sub_total_discount_value": subTotalDiscountValue,
    "sub_total_discount_type": subTotalDiscountType,
    "order_type": orderType,
    "order_status": orderStatus,
    "sale_vat_objects": saleVatObjects == null
        ? []
        : List<dynamic>.from(saleVatObjects!.map((x) => x.toJson())),
    "orders_table": ordersTable == null
        ? []
        : List<dynamic>.from(ordersTable!.map((x) => x)),
    "total_orders_table": totalOrdersTable,
    "orders_table_text": ordersTableText,
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
  };
}

class SaleVatObject {
  String? taxFieldId;
  String? taxFieldType;
  String? taxFieldAmount;

  SaleVatObject({this.taxFieldId, this.taxFieldType, this.taxFieldAmount});

  factory SaleVatObject.fromJson(Map<String, dynamic> json) => SaleVatObject(
    taxFieldId: json["tax_field_id"],
    taxFieldType: json["tax_field_type"],
    taxFieldAmount: json["tax_field_amount"],
  );

  Map<String, dynamic> toJson() => {
    "tax_field_id": taxFieldId,
    "tax_field_type": taxFieldType,
    "tax_field_amount": taxFieldAmount,
  };
}
