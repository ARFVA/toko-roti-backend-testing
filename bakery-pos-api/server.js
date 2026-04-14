const express = require("express");
const app = express();

//Produk
const productRoutes = require("./routes/productRoutes");

app.use(express.json());

app.use("/images", express.static("public/images"));

app.use("/api/products", productRoutes);

app.listen(3000, "0.0.0.0", () => {
  console.log("Server running on port 3000");
});

//Transaksi
const transactionRoutes = require("./routes/transactionRoutes");

app.use("/api/transactions", transactionRoutes);