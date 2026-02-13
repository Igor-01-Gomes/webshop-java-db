package com.webshop.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Db {

    private static final String URL =
            "jdbc:mysql://127.0.0.1:3306/webshop?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "webshop_user";
    private static final String PASSWORD = "webshop_pass";

    public static Connection getConnection() throws SQLException {
        try {
            // Säkerställer att JDBC-drivern är laddad
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC driver not found on classpath. Make sure mysql-connector-j is added.", e);
        }

        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
