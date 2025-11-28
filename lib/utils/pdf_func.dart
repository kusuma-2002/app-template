// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This function creates a PDF invoice with the provided details and opens it.
// If something goes wrong, it shows an error message.

// Modifications:

import 'package:intl/intl.dart';
// import 'package:new_big_boss/utils/pdf_api.dart';
// import 'package:new_big_boss/utils/pdf_invoice_api.dart';
// import 'package:new_big_boss/models/invoice_pdf_model.dart';
import '../models/invoice_pdf_model.dart';
import 'custom_logger.dart';
import '../models/invoice_data_model.dart';
import 'pdf_api.dart';
import 'pdf_invoice_api.dart';

void openPdf(
    {required InvoiceDataModel invoiceData, required Function onError,required Function onSuccess}) async {
  try {
    final List<InvoiceItems> items = invoiceData.invoiceItems.map((item) {
      return item;
    }).toList();

    final invoice = Invoice(
        store: StoreModel(
            name: invoiceData.companyName,
            address: invoiceData.companyAddress1,
            state: invoiceData.companyState,
            city: "${invoiceData.companyAddress2}\t${invoiceData.companyState}",
            zipcode: invoiceData.companyZipCode,
            gstIn: invoiceData.sellerGSTIN,
            pan: invoiceData.sellerPAN),
        customer: Customer(
            name: invoiceData.customerName,
            address:
                "${invoiceData.customerAddress1} ${invoiceData.customerAddress2}",
            state: invoiceData.customerState,
            zipcode: invoiceData.customerZipCode,
            gstIn: invoiceData.memberGSTIN,
            receiverName: invoiceData.receiverName,
            receiverMobileNo: invoiceData.receiverMobileNo),
        items: items,
        info: InvoiceInfo(
            paymentId: invoiceData.paymentReference,
            paymentType: invoiceData.paymentType,
            orderNo: invoiceData.orderNo,
            invoiceNo: invoiceData.invoiceNo,
            date: DateFormat('dd-MM-yyyy')
                .format(DateTime.parse(invoiceData.orderDate))),
        amount: CalculateAmount(
          subtotal: invoiceData.subTotal,
          totalGst: invoiceData.taxAmount,
          shippingCost: invoiceData.deliveryCost,
          roundOffAmount: invoiceData.roundOffAmount,
          total: invoiceData.grandTotal,
        ));
    final pdfFile = await PdfInvoiceApi.generate(invoice);
    PdfApi.openFile(

        file: pdfFile, fileName: invoiceData.invoiceNo, onError: onError,onSuccess: onSuccess);
  } catch (e) {
    onError(e.toString());
    CustomLogger.error(e);
  }
}

// @Test123
