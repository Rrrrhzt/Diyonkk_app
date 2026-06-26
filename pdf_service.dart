import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';

class PdfService {
  static Future<void> generateCustomerReport(Customer customer, List<Debt> debts) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(level: 0, child: pw.Text('تقرير ديون العميل: ${customer.name}')),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: ['التاريخ', 'المبلغ', 'النوع', 'ملاحظات'],
                  data: debts.map((d) => [
                    d.date,
                    '${d.amount} ر.ي',
                    d.type == 'debit' ? 'مدين' : 'دائن',
                    d.note
                  ]).toList(),
                ),
                pw.SizedBox(height: 20),
                pw.Text('إجمالي المدين: ${customer.totalDebit} ر.ي'),
                pw.Text('إجمالي الدائن: ${customer.totalCredit} ر.ي'),
                pw.Text('الصافي: ${customer.totalDebit - customer.totalCredit} ر.ي'),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
