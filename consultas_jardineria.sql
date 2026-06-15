-- Consultas requeridas - Base de datos Jardinería
-- Autor: Christopher Ayala
-- Instrucción: ejecutar primero el archivo jardineria.sql y luego estas consultas.
USE jardineria;

-- 1. Listar información básica de las oficinas
SELECT 
    codigo_oficina,
    ciudad,
    pais,
    telefono
FROM oficina;

-- 2. Obtener los empleados por oficina
SELECT 
    o.codigo_oficina,
    e.nombre,
    e.apellido1,
    e.apellido2,
    e.puesto
FROM oficina o
INNER JOIN empleado e 
    ON o.codigo_oficina = e.codigo_oficina
ORDER BY o.codigo_oficina, e.apellido1, e.apellido2, e.nombre;

-- 3. Calcular el promedio del límite de crédito de los clientes por región
SELECT 
    region,
    AVG(limite_credito) AS promedio_limite_credito
FROM cliente
GROUP BY region
ORDER BY region;

-- 4. Listar clientes con sus representantes de ventas
SELECT 
    c.nombre_cliente,
    CONCAT(e.nombre, ' ', e.apellido1, ' ', IFNULL(e.apellido2, '')) AS representante_ventas
FROM cliente c
LEFT JOIN empleado e 
    ON c.codigo_empleado_rep_ventas = e.codigo_empleado
ORDER BY c.nombre_cliente;

-- 5. Obtener productos disponibles y en stock
SELECT 
    codigo_producto,
    nombre,
    cantidad_en_stock
FROM producto
WHERE cantidad_en_stock >= 1
ORDER BY nombre;

-- 6. Productos con precios por debajo del promedio
SELECT 
    codigo_producto,
    nombre,
    precio_venta
FROM producto
WHERE precio_venta < (
    SELECT AVG(precio_venta)
    FROM producto
)
ORDER BY precio_venta ASC;

-- 7. Pedidos pendientes por cliente
SELECT 
    p.codigo_pedido,
    p.estado,
    c.nombre_cliente
FROM pedido p
INNER JOIN cliente c 
    ON p.codigo_cliente = c.codigo_cliente
WHERE p.estado <> 'Entregado'
ORDER BY c.nombre_cliente, p.codigo_pedido;

-- 8. Total de productos por categoría o gama
SELECT 
    gama,
    COUNT(*) AS total_productos
FROM producto
GROUP BY gama
ORDER BY total_productos DESC;

-- 9. Ingresos totales generados por cliente
SELECT 
    c.codigo_cliente,
    c.nombre_cliente,
    SUM(pa.total) AS ingresos_totales
FROM cliente c
INNER JOIN pago pa 
    ON c.codigo_cliente = pa.codigo_cliente
GROUP BY c.codigo_cliente, c.nombre_cliente
ORDER BY ingresos_totales DESC;

-- 10. Pedidos realizados en un rango de fechas
-- Cambiar las fechas según lo solicitado.
SELECT 
    codigo_pedido,
    fecha_pedido,
    fecha_esperada,
    fecha_entrega,
    estado
FROM pedido
WHERE fecha_pedido BETWEEN '2008-01-01' AND '2008-12-31'
ORDER BY fecha_pedido;

-- 11. Detalles de un pedido específico
-- Cambiar el código de pedido según lo solicitado.
SELECT 
    dp.codigo_pedido,
    pr.codigo_producto,
    pr.nombre AS producto,
    dp.cantidad,
    dp.precio_unidad,
    (dp.cantidad * dp.precio_unidad) AS precio_total_linea
FROM detalle_pedido dp
INNER JOIN producto pr 
    ON dp.codigo_producto = pr.codigo_producto
WHERE dp.codigo_pedido = 1
ORDER BY dp.numero_linea;

-- 12. Productos más vendidos
SELECT 
    pr.codigo_producto,
    pr.nombre,
    SUM(dp.cantidad) AS cantidad_total_vendida
FROM detalle_pedido dp
INNER JOIN producto pr 
    ON dp.codigo_producto = pr.codigo_producto
GROUP BY pr.codigo_producto, pr.nombre
ORDER BY cantidad_total_vendida DESC;

-- 13. Pedidos con un valor total superior al promedio
SELECT 
    total_pedido.codigo_pedido,
    total_pedido.valor_total
FROM (
    SELECT 
        codigo_pedido,
        SUM(cantidad * precio_unidad) AS valor_total
    FROM detalle_pedido
    GROUP BY codigo_pedido
) AS total_pedido
WHERE total_pedido.valor_total > (
    SELECT AVG(valor_total)
    FROM (
        SELECT 
            codigo_pedido,
            SUM(cantidad * precio_unidad) AS valor_total
        FROM detalle_pedido
        GROUP BY codigo_pedido
    ) AS promedio_pedidos
)
ORDER BY total_pedido.valor_total DESC;

-- 14. Clientes sin representante de ventas asignado
SELECT 
    codigo_cliente,
    nombre_cliente,
    ciudad,
    pais
FROM cliente
WHERE codigo_empleado_rep_ventas IS NULL
ORDER BY nombre_cliente;

-- 15. Número total de empleados por oficina
SELECT 
    o.codigo_oficina,
    o.ciudad,
    COUNT(e.codigo_empleado) AS total_empleados
FROM oficina o
LEFT JOIN empleado e 
    ON o.codigo_oficina = e.codigo_oficina
GROUP BY o.codigo_oficina, o.ciudad
ORDER BY total_empleados DESC;

-- 16. Pagos realizados en una forma específica
-- Cambiar 'Tarjeta de Crédito' por la forma de pago requerida.
SELECT 
    codigo_cliente,
    forma_pago,
    id_transaccion,
    fecha_pago,
    total
FROM pago
WHERE forma_pago = 'Tarjeta de Crédito'
ORDER BY fecha_pago;

-- 17. Ingresos mensuales
SELECT 
    DATE_FORMAT(fecha_pago, '%Y-%m') AS mes,
    SUM(total) AS ingresos_mensuales
FROM pago
GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
ORDER BY mes;

-- 18. Clientes con múltiples pedidos
SELECT 
    c.codigo_cliente,
    c.nombre_cliente,
    COUNT(p.codigo_pedido) AS total_pedidos
FROM cliente c
INNER JOIN pedido p 
    ON c.codigo_cliente = p.codigo_cliente
GROUP BY c.codigo_cliente, c.nombre_cliente
HAVING COUNT(p.codigo_pedido) > 1
ORDER BY total_pedidos DESC;

-- 19. Pedidos con productos agotados
SELECT DISTINCT
    p.codigo_pedido,
    p.fecha_pedido,
    p.estado,
    pr.codigo_producto,
    pr.nombre AS producto,
    pr.cantidad_en_stock
FROM pedido p
INNER JOIN detalle_pedido dp 
    ON p.codigo_pedido = dp.codigo_pedido
INNER JOIN producto pr 
    ON dp.codigo_producto = pr.codigo_producto
WHERE pr.cantidad_en_stock = 0
ORDER BY p.codigo_pedido;

-- 20. Promedio, máximo y mínimo del límite de crédito de los clientes por país
SELECT 
    pais,
    AVG(limite_credito) AS promedio_limite_credito,
    MAX(limite_credito) AS maximo_limite_credito,
    MIN(limite_credito) AS minimo_limite_credito
FROM cliente
GROUP BY pais
ORDER BY pais;

-- 21. Historial de transacciones de un cliente específico
-- Cambiar el código de cliente según lo solicitado.
SELECT 
    c.codigo_cliente,
    c.nombre_cliente,
    pa.fecha_pago,
    pa.total,
    pa.forma_pago,
    pa.id_transaccion
FROM cliente c
INNER JOIN pago pa 
    ON c.codigo_cliente = pa.codigo_cliente
WHERE c.codigo_cliente = 1
ORDER BY pa.fecha_pago;

-- 22. Empleados sin jefe directo asignado
SELECT 
    codigo_empleado,
    nombre,
    apellido1,
    apellido2,
    puesto
FROM empleado
WHERE codigo_jefe IS NULL
ORDER BY codigo_empleado;

-- 23. Productos cuyo precio supera el promedio de su categoría o gama
SELECT 
    p.codigo_producto,
    p.nombre,
    p.gama,
    p.precio_venta
FROM producto p
WHERE p.precio_venta > (
    SELECT AVG(p2.precio_venta)
    FROM producto p2
    WHERE p2.gama = p.gama
)
ORDER BY p.gama, p.precio_venta DESC;

-- 24. Promedio de días de entrega por estado
SELECT 
    estado,
    AVG(DATEDIFF(fecha_entrega, fecha_pedido)) AS promedio_dias_entrega
FROM pedido
WHERE fecha_entrega IS NOT NULL
GROUP BY estado
ORDER BY promedio_dias_entrega DESC;

-- 25. Clientes por país con más de un pedido
SELECT 
    pais,
    COUNT(*) AS clientes_con_mas_de_un_pedido
FROM (
    SELECT 
        c.codigo_cliente,
        c.nombre_cliente,
        c.pais,
        COUNT(p.codigo_pedido) AS total_pedidos
    FROM cliente c
    INNER JOIN pedido p 
        ON c.codigo_cliente = p.codigo_cliente
    GROUP BY c.codigo_cliente, c.nombre_cliente, c.pais
    HAVING COUNT(p.codigo_pedido) > 1
) AS clientes_filtrados
GROUP BY pais
ORDER BY clientes_con_mas_de_un_pedido DESC;
