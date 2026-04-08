/* Me aseguro de estar usando la base */
USE libreria_sampedro;

/* INSERCIÓN DE DATOS                                        */
/* (todo esto lo practiqué antes en un borrador y después lo  */
/* pasé al script final)                                     */

INSERT INTO sucursal (nombre, ciudad, direccion) VALUES
('Sucursal El Principito', 'La Plata', 'Calle Falsa 123'),
('Sucursal Maximo Meridio', 'La Plata', 'Calle Decima');

INSERT INTO autor (nombre, nacionalidad) VALUES
('Laura Gallego', 'España'),
('Julia Quinn', 'Estados Unidos');

INSERT INTO editorial (nombre, pais) VALUES
('Planeta', 'España'),
('Penguin Random House', 'Estados Unidos');

INSERT INTO categoria (nombre, descripcion) VALUES
('Novela', 'Ficción narrativa'),
('Romance', 'Historias románticas');

INSERT INTO libros (isbn, titulo, genero, precio_actual, id_autor, id_editorial, id_categoria) VALUES
('155412315', 'Donde los Arboles Cantan', 'Novela', 50000, 1, 1, 1),
('254854145', 'Bridgerton', 'Novela', 43500, 2, 2, 2);

INSERT INTO vendedor (nombre, apellido, dni, email, id_sucursal) VALUES
('Ariana', 'Sampedro', '43195629', 'sampedroari@gmail.com', 1),
('Carlos', 'Baltazar', '39222333', 'carlos@gmail.com', 2);

INSERT INTO cliente (nombre, apellido, dni, email, telefono) VALUES
('Lucia', 'Fernandez', '40111222', 'lucia@gmail.com', '221111'),
('Matias', 'Lopez', '38999111', 'mati@gmail.com', '221222');

INSERT INTO medio_pago (nombre) VALUES
('Efectivo'),
('Credito');

INSERT INTO proveedor (nombre, telefono, email, ciudad) VALUES
('Distribuidora Sur', '2214441111', 'contacto@distsur.com', 'La Plata'),
('Libros del Centro', '2214442222', 'ventas@libros.com', 'Buenos Aires');

INSERT INTO compra (fecha, total_compra, id_proveedor, id_sucursal) VALUES
('2026-02-05', 70000, 1, 1),
('2026-02-06', 50000, 2, 2);

INSERT INTO detalle_compra (id_compra, isbn, cantidad, precio_unitario) VALUES
(1, '155412315', 2, 35000),
(2, '254854145', 1, 50000);

INSERT INTO stock_sucursal (id_sucursal, isbn, cantidad_disponible) VALUES
(1, '155412315', 8),
(1, '254854145', 5),
(2, '155412315', 3),
(2, '254854145', 7);

INSERT INTO venta (fecha, hora, total_venta, id_sucursal, id_vendedor, id_cliente, id_medio_pago) VALUES
('2026-02-10', '10:15:00', 27400, 1, 1, 1, 1),
('2026-02-10', '12:40:00', 14900, 2, 2, 2, 2);

INSERT INTO detalle_de_venta (cantidad, precio_unitario, id_venta, isbn) VALUES
(1, 50000, 1, '155412315'),
(1, 43500, 1, '254854145');

/* PRUEBA DE FUNCIONES                                       */

SELECT titulo, f_descuento(precio_actual) AS precio_con_descuento
FROM libros;

SELECT f_total_item(2, 50000) AS total_calculado;

/* PRUEBA DE PROCEDURES                                      */

CALL listar_libros();

CALL listar_ventas_por_sucursal(1);

/* PRUEBA DE TRIGGERS (se ejecutan automáticamente)           */

/* Inserto una venta nueva para disparar trigger */
INSERT INTO venta (fecha, hora, total_venta, id_sucursal, id_vendedor, id_cliente, id_medio_pago)
VALUES ('2026-02-11', '16:20:00', 50000, 1, 1, 1, 2);

/* Verifico auditoría */
SELECT * FROM auditoria_venta;

/* CONSULTAS / INFORMES (PARTE ANALÍTICA SQL)                */

/* Ventas totales por sucursal */
SELECT s.nombre, SUM(v.total_venta) AS total
FROM venta v
JOIN sucursal s ON v.id_sucursal = s.id_sucursal
GROUP BY s.nombre;

/* Ventas por vendedor */
SELECT ve.nombre, ve.apellido, COUNT(v.id_venta) AS cantidad_ventas
FROM venta v
JOIN vendedor ve ON v.id_vendedor = ve.id_vendedor
GROUP BY ve.nombre, ve.apellido;

/* Libros más vendidos */
SELECT l.titulo, SUM(d.cantidad) AS total_vendido
FROM detalle_de_venta d
JOIN libros l ON d.isbn = l.isbn
GROUP BY l.titulo;

/* Stock por sucursal */
SELECT s.nombre, l.titulo, st.cantidad_disponible
FROM stock_sucursal st
JOIN sucursal s ON st.id_sucursal = s.id_sucursal
JOIN libros l ON st.isbn = l.isbn;