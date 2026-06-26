import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/pdf_service.dart';
import 'package:intl/intl.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Customer customer;
  CustomerDetailScreen({required this.customer});

  @override
  _CustomerDetailScreenState createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  String _filter = 'all'; // all, paid, unpaid

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Provider.of<AppProvider>(context, listen: false).loadDebts(widget.customer.id!);
    });
  }

  void _addDebtDialog() {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String type = 'debit';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('إضافة عملية جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: amountController, decoration: InputDecoration(hintText: 'المبلغ'), keyboardType: TextInputType.number),
              TextField(controller: noteController, decoration: InputDecoration(hintText: 'ملاحظات')),
              Row(
                children: [
                  Radio(value: 'debit', groupValue: type, onChanged: (val) => setDialogState(() => type = val.toString())),
                  Text('مدين'),
                  Radio(value: 'credit', groupValue: type, onChanged: (val) => setDialogState(() => type = val.toString())),
                  Text('دائن'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (amount > 50000) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تنبيه: المبلغ يتجاوز 50,000 ريال يمني!')));
                }
                Provider.of<AppProvider>(context, listen: false).addDebt(Debt(
                  customerId: widget.customer.id!,
                  amount: amount,
                  date: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
                  note: noteController.text,
                  type: type,
                ));
                Navigator.pop(context);
              },
              child: Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final debts = provider.currentCustomerDebts.where((d) {
      if (_filter == 'paid') return d.isPaid == 1;
      if (_filter == 'unpaid') return d.isPaid == 0;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customer.name),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: () => PdfService.generateCustomerReport(widget.customer, provider.currentCustomerDebts),
          ),
          IconButton(
            icon: Icon(Icons.delete_forever, color: Colors.red),
            onPressed: () {
               provider.deleteCustomer(widget.customer.id!);
               Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: ListView.builder(
              itemCount: debts.length,
              itemBuilder: (context, index) {
                final debt = debts[index];
                return Dismissible(
                  key: Key(debt.id.toString()),
                  onDismissed: (direction) => provider.deleteDebt(debt.id!, widget.customer.id!),
                  background: Container(color: Colors.red, child: Icon(Icons.delete, color: Colors.white)),
                  child: Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      leading: Icon(debt.type == 'debit' ? Icons.arrow_upward : Icons.arrow_downward, color: debt.type == 'debit' ? Colors.red : Colors.green),
                      title: Text('${debt.amount} ر.ي'),
                      subtitle: Text('${debt.date}\n${debt.note}'),
                      trailing: Checkbox(
                        value: debt.isPaid == 1,
                        onChanged: (val) {
                          provider.updateDebt(Debt(
                            id: debt.id,
                            customerId: debt.customerId,
                            amount: debt.amount,
                            date: debt.date,
                            note: debt.note,
                            isPaid: val! ? 1 : 0,
                            type: debt.type,
                          ));
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildCustomerSummary(widget.customer),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDebtDialog,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          FilterChip(label: Text('الكل'), selected: _filter == 'all', onSelected: (s) => setState(() => _filter = 'all')),
          FilterChip(label: Text('مدفوع'), selected: _filter == 'paid', onSelected: (s) => setState(() => _filter = 'paid')),
          FilterChip(label: Text('غير مدفوع'), selected: _filter == 'unpaid', onSelected: (s) => setState(() => _filter = 'unpaid')),
        ],
      ),
    );
  }

  Widget _buildCustomerSummary(Customer customer) {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.blueGrey[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('دائن: ${customer.totalCredit} ر.ي', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          Text('مدين: ${customer.totalDebit} ر.ي', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
