/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `PdfInvoiceApi` class generates a detailed PDF invoice with dynamic content, such as store and customer information, invoice items, and payment details.
/// The class also supports adding logos, signatures, and customizing the font style using a custom `Roboto` font.
/// The generated invoice is saved as a PDF file and can be shared or printed.

/// Modifications:
///
///

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/widgets.dart';
import 'mini_func.dart';
import '../models/invoice_data_model.dart';
import '../models/invoice_pdf_model.dart';
import 'pdf_api.dart';

class PdfInvoiceApi {
  static late Font fontStyle;
  static Future<File> generate(Invoice invoice) async {
    final pdf = Document();

    fontStyle = pw.Font.ttf(
        await rootBundle.load("lib/assets/fonts/Roboto-Regular.ttf"));
    pdf.addPage(MultiPage(
      pageFormat: PdfPageFormat.a3,
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
      footer: (context) {
        return Center(
            child: Text("Powered By Appify",
                style: const TextStyle(fontSize: 12)));
      },
      build: (context) => [
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
            decoration: BoxDecoration(border: Border.all(width: 3)),
            child: Column(children: [
              Center(
                child: Text('TAX INVOICE',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              ),
              SizedBox(height: 0.6 * PdfPageFormat.cm),
              Row(children: [
                buildStoreAddress(invoice.store),
                SizedBox(width: 4 * PdfPageFormat.cm),
                buildCustomerAddress(invoice.customer)
              ]),
              SizedBox(height: 0.6 * PdfPageFormat.cm),
              Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text("PAN: ${invoice.store.pan}",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 3 * PdfPageFormat.mm),
                          Text("GSTIN: ${invoice.store.gstIn}",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ])),
                    SizedBox(width: 4 * PdfPageFormat.cm),
                    buildShippingAddress(invoice.customer, invoice.store)
                  ]),
              SizedBox(height: 0.6 * PdfPageFormat.cm),
              buildInvoiceInfo(invoice.info),
              SizedBox(height: 0.6 * PdfPageFormat.cm),
              buildInvoice(invoice),
              buildSubTotal(invoice),
              SizedBox(height: 1 * PdfPageFormat.cm),
              buildPaymentInfo(invoice),
              SizedBox(height: 1 * PdfPageFormat.cm),
              buildSignature(invoice.store.name)
            ]))
      ],
    ));

    return await PdfApi.saveDocument(
        name: 'Invoice_${invoice.info.invoiceNo}.pdf', pdf: pdf);
  }

  static Widget buildStoreAddress(StoreModel store) => Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Sold By:",
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13, height: 1.8)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text(store.name,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text(store.address),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text(store.city),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text(store.zipcode),
        ],
      ));

  static Widget buildCustomerAddress(Customer customer) => Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Billing Address:",
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13, height: 1.8)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          if (customer.name.isNotEmpty)
            Text(customer.name,
                style: const TextStyle(fontSize: 13.5, height: 1.8)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text("${customer.address} ${customer.zipcode}",
              softWrap: true, style: const TextStyle(height: 3)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text("State/UT Code: ${customer.state}",
              softWrap: true, style: const TextStyle(height: 3)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text("GSTIN: ${customer.gstIn}", style: const TextStyle(height: 3)),
        ],
      ));

  static Widget buildShippingAddress(Customer customer, StoreModel store) =>
      Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Shipping Address:",
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13, height: 1.8)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text(
              customer.receiverName.isEmpty
                  ? customer.name
                  : customer.receiverName,
              style: TextStyle(
                  fontSize: 13.5, height: 1.8, fontWeight: FontWeight.bold)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text(
              customer.receiverMobileNo.isEmpty
                  ? customer.receiverMobileNo
                  : customer.receiverMobileNo,
              style: const TextStyle(fontSize: 13.5, height: 1.8)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text("${customer.address} ${customer.zipcode}",
              softWrap: true, style: const TextStyle(height: 3)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text("State/UT Code: ${customer.state}",
              softWrap: true, style: const TextStyle(height: 3)),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Row(children: [
            Text("Place of Supply: ",
                style: TextStyle(
                    fontSize: 13.5, height: 1.8, fontWeight: FontWeight.bold)),
            Text(store.state,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.8,
                  fontWeight: FontWeight.bold,
                )),
          ]),
          SizedBox(height: 2 * PdfPageFormat.mm),
          Text("Place of Delivery: ${customer.state}",
              style: TextStyle(
                  fontSize: 13.5, height: 1.8, fontWeight: FontWeight.bold)),
          SizedBox(height: 2 * PdfPageFormat.mm),
        ],
      ));

  static Widget buildInvoiceInfo(InvoiceInfo info) {
    final time = DateFormat('dd-MM-yyyy').format(DateTime.now());
    return Row(children: [
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("Order No: ${info.orderNo}",
            style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 3 * PdfPageFormat.mm),
        Text("Order Date: ${info.date}",
            style: TextStyle(fontWeight: FontWeight.bold)),
      ])),
      SizedBox(width: 4 * PdfPageFormat.cm),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("Invoice No: ${info.invoiceNo}",
            style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 3 * PdfPageFormat.mm),
        Text("Invoice Date: $time",
            style: TextStyle(fontWeight: FontWeight.bold)),
      ]))
    ]);
  }

  static Widget buildInvoice(Invoice invoice) {
    final headers = [
      'S.No.',
      'Description',
      'HSN Code',
      'Unit Price',
      'Discount',
      'Qty',
      'Taxable Amount',
      'SGST',
      'CGST',
      'IGST',
      'Total Amount',
    ];

    getDiscValue(InvoiceItems item) {
      if (item.discountTypeDescription == "PERCENTAGE") {
        return "${getTwoFractionalVal(item.discountAmount)}% (${indValue(item.discountPrice)})";
      } else if (item.discountTypeDescription == "AMOUNT") {
        return indValue(item.discountAmount);
      }
      return "0.00";
    }

    final shippingItem = invoice.items.last;
    List<InvoiceItems> filteredItems = [...invoice.items];
    if(shippingItem.sellingPrice == 0){
        filteredItems.removeLast();
    }

    final data = filteredItems.asMap().entries.map((entry) {

      final index = entry.key;
      final item = entry.value;
      return [
        index + 1,
        item.productName,
        item.hsnCode,
        indValue(item.unitPrice),
        getDiscValue(item),
        item.quantity,
        indValue(item.sellingPrice),
        ("${item.sgstPercent > 0 ? "(${item.sgstPercent}%)" : ""} ${indValue(item.sgst)}"),
        ("${item.cgstPercent > 0 ? "(${item.cgstPercent}%)" : ""} ${indValue(item.cgst)}"),
        ("${item.igstPercent > 0 ? "(${item.igstPercent}%)" : ""} ${indValue(item.igst)}"),
        indValue(item.sellingAmount)
      ];
    }).toList();

    const border = BorderSide(width: 1);

    return TableHelper.fromTextArray(
      headers: headers,
      data: data,
      border: const TableBorder(
          verticalInside: border,
          left: border,
          right: border,
          top: border,
          bottom: border),
      headerAlignment: Alignment.center,
      cellAlignment: Alignment.center,
      headerStyle:
          TextStyle(fontWeight: FontWeight.bold, color: PdfColors.black),
      headerDecoration: const BoxDecoration(
          color: PdfColors.white, border: Border(bottom: border)),
      cellHeight: 35,
      cellAlignments: {
        1: Alignment.centerLeft,
        3: Alignment.centerRight,
        4: Alignment.centerRight,
        5: Alignment.centerRight,
        6: Alignment.centerRight,
        7: Alignment.centerRight,
        8: Alignment.centerRight,
        9: Alignment.centerRight,
        10: Alignment.centerRight,
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(73),
        1: const pw.FixedColumnWidth(221),
        2: const pw.FixedColumnWidth(125),
        3: const pw.FixedColumnWidth(120),
        4: const pw.FixedColumnWidth(115),
        5: const pw.FixedColumnWidth(60),
        6: const pw.FixedColumnWidth(120),
        7: const pw.FixedColumnWidth(90),
        8: const pw.FixedColumnWidth(90),
        9: const pw.FixedColumnWidth(90),
        10: const pw.FixedColumnWidth(160),
      },
      cellStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.normal, font: fontStyle, fontSize: 10.5),
    );
  }

  static Widget buildSubTotal(Invoice invoice) {
    final data = [
      ["", indValue(invoice.amount.subtotal)],
      ["", ""],
      ["Round Off Value", indValue(invoice.amount.roundOffAmount)],
      ["Total", indValue(invoice.amount.total)],
    ];

    const border = BorderSide(width: 1);

    return Column(children: [
      TableHelper.fromTextArray(
        data: data,
        border: TableBorder.all(),
        headerAlignment: Alignment.center,
        cellAlignment: Alignment.center,
        headerStyle:
            TextStyle(fontWeight: FontWeight.bold, color: PdfColors.black),
        headerDecoration: const BoxDecoration(
            color: PdfColors.white, border: Border(bottom: border)),
        cellHeight: 25,
        columnWidths: {
          0: const pw.FixedColumnWidth(1104),
          1: const pw.FixedColumnWidth(160),
        },
        cellAlignments: {
          0: Alignment.centerRight,
          1: Alignment.centerRight,
        },
        cellStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.normal, font: fontStyle, fontSize: 12),
      ),
      TableHelper.fromTextArray(
        data: [
          ["Amount In Words - ${doubleToWords(invoice.amount.total)}"]
        ],
        border: TableBorder.all(),
        headerAlignment: Alignment.center,
        cellAlignment: Alignment.center,
        headerStyle:
            TextStyle(fontWeight: FontWeight.bold, color: PdfColors.black),
        headerDecoration: const BoxDecoration(
            color: PdfColors.white, border: Border(bottom: border)),
        cellHeight: 50,
        cellAlignments: {
          0: Alignment.topLeft,
        },
        cellStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          font: fontStyle,
          fontSize: 12,
        ),
      )
    ]);
  }

  static Widget buildPaymentInfo(Invoice invoice) {
    final headers = [
      'Payment Id',
      'Date',
      'Invoice Value',
      'Mode of Payment',
    ];
    final data = [
      [
        invoice.info.paymentId,
        invoice.info.date,
        indValue(invoice.amount.total),
        invoice.info.paymentType
      ]
    ];

    const border = BorderSide(width: 1);

    return TableHelper.fromTextArray(
      headers: headers,
      data: data,
      border: const TableBorder(
          verticalInside: border,
          left: border,
          right: border,
          top: border,
          bottom: border),
      headerAlignment: Alignment.center,
      cellAlignment: Alignment.center,
      headerStyle:
          TextStyle(fontWeight: FontWeight.bold, color: PdfColors.black),
      headerDecoration: const BoxDecoration(
          color: PdfColors.white, border: Border(bottom: border)),
      cellHeight: 28,
      cellStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.normal, font: fontStyle, fontSize: 12),
    );
  }

  static Widget buildSignature(String storeName) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
          width: double.infinity,
          decoration: BoxDecoration(border: Border.all(width: 1)),
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.only(bottom: 7),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(storeName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            SizedBox(height: 2 * PdfPageFormat.cm),
            Text("Authorized Signatory"),
          ])),
      Text("Whether Tax is Payable under Reverse Charge - No")
    ]);
  }

  static buildSimpleText({
    required String title,
    required String value,
  }) {
    final style = TextStyle(fontWeight: FontWeight.bold);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        Text(title, style: style),
        SizedBox(width: 2 * PdfPageFormat.mm),
        Text(value),
      ],
    );
  }

  static buildText({
    required String title,
    required String value,
    double width = double.infinity,
    bool unite = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      width: width,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: pw.TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(value,
              style: TextStyle(
                  fontWeight: unite ? FontWeight.bold : FontWeight.normal,
                  font: fontStyle),
              textAlign: TextAlign.left),
        ],
      ),
    );
  }
}
