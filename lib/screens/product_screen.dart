import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import 'history_screen.dart'; // 🔥 TAMBAHAN

class ProductScreen extends StatefulWidget {
  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<Product> products = [];
  List<CartItem> cart = [];

  double total = 0;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await ApiService.getProducts();

    setState(() {
      products = data;
    });
  }

  void addToCart(Product product) {
    int index = cart.indexWhere((item) => item.productId == product.id);

    if (index != -1) {
      cart[index].qty += 1;
    } else {
      cart.add(
        CartItem(
          productId: product.id,
          name: product.name,
          price: product.price,
          discount: product.discount,
        ),
      );
    }

    calculateTotal();
  }

  void calculateTotal() {
    total = 0;

    for (var item in cart) {
      total += item.total;
    }

    setState(() {});
  }

  void removeItem(int index) {
    cart.removeAt(index);

    calculateTotal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Text("POS Bakery", style: TextStyle(color: Colors.white)),

        /// 🔥 BUTTON HISTORY
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: Row(
        children: [
          /// PRODUCT LIST
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];

                return GestureDetector(
                  onTap: () => addToCart(p),
                  child: Card(
                    elevation: 3,
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.network(p.image, fit: BoxFit.cover),
                        ),
                        SizedBox(height: 8),
                        Text(
                          p.name,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Rp ${(p.price - p.discount).toStringAsFixed(0)}",
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          /// CART
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.grey[200],
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cart.length,
                      itemBuilder: (context, index) {
                        final item = cart[index];

                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text("Qty: ${item.qty}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Rp ${item.total.toStringAsFixed(0)}",
                              ),
                              IconButton(
                                icon: Icon(Icons.delete),
                                onPressed: () => removeItem(index),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  /// TOTAL + BAYAR
                  Container(
                    padding: EdgeInsets.all(20),
                    color: Colors.orange,
                    child: Column(
                      children: [
                        Text(
                          "Total: Rp ${total.toStringAsFixed(0)}",
                          style: TextStyle(
                            fontSize: 22,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 10),

                        ElevatedButton(
                          onPressed: () async {
                            double bayar = total;
                            double kembalian = 0;

                            bool success =
                                await ApiService.createTransaction(
                              total: total,
                              bayar: bayar,
                              kembalian: kembalian,
                              metode: "QRIS",
                              cart: cart,
                            );

                            if (success) {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text("Sukses"),
                                  content: Text("Transaksi berhasil"),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);

                                        setState(() {
                                          cart.clear();
                                          total = 0;
                                        });
                                      },
                                      child: Text("OK"),
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Gagal transaksi"),
                                ),
                              );
                            }
                          },
                          child: Text("Bayar"),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}