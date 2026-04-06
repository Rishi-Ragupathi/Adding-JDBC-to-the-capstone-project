package com.bank.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
public class DbConnectionUtil {

  public static Connection getConnection() throws SQLException {

    String env = System.getProperty("env", "prod");

    try {
      if ("test".equals(env)) {
        Class.forName("org.h2.Driver");

        return DriverManager.getConnection(
                "jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1",
                "sa",
                ""
        );
      } else {
        Class.forName("com.mysql.cj.jdbc.Driver");

        return DriverManager.getConnection(
                "jdbc:mysql://localhost:3307/bank_db",
                "root",
                "123456"
        );
      }
    } catch (ClassNotFoundException e) {
      throw new RuntimeException(e);
    }
  }
}