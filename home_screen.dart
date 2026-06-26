import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'customer_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Provider.of<AppProvider>(context, listen: false).loadInitialData();
    });
  }

  void _addCustomerDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إضافة عميل جديد'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'اسم العميل'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<AppProvider>(context, listen: false).addCustomer(controller.text);
                Navigator.pop(context);
              }
            },
            child: Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('ديونك - العملاء'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => provider.searchCustomers(val),
              decoration: InputDecoration(
                hintText: 'بحث عن عميل...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: provider.customers.length,
              itemBuilder: (context, index) {
                final customer = provider.customers[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                  child: ListTile(
                    title: Text(customer.name, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('مدين: ${customer.totalDebit} | دائن: ${customer.totalCredit}'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CustomerDetailScreen(customer: customer)),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          _buildSummaryBar(provider),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCustomerDialog,
        child: Icon(Icons.person_add),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  Widget _buildSummaryBar(AppProvider provider) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('إجمالي الدائن', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              Text('${provider.globalTotalCredit} ر.ي', style: TextStyle(fontSize: 16)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('إجمالي المدين', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              Text('${provider.globalTotalDebit} ر.ي', style: TextStyle(fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}
