/* Arranco borrando la base si ya existe para evitar errores */
DROP DATABASE IF EXISTS libreria_sampedro;

/* Creo la base desde cero */
CREATE DATABASE libreria_sampedro;

/* Me posiciono dentro de la base */
USE libreria_sampedro;

CREATE TABLE sucursal (
    id_sucursal INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    direccion VARCHAR(150) NOT NULL
);

CREATE TABLE autor (
    id_autor INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(100) NOT NULL
);

CREATE TABLE editorial (
    id_editorial INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    pais VARCHAR(100)
);

CREATE TABLE categoria (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(200)
);

CREATE TABLE libros (
    isbn VARCHAR(20) PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    genero VARCHAR(100) NOT NULL,
    precio_actual DECIMAL(10,2) NOT NULL,
    id_autor INT NOT NULL,
    id_editorial INT NOT NULL,
    id_categoria INT NOT NULL,
    FOREIGN KEY (id_autor) REFERENCES autor(id_autor),
    FOREIGN KEY (id_editorial) REFERENCES editorial(id_editorial),
    FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria)
);

CREATE TABLE vendedor (
    id_vendedor INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    id_sucursal INT NOT NULL,
    FOREIGN KEY (id_sucursal) REFERENCES sucursal(id_sucursal)
);

CREATE TABLE cliente (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(50)
);

CREATE TABLE medio_pago (
    id_medio_pago INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE venta (
    id_venta INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    total_venta DECIMAL(10,2) NOT NULL,
    id_sucursal INT NOT NULL,
    id_vendedor INT NOT NULL,
    id_cliente INT NOT NULL,
    id_medio_pago INT NOT NULL,
    FOREIGN KEY (id_sucursal) REFERENCES sucursal(id_sucursal),
    FOREIGN KEY (id_vendedor) REFERENCES vendedor(id_vendedor),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    FOREIGN KEY (id_medio_pago) REFERENCES medio_pago(id_medio_pago)
);

CREATE TABLE detalle_de_venta (
    id_detalle INT PRIMARY KEY AUTO_INCREMENT,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    id_venta INT NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES venta(id_venta),
    FOREIGN KEY (isbn) REFERENCES libros(isbn)
);

CREATE TABLE proveedor (
    id_proveedor INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(50),
    email VARCHAR(150),
    ciudad VARCHAR(100)
);

CREATE TABLE compra (
    id_compra INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    total_compra DECIMAL(10,2) NOT NULL,
    id_proveedor INT NOT NULL,
    id_sucursal INT NOT NULL,
    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor),
    FOREIGN KEY (id_sucursal) REFERENCES sucursal(id_sucursal)
);

CREATE TABLE detalle_compra (
    id_detalle_compra INT PRIMARY KEY AUTO_INCREMENT,
    id_compra INT NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_compra) REFERENCES compra(id_compra),
    FOREIGN KEY (isbn) REFERENCES libros(isbn)
);

CREATE TABLE stock_sucursal (
    id_stock INT PRIMARY KEY AUTO_INCREMENT,
    id_sucursal INT NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    cantidad_disponible INT NOT NULL,
    FOREIGN KEY (id_sucursal) REFERENCES sucursal(id_sucursal),
    FOREIGN KEY (isbn) REFERENCES libros(isbn)
);

/* TABLAS DE AUDITORÍA                                       */

CREATE TABLE auditoria_venta (
    id_auditoria INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATETIME,
    accion VARCHAR(100)
);

CREATE TABLE auditoria_libros (
    id_auditoria INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATETIME,
    accion VARCHAR(100)
);

DELIMITER //
CREATE FUNCTION f_descuento(precio DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN precio * 0.9;
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION f_total_item(cantidad INT, precio DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN cantidad * precio;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE listar_libros()
BEGIN
    SELECT * FROM libros;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE listar_ventas_por_sucursal(IN p_id INT)
BEGIN
    SELECT * FROM venta WHERE id_sucursal = p_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER tr_registro_libro
AFTER INSERT ON libros
FOR EACH ROW
BEGIN
    INSERT INTO auditoria_libros (fecha, accion)
    VALUES (NOW(), 'Se insertó un libro');
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER tr_registro_venta
AFTER INSERT ON venta
FOR EACH ROW
BEGIN
    INSERT INTO auditoria_venta (fecha, accion)
    VALUES (NOW(), 'Se insertó una venta');
END //
DELIMITER ;

CREATE VIEW vista_libros_autores AS
SELECT l.titulo, l.genero, a.nombre
FROM libros l
JOIN autor a ON l.id_autor = a.id_autor;

CREATE VIEW vista_ventas_vendedores AS
SELECT v.id_venta, v.fecha, v.total_venta, ve.nombre, ve.apellido
FROM venta v
JOIN vendedor ve ON v.id_vendedor = ve.id_vendedor;

CREATE VIEW vista_detalle_ventas AS
SELECT d.id_detalle, l.titulo, d.cantidad, d.precio_unitario
FROM detalle_de_venta d
JOIN libros l ON d.isbn = l.isbn;

CREATE VIEW vista_stock AS
SELECT s.nombre AS sucursal, l.titulo, st.cantidad_disponible
FROM stock_sucursal st
JOIN sucursal s ON st.id_sucursal = s.id_sucursal
JOIN libros l ON st.isbn = l.isbn;

CREATE VIEW vista_compras_proveedor AS
SELECT c.id_compra, p.nombre AS proveedor, c.total_compra
FROM compra c
JOIN proveedor p ON c.id_proveedor = p.id_proveedor;