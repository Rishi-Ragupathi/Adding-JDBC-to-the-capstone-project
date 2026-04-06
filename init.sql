
CREATE DATABASE IF NOT EXISTS bank_db;
USE bank_db;


CREATE TABLE address (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    street VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    zip_code VARCHAR(20)
);

CREATE TABLE customer (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(20),
    address_id BIGINT,
    FOREIGN KEY (address_id) REFERENCES address(id)
);


INSERT INTO address (street, city, state, zip_code) VALUES
    ('Tambaram West', 'Chennai', 'Tamil Nadu', '600045'),
    ('Velachery Main Road', 'Chennai', 'Tamil Nadu', '600042');

INSERT INTO customer (name, email, phone, address_id) VALUES
    ('Rishi Kumar', 'rishikumar@gmail.com', '9443444401', 1),
    ('Arun Prakash', 'arun@gmail.com', '9443444402', 2);

