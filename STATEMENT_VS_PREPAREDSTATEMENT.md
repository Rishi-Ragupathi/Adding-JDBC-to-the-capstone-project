# Statement vs PreparedStatement in JDBC

## Overview

In JDBC, both Statement and PreparedStatement are used to execute SQL queries. However, they differ in terms of **performance, security, and usage**.

##  1. Statement

###  Definition

Statement is used to execute simple SQL queries without parameters.

### Example

```java
Statement stmt = connection.createStatement();
String query = "SELECT * FROM users WHERE username='" + username + "' AND password='" + password + "'";
ResultSet rs = stmt.executeQuery(query);
```

###  Problems

*  Vulnerable to SQL Injection
*  Query is compiled every time → slower
*  Hard to maintain



##  2. PreparedStatement

###  Definition

PreparedStatement is used to execute parameterized SQL queries.

###  Example

```java
String query = "SELECT * FROM users WHERE username=? AND password=?";
PreparedStatement pstmt = connection.prepareStatement(query);
pstmt.setString(1, username);
pstmt.setString(2, password);

ResultSet rs = pstmt.executeQuery();
```

###  Advantages

*  Prevents SQL Injection
*  Precompiled → better performance
*  Cleaner and easier to maintain

---

##  Key Differences

| Feature     | Statement                   | PreparedStatement  |
| ----------- | --------------------------- | ------------------ |
| Query Type  | Static                      | Parameterized      |
| Performance | Slower                      | Faster (precompiled) |
| Security    |  Vulnerable to SQL Injection |  Safe              |
| Reusability |  No                         | Yes                |
| Syntax      | String concatenation        | Uses `?` placeholders |

---

##  SQL Injection Example

### Using Statement (Vulnerable)

```sql
username = admin  
```

Query becomes:

```sql
SELECT * FROM users WHERE username='admin' AND password='' OR '1'='1'
```
 Login bypassed 

---

### Using PreparedStatement (Safe)

```sql
SELECT * FROM users WHERE username=? AND password=?
```

 Input is treated as data, not SQL 

---
