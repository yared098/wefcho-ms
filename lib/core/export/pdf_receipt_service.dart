import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/sales/domain/entities/sales_entities.dart';

class PdfReceiptService {
  PdfReceiptService._();

  static final DateFormat _dtFmt = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _dFmt = DateFormat('yyyy-MM-dd');

  static Future<Uint8List> buildSaleReceipt({
    required BusinessSettings settings,
    required SaleRecord sale,
    required List<SaleItemRecord> items,
  }) async {
    final pw.Document doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Text(
                settings.businessName,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (settings.phoneNumber != null)
                pw.Text('Phone: ${settings.phoneNumber}'),
              if (settings.address != null)
                pw.Text('Address: ${settings.address}'),
              pw.Divider(),
              pw.Text(
                'SALES RECEIPT: ${sale.receiptNumber}',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text('Date: ${_dtFmt.format(sale.saleDate)}'),
              pw.Text('Customer: ${sale.customerName ?? 'Walk-in Customer'}'),
              pw.Text('Payment Method: ${sale.paymentMethod.toUpperCase()}'),
              pw.Text('Status: ${sale.paymentStatus.toUpperCase()}'),
              pw.SizedBox(height: 16),
              pw.TableHelper.fromTextArray(
                headers: <String>['Product', 'Qty', 'Unit Price', 'Total'],
                data: items
                    .map(
                      (SaleItemRecord i) => <String>[
                        i.productName,
                        '${i.quantity} ${i.unit}',
                        i.unitPrice.toStringAsFixed(2),
                        i.lineTotal.toStringAsFixed(2),
                      ],
                    )
                    .toList(),
              ),
              pw.SizedBox(height: 16),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: <pw.Widget>[
                    pw.Text(
                      'Subtotal: ${sale.subtotal.toStringAsFixed(2)} ${settings.currencyCode}',
                    ),
                    pw.Text(
                      'Discount: ${sale.discount.toStringAsFixed(2)} ${settings.currencyCode}',
                    ),
                    pw.Text(
                      'Total: ${sale.totalAmount.toStringAsFixed(2)} ${settings.currencyCode}',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Paid: ${sale.paidAmount.toStringAsFixed(2)} ${settings.currencyCode}',
                    ),
                    if (sale.totalAmount - sale.paidAmount > 0.01)
                      pw.Text(
                        'Balance Due: ${(sale.totalAmount - sale.paidAmount).toStringAsFixed(2)} ${settings.currencyCode}',
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> buildPaymentReceipt({
    required BusinessSettings settings,
    required PaymentRecord payment,
  }) async {
    final pw.Document doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Text(
                settings.businessName,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),
              pw.Text(
                'PAYMENT RECEIPT: ${payment.receiptNumber}',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Date: ${_dtFmt.format(payment.paymentDate)}'),
              pw.Text('Customer: ${payment.customerName ?? '-'}'),
              pw.Text(
                'Amount Paid: ${payment.amount.toStringAsFixed(2)} ${settings.currencyCode}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text('Method: ${payment.paymentMethod.toUpperCase()}'),
              if (payment.notes != null) pw.Text('Notes: ${payment.notes}'),
              pw.SizedBox(height: 16),
              pw.Text('Recorded by: ${payment.username ?? 'system'}'),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> buildCustomerStatement({
    required BusinessSettings settings,
    required Customer customer,
    required List<CreditTransaction> credits,
    required List<PaymentRecord> payments,
  }) async {
    final pw.Document doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return <pw.Widget>[
            pw.Text(
              '${settings.businessName} - Customer Credit Statement',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Text('Customer: ${customer.fullName} (${customer.phoneNumber})'),
            pw.Text(
              'Total Outstanding: ${customer.outstandingBalance.toStringAsFixed(2)} ${settings.currencyCode}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Divider(),
            pw.Text(
              'Credit Transactions',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: <String>[
                'Date',
                'Due Date',
                'Total',
                'Paid',
                'Balance',
                'Status',
              ],
              data: credits
                  .map(
                    (CreditTransaction c) => <String>[
                      _dFmt.format(c.creditDate),
                      _dFmt.format(c.dueDate),
                      c.totalAmount.toStringAsFixed(2),
                      c.totalPaidAmount.toStringAsFixed(2),
                      c.outstandingBalance.toStringAsFixed(2),
                      c.status.toUpperCase(),
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Payment History',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: <String>['Receipt', 'Date', 'Amount', 'Method'],
              data: payments
                  .map(
                    (PaymentRecord p) => <String>[
                      p.receiptNumber,
                      _dtFmt.format(p.paymentDate),
                      p.amount.toStringAsFixed(2),
                      p.paymentMethod.toUpperCase(),
                    ],
                  )
                  .toList(),
            ),
          ];
        },
      ),
    );
    return doc.save();
  }
}
