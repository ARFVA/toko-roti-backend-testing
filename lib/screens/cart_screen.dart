import 'package:flutter/material.dart';
import '../models/cart_item.dart';

class CartScreen extends StatefulWidget {

  final List<CartItem> cart;

  CartScreen({required this.cart});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {

  double total = 0;

  @override
  void initState() {
    super.initState();
    calculateTotal();
  }

  void calculateTotal() {

    total = 0;

    for (var item in widget.cart) {
      total += item.total;
    }

    setState(() {});
  }

  void removeItem(int index) {
    widget.cart.removeAt(index);
    calculateTotal();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Cart Kasir"),
      ),

      body: Column(
        children: [

          Expanded(
            child: ListView.builder(
              itemCount: widget.cart.length,
              itemBuilder: (context, index) {

                final item = widget.cart[index];

                return ListTile(
                  title: Text(item.name),
                  subtitle: Text("Qty: ${item.qty}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Text("Rp ${item.total}"),

                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () {
                          removeItem(index);
                        },
                      )

                    ],
                  ),
                );
              },
            ),
          ),

          Container(
            padding: EdgeInsets.all(20),
            color: Colors.orange,
            child: Column(
              children: [

                Text(
                  "Total: Rp $total",
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () {

                    /// nanti kirim ke API transaksi

                  },
                  child: Text("Bayar"),
                )

              ],
            ),
          )

        ],
      ),
    );
  }
}