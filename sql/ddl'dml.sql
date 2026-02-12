-- 1. Creación de la base de datos
CREATE DATABASE prueba_tecnica;
USE prueba_tecnica;

-- 2. Creación de tablas (Definición de Esquema)

CREATE TABLE productos (
    producto_id     INT PRIMARY KEY,
    nombre_producto VARCHAR(50) NOT NULL,
    categoria       VARCHAR(50),
    precio_unitario DECIMAL(10, 2) NOT NULL
);

CREATE TABLE tiendas (
    tienda_id INT PRIMARY KEY,
    ciudad    VARCHAR(50) NOT NULL,
    region    VARCHAR(50)
);

CREATE TABLE ventas (
    venta_id    INT PRIMARY KEY,
    producto_id INT,
    tienda_id   INT,
    fecha       DATE NOT NULL,
    cantidad    INT CHECK (cantidad > 0),
    FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    FOREIGN KEY (tienda_id) REFERENCES tiendas(tienda_id)
);

-- 3. Carga de datos de ejemplo

INSERT INTO productos (producto_id, nombre_producto, categoria, precio_unitario) VALUES 
(1, 'Café Espresso', 'Bebidas', 15.0),
(2, 'Té Helado Lipton', 'Bebidas', 12.0),
(3, 'Croissant', 'Panadería', 8.5),
(4, 'Sandwich de Pavo', 'Comida', 25.0),
(5, 'Pasta Gourmet', 'Comida', 30.0);

INSERT INTO tiendas (tienda_id, ciudad, region) VALUES 
(1, 'Madrid', 'Centro'),
(2, 'Barcelona', 'Este'),
(3, 'Valencia', 'Este');

INSERT INTO ventas (venta_id, producto_id, tienda_id, fecha, cantidad) VALUES 
(101, 1, 1, '2026-01-10', 2),
(102, 2, 2, '2026-01-12', 5),
(103, 1, 1, '2026-01-15', 1),
(104, 4, 2, '2026-01-20', 2),
(105, 2, 1, '2026-01-22', 3),
(106, 1, 3, '2026-01-25', 10);



SELECT 
    t.ciudad,
    SUM(v.cantidad) AS total_unidades_vendidas
FROM ventas v
INNER JOIN tiendas t ON v.tienda_id = t.tienda_id
GROUP BY t.ciudad
ORDER BY total_unidades_vendidas DESC;

SELECT 
    p.categoria,
    SUM(p.precio_unitario * v.cantidad) AS ingreso_total
FROM ventas v
INNER JOIN productos p ON v.producto_id = p.producto_id
INNER JOIN tiendas t ON v.tienda_id = t.tienda_id
WHERE t.region = 'Centro'
GROUP BY p.categoria
ORDER BY ingreso_total DESC;

SELECT p.nombre_producto
FROM productos p
LEFT JOIN ventas v 
  ON p.producto_id = v.producto_id
  AND v.fecha BETWEEN '2026-01-01' AND '2026-12-31'
WHERE v.venta_id IS NULL;


WITH ingresos_por_tienda AS (
    SELECT 
        t.tienda_id,
        SUM(p.precio_unitario * v.cantidad) AS ingreso_total
    FROM ventas v
    INNER JOIN productos p ON v.producto_id = p.producto_id
    INNER JOIN tiendas t ON v.tienda_id = t.tienda_id
    GROUP BY t.tienda_id
)
SELECT 
    tienda_id,
    ingreso_total
FROM ingresos_por_tienda
WHERE ingreso_total > (
    SELECT AVG(ingreso_total) 
    FROM ingresos_por_tienda
)
ORDER BY ingreso_total DESC;












SELECT AVG(ingreso_tienda)
    FROM (
        SELECT SUM(p.precio_unitario * v.cantidad) AS ingreso_tienda
        FROM ventas v
        INNER JOIN productos p ON v.producto_id = p.producto_id
        GROUP BY v.tienda_id) AS ingresos;
        
SELECT SUM(p.precio_unitario * v.cantidad) AS ingreso_tienda
FROM ventas v
INNER JOIN productos p ON v.producto_id = p.producto_id
GROUP BY v.tienda_id;