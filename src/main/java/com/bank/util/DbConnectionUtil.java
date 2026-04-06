package com.bank.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DbConnectionUtil {

  public static Connection getConnection() throws SQLException {

    try {
      Class.forName("com.mysql.cj.jdbc.Driver"); // ✅ ADD THIS
    } catch (ClassNotFoundException e) {
      throw new RuntimeException("MySQL Driver not found!", e);
    }
    String url = "jdbc:mysql://mysql-container:3306/bank_db";
    String user = "root";
    final String password = "123456";


    return DriverManager.getConnection(url, user, password);
  }
}