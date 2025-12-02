-- 03_Clinic_Schema_Setup.sql
-- Schema setup for Clinic Management System

DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinics;
DROP TABLE IF EXISTS customer;

CREATE TABLE clinics (
    cid VARCHAR(64) PRIMARY KEY,
    clinic_name VARCHAR(255) NOT NULL,
    city VARCHAR(255),
    state VARCHAR(255),
    country VARCHAR(255)
);

CREATE TABLE customer (
    uid VARCHAR(64) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    mobile VARCHAR(32)
);

CREATE TABLE clinic_sales (
    oid VARCHAR(64) PRIMARY KEY,
    uid VARCHAR(64) NOT NULL,
    cid VARCHAR(64) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    datetime DATETIME NOT NULL,
    sales_channel VARCHAR(64) NOT NULL,
    CONSTRAINT fk_sales_customer
        FOREIGN KEY (uid) REFERENCES customer(uid),
    CONSTRAINT fk_sales_clinic
        FOREIGN KEY (cid) REFERENCES clinics(cid)
);

CREATE TABLE expenses (
    eid VARCHAR(64) PRIMARY KEY,
    cid VARCHAR(64) NOT NULL,
    description VARCHAR(255),
    amount DECIMAL(12,2) NOT NULL,
    datetime DATETIME NOT NULL,
    CONSTRAINT fk_expenses_clinic
        FOREIGN KEY (cid) REFERENCES clinics(cid)
);

-- Sample data (extend this as needed)
INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ clinic', 'lorem', 'ipsum', 'dolor');

INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX');

INSERT INTO clinic_sales (oid, uid, cid, amount, datetime, sales_channel) VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodat');

INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557, '2021-09-23 07:36:48');
