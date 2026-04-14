const express = require("express");
const router = express.Router();

const db = require("../config/db");

router.get("/", async (req, res) => {
  try {

    const [rows] = await db.query(`
      SELECT 
        products.id,
        products.name,
        products.price,
        products.discount,
        products.stock,
        products.category_id,
        categories.name AS category,
        products.image,
        products.created_at
      FROM products
      LEFT JOIN categories
        ON products.category_id = categories.id
      ORDER BY products.id DESC
    `);

    res.json(rows);

  } catch (error) {
    res.status(500).json(error);
  }
});

router.get("/:id", async (req, res) => {
  try {

    const [rows] = await db.query(`
      SELECT 
        products.id,
        products.name,
        products.price,
        products.discount,
        products.stock,
        products.category_id,
        categories.name AS category,
        products.image,
        products.created_at
      FROM products
      LEFT JOIN categories
        ON products.category_id = categories.id
      WHERE products.id = ?
    `, [req.params.id]);

    res.json(rows[0]);

  } catch (error) {
    res.status(500).json(error);
  }
});

router.post("/", async (req, res) => {
  try {

    const { name, price, discount, stock, category_id, image } = req.body;

    const [result] = await db.query(
      `INSERT INTO products 
      (name, price, discount, stock, category_id, image) 
      VALUES (?,?,?,?,?,?)`,
      [name, price, discount, stock, category_id, image]
    );

    res.json({
      message: "Product added",
      id: result.insertId
    });

  } catch (error) {
    res.status(500).json(error);
  }
});

router.put("/:id", async (req, res) => {
  try {

    const { name, price, discount, stock, category_id, image } = req.body;

    await db.query(
      `UPDATE products 
      SET name=?, price=?, discount=?, stock=?, category_id=?, image=? 
      WHERE id=?`,
      [name, price, discount, stock, category_id, image, req.params.id]
    );

    res.json({ message: "Product updated" });

  } catch (error) {
    res.status(500).json(error);
  }
});

router.delete("/:id", async (req, res) => {
  try {

    await db.query(
      "DELETE FROM products WHERE id=?",
      [req.params.id]
    );

    res.json({ message: "Product deleted" });

  } catch (error) {
    res.status(500).json(error);
  }
});


module.exports = router;