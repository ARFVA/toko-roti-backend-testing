import 'package:flutter/material.dart';

class DetailScreen extends StatelessWidget {

  final Map data;

  DetailScreen({required this.data});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Transaksi"),
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text("ID: ${data['id_transaksi']}"),
            Text("Tanggal: ${data['tanggal']}"),
            Text("Metode: ${data['metode_pembayaran']}"),

            SizedBox(height: 20),

            Text("Item:", style: TextStyle(fontWeight: FontWeight.bold)),

            Expanded(
              child: ListView.builder(
                itemCount: data['items'].length,
                itemBuilder: (context, index) {

                  final item = data['items'][index];

                  return ListTile(
                    title: Text(item['nama_produk']),
                    subtitle: Text("Qty: ${item['qty']}"),
                    trailing: Text("Rp ${item['subtotal']}"),
                  );
                },
              ),
            ),

            Divider(),

            Text("Total: Rp ${data['total_harga']}"),
            Text("Bayar: Rp ${data['jumlah_bayar']}"),
            Text("Kembalian: Rp ${data['kembalian']}"),

          ],
        ),
      ),
    );
  }
}