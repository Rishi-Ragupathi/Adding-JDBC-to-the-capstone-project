package com.bank.service;

import com.bank.util.DbConnectionUtil;
import com.bank.util.JdbcTemplate;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

class JdbcTemplateTest {

  private JdbcTemplate jdbcTemplate = new JdbcTemplate();

  @Test
  void testFindOne() {
    String name = jdbcTemplate.findOne(
            "SELECT name FROM customer WHERE id=?",
            rs -> {
              try {
                return rs.getString("name");
              } catch (SQLException e) {
                throw new RuntimeException(e);
              }
            },
            1
    );

    assertEquals("Rishi", name);
  }

  @Test
  void testFindMany() {
    List<String> names = jdbcTemplate.findMany(
            "SELECT name FROM customer",
            rs -> {
              try {
                return rs.getString("name");
              } catch (SQLException e) {
                throw new RuntimeException(e);
              }
            }
    );

    assertFalse(names.isEmpty());
  }

  @Test
  void testExecuteInsert() {
    jdbcTemplate.execute("INSERT INTO customer VALUES (?, ?)", 2, "Arun");

    String name = jdbcTemplate.findOne(
            "SELECT name FROM customer WHERE id=?",
            rs -> {
              try {
                return rs.getString("name");
              } catch (SQLException e) {
                throw new RuntimeException(e);
              }
            },
            2
    );

    assertEquals("Arun", name);
  }
  @BeforeAll
  static void initDb() throws Exception {
    System.setProperty("env", "test");

    try (Connection conn = DbConnectionUtil.getConnection();
         Statement stmt = conn.createStatement()) {

      stmt.execute("""
            CREATE TABLE customer (
                id BIGINT PRIMARY KEY,
                name VARCHAR(255)
            )
        """);

      stmt.execute("INSERT INTO customer VALUES (1, 'Rishi')");
    }
  }
}