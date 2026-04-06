package com.bank.util;

import java.sql.*;
import java.util.*;
import java.util.function.Consumer;
import java.util.function.Function;

public class JdbcTemplate {


  public void execute(String query, Object... args) {
    try (Connection conn = DbConnectionUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(query)) {

      setParams(ps, args);
      ps.executeUpdate();

    } catch (SQLException e) {
      throw new RuntimeException("Error executing query", e);
    }
  }

  public void execute(String query, Consumer<PreparedStatement> consumer) {
    try (Connection conn = DbConnectionUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(query)) {

      consumer.accept(ps);
      ps.executeUpdate();

    } catch (SQLException e) {
      throw new RuntimeException("Error executing query", e);
    }
  }


  public <T> T findOne(String query, Function<ResultSet, T> mapper, Object... args) {
    try (Connection conn = DbConnectionUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(query)) {

      setParams(ps, args);

      ResultSet rs = ps.executeQuery();

      T result = null;
      int count = 0;

      while (rs.next()) {
        result = mapper.apply(rs);
        count++;
      }

      if (count > 1) {
        throw new RuntimeException("Expected one result but found many");
      }

      return result;

    } catch (SQLException e) {
      throw new RuntimeException("Error executing query", e);
    }
  }


  public <T> List<T> findMany(String query, Function<ResultSet, T> mapper, Object... args) {
    List<T> results = new ArrayList<>();

    try (Connection conn = DbConnectionUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(query)) {

      setParams(ps, args);

      ResultSet rs = ps.executeQuery();

      while (rs.next()) {
        results.add(mapper.apply(rs));
      }

      return results;

    } catch (SQLException e) {
      throw new RuntimeException("Error executing query", e);
    }
  }


  private void setParams(PreparedStatement ps, Object... args) throws SQLException {
    if (args == null) return;

    for (int i = 0; i < args.length; i++) {
      ps.setObject(i + 1, args[i]);
    }
  }
}