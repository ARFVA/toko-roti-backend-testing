import 'package:flutter/material.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List transactions = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ========================
  // LOAD DATA TRANSAKSI
  // ========================
  void loadData() async {
    try {
      final data = await ApiService.getTransactions();

      setState(() {
        transactions = data;
      });
    } catch (e) {
      print("ERROR LOAD TRANSACTION: $e");
    }
  }

  // ========================
  // SHOW DETAIL
  // ========================
  void showDetail(int id) async {
    try {
      final detail = await ApiService.getTransactionDetail(id);

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Detail Transaksi #$id"),
            content: Container(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: detail.length,
                itemBuilder: (context, index) {
                  final d = detail[index];

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text(
                        d['name'] ?? '-',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 5),

                          Text("Qty: ${d['quantity'] ?? 0}"),

                          Text(
                            "Harga: Rp ${formatRupiah(d['price'])}",
                          ),

                          // 🔥 TAMBAHAN DISKON
                          Text(
                            "Diskon: Rp ${formatRupiah(d['discount'])}",
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                      trailing: Text(
                        "Rp ${formatRupiah(d['subtotal'])}",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Tutup"),
              )
            ],
          );
        },
      );
    } catch (e) {
      print("ERROR DETAIL: $e");
    }
  }

  // ========================
  // FORMAT RUPIAH
  // ========================
  String formatRupiah(dynamic value) {
    if (value == null) return "0";
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Riwayat Transaksi"),
        backgroundColor: Colors.orange,
      ),

      body: transactions.isEmpty
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final t = transactions[index];
                final id = t['id'];

                return Card(
                  margin: EdgeInsets.all(10),
                  elevation: 3,
                  child: ListTile(
                    title: Text(
                      "Total: Rp ${formatRupiah(t['total_harga'])}",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5),

                        Text(
                          "Bayar: Rp ${formatRupiah(t['jumlah_bayar'])}",
                        ),

                        // 🔥 KEMBALIAN
                        Text(
                          "Kembalian: Rp ${formatRupiah(t['kembalian'])}",
                          style: TextStyle(color: Colors.green),
                        ),

                        Text("Metode: ${t['metode_pembayaran'] ?? '-'}"),
                        Text("Tanggal: ${t['tanggal'] ?? '-'}"),
                      ],
                    ),

                    trailing: Icon(Icons.arrow_forward_ios),

                    onTap: () {
                      if (id == null) {
                        print("ID NULL ❌");
                        return;
                      }

                      showDetail(id);
                    },
                  ),
                );
              },
            ),
    );
  }
}