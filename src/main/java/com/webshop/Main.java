package com.webshop;

import com.webshop.db.Db;
import com.webshop.model.Customer;
import com.webshop.model.Product;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Scanner;

public class Main {

    public static void main(String[] args) {
        try (Connection conn = Db.getConnection();
             Scanner scanner = new Scanner(System.in)) {

            System.out.println("=== WEB SHOP LOGIN ===");

            System.out.print("Email: ");
            String email = scanner.nextLine().trim();

            System.out.print("Password: ");
            String password = scanner.nextLine().trim();

            Customer customer = login(conn, email, password);

            if (customer == null) {
                System.out.println("Login failed.");
                return;
            }

            System.out.println("Welcome " + customer.getFullName());

            while (true) {
                List<Product> products = getProducts(conn);

                if (products.isEmpty()) {
                    System.out.println("No products in stock.");
                    return;
                }

                System.out.println("\nAvailable products:");
                for (int i = 0; i < products.size(); i++) {
                    System.out.println((i + 1) + ") " + products.get(i).displayText());
                }

                System.out.print("Choose product number (0 to exit): ");
                int choice;
                try {
                    choice = Integer.parseInt(scanner.nextLine().trim());
                } catch (NumberFormatException e) {
                    System.out.println("Please enter a number.");
                    continue;
                }

                if (choice == 0) {
                    break;
                }

                if (choice < 1 || choice > products.size()) {
                    System.out.println("Invalid choice.");
                    continue;
                }

                Product selected = products.get(choice - 1);

                try {
                    Integer orderId = callAddToCart(conn, customer.getId(), selected.getId());
                    System.out.println("Product added to cart. Order ID used: " + orderId);
                } catch (SQLException e) {
                    System.out.println("Could not add product: " + e.getMessage());
                }
            }

        } catch (SQLException e) {
            System.out.println("Database error: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static Customer login(Connection conn, String email, String password) throws SQLException {
        String sql =
                "SELECT customer_id, first_name, last_name, email " +
                        "FROM customer " +
                        "WHERE email = ? AND password = ?";

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            stmt.setString(2, password);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new Customer(
                            rs.getInt("customer_id"),
                            rs.getString("first_name"),
                            rs.getString("last_name"),
                            rs.getString("email")
                    );
                }
            }
        }

        return null;
    }

    private static List<Product> getProducts(Connection conn) throws SQLException {
        List<Product> list = new ArrayList<>();

        String sql =
                "SELECT p.product_id, p.name, b.name AS brand, " +
                        "       p.color, p.size, p.price, p.stock_qty " +
                        "FROM product p " +
                        "JOIN brand b ON p.brand_id = b.brand_id " +
                        "WHERE p.stock_qty > 0 " +
                        "ORDER BY b.name, p.name, p.size";

        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getString("name"),
                        rs.getString("brand"),
                        rs.getString("color"),
                        rs.getInt("size"),
                        rs.getDouble("price"),
                        rs.getInt("stock_qty")
                ));
            }
        }

        return list;
    }

    private static Integer callAddToCart(Connection conn, int customerId, int productId) throws SQLException {
        String call = "{CALL AddToCart(?, ?, ?, ?)}";

        try (CallableStatement stmt = conn.prepareCall(call)) {
            stmt.setInt(1, customerId);

            // p_order_id = NULL -> SP finds/creates AKTIV order
            stmt.setNull(2, Types.INTEGER);

            stmt.setInt(3, productId);

            stmt.registerOutParameter(4, Types.INTEGER);

            stmt.execute();

            return stmt.getInt(4);
        }
    }
}
