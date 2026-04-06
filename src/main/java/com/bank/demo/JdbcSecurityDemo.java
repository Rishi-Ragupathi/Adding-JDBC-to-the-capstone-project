package com.bank.demo;

import com.bank.util.DbConnectionUtil;

import java.sql.*;
import java.util.Scanner;

public class JdbcSecurityDemo {

  //  Vulnerable
  public static void loginWithStatement(String username) {

    try (Connection conn = DbConnectionUtil.getConnection();
         Statement stmt = conn.createStatement()) {
      String query = "SELECT * FROM customer WHERE name='" + username +
              "' ";

      System.out.println("Query: " + query);

      ResultSet rs = stmt.executeQuery(query);

      if (rs.next()) {
        System.out.println(" Login SUCCESS (Statement)");
      } else {
        System.out.println(" Login FAILED (Statement)");
      }

    } catch (Exception e) {
      e.printStackTrace();
    }
  }

  //  Secure
  public static void loginWithPreparedStatement(String username) {
    try (Connection conn = DbConnectionUtil.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(
                 "SELECT * FROM customer WHERE name=? ")) {

      pstmt.setString(1, username);

      ResultSet rs = pstmt.executeQuery();

      if (rs.next()) {
        System.out.println(" Login SUCCESS (PreparedStatement)");
      } else {
        System.out.println(" Login FAILED (PreparedStatement)");
      }

    } catch (Exception e) {
      e.printStackTrace();
    }
  }

  //  MAIN METHOD (Entry point)
  public static void main(String[] args) {

    Scanner sc = new Scanner(System.in);

    String user = System.getenv("USERNAME");


    System.out.println("\n--- Testing Statement ---");
    loginWithStatement(user);

    System.out.println("\n--- Testing PreparedStatement ---");
    loginWithPreparedStatement(user);
  }
}