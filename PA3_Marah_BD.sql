-- =============================================================
-- BASE DE DATOS: MARAH
-- Motor: MySQL 8.0 o superior
-- Ejecutar desde cero en MySQL Workbench.
-- IMPORTANTE: elimina y vuelve a crear marah_db si ya existe.
-- =============================================================

DROP DATABASE IF EXISTS `marah_db`;
CREATE DATABASE `marah_db`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE `marah_db`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================
-- 1. CREACIÓN DE TABLAS
-- Se crean primero las tablas principales y luego las dependientes.
-- =============================================================
-- Tabla: categorias
CREATE TABLE `categorias` (
  `id_categoria` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `uq_categorias_nombre` (`nombre`),
  CONSTRAINT `chk_categorias_activo` CHECK ((`activo` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla: clientes
CREATE TABLE `clientes` (
  `id_cliente` int NOT NULL AUTO_INCREMENT,
  `nombres` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellidos` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `direccion` varchar(180) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_cliente`),
  UNIQUE KEY `uq_clientes_telefono` (`telefono`),
  UNIQUE KEY `uq_clientes_correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla: contactos
CREATE TABLE `contactos` (
  `id_contacto` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `asunto` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mensaje` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_envio` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` enum('Nuevo','En revision','Atendido') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Nuevo',
  PRIMARY KEY (`id_contacto`),
  KEY `idx_contactos_fecha` (`fecha_envio`),
  KEY `idx_contactos_estado` (`estado`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla: productos
CREATE TABLE `productos` (
  `id_producto` int NOT NULL AUTO_INCREMENT,
  `id_categoria` int NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `presentacion` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `stock` int NOT NULL DEFAULT '0',
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `imagen` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT 'img/kefir-1litro.png',
  PRIMARY KEY (`id_producto`),
  KEY `idx_productos_categoria` (`id_categoria`),
  KEY `idx_productos_nombre` (`nombre`),
  CONSTRAINT `fk_productos_categorias` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_productos_activo` CHECK ((`activo` in (0,1))),
  CONSTRAINT `chk_productos_precio` CHECK ((`precio` > 0)),
  CONSTRAINT `chk_productos_stock` CHECK ((`stock` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla: pedidos
CREATE TABLE `pedidos` (
  `id_pedido` int NOT NULL AUTO_INCREMENT,
  `id_cliente` int NOT NULL,
  `fecha_pedido` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `direccion_entrega` varchar(180) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('Pendiente','Confirmado','Preparando','Enviado','Entregado','Cancelado') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pendiente',
  `total` decimal(10,2) NOT NULL DEFAULT '0.00',
  `observaciones` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_pedido`),
  KEY `idx_pedidos_cliente` (`id_cliente`),
  KEY `idx_pedidos_fecha` (`fecha_pedido`),
  CONSTRAINT `fk_pedidos_clientes` FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_pedidos_total` CHECK ((`total` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla: detalle_pedido
CREATE TABLE `detalle_pedido` (
  `id_detalle` int NOT NULL AUTO_INCREMENT,
  `id_pedido` int NOT NULL,
  `id_producto` int NOT NULL,
  `cantidad` int NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_detalle`),
  UNIQUE KEY `uq_detalle_pedido_producto` (`id_pedido`,`id_producto`),
  KEY `idx_detalle_producto` (`id_producto`),
  CONSTRAINT `fk_detalle_pedidos` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_detalle_productos` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_detalle_cantidad` CHECK ((`cantidad` > 0)),
  CONSTRAINT `chk_detalle_precio` CHECK ((`precio_unitario` > 0)),
  CONSTRAINT `chk_detalle_subtotal` CHECK ((`subtotal` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla: usuarios
CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 2. INSERCIÓN DE DATOS DE PRUEBA
-- El orden respeta las relaciones entre claves foráneas.
-- =============================================================
-- Datos: categorias
INSERT INTO `categorias` VALUES (1,'Bebidas','Kefir de leche listo para consumir.',1),(2,'Sabores','Kefir de leche con diferentes sabores.',1),(3,'Cultivo','Granos de kefir para preparar en casa.',1);

-- Datos: clientes
INSERT INTO `clientes` VALUES (1,'Lucia','Ramirez Soto','999111222','lucia.ramirez@email.com','Miraflores, Lima','2026-12-09 19:43:01'),(2,'Carlos','Mendoza Ruiz','999222333','carlos.mendoza@email.com','Surco, Lima','2026-12-09 19:43:01'),(3,'Valeria','Torres Diaz','999333444','valeria.torres@email.com','San Borja, Lima','2026-12-09 19:43:01'),(4,'Jorge','Paredes Leon','999444555','jorge.paredes@email.com','San Miguel, Lima','2026-12-09 19:43:01');

-- Datos: contactos
INSERT INTO `contactos` VALUES (1,'Ana Flores','ana.flores@email.com','988111222','Consulta sobre el kefir','Deseo conocer los beneficios y la conservacion del producto.','2026-12-09 19:43:01','Nuevo'),(2,'Pedro Salas','pedro.salas@email.com','988222333','Disponibilidad','Quisiera saber si tienen granos de kefir disponibles.','2026-12-09 19:43:01','Atendido');

-- Datos: productos
INSERT INTO `productos` VALUES (1,1,'Kéfir natural','Kéfir de leche de sabor natural.','500 ml',15.00,12,1,'2026-12-09 19:43:01','img/productos/kefir-natural.png'),(2,1,'Kéfir natural familiar','Presentacion familiar de kéfir natural.','1 litro',28.00,9,1,'2026-12-09 19:43:01','img/productos/kefir-natural.png'),(3,2,'Kéfir de fresa','Kéfir de leche con sabor a fresa.','500 ml',20.00,8,1,'2026-12-09 19:43:01','img/productos/kefir-fresa.png'),(4,2,'Kéfir de arandanos','Kéfir de leche con sabor a arandanos.','500 ml',22.00,7,1,'2026-12-09 19:43:01','img/productos/kefir-arandanos.png'),(5,3,'Granos de kéfir','Granos de cultivo para preparar kéfir en casa.','20 gramos',18.00,15,1,'2026-12-09 19:43:01','img/kefir-1litro.png'),(6,2,'Kéfir de mango','Kéfir de leche con sabor a mango','500 ml',23.00,5,1,'2026-12-09 21:42:16','img/productos/kefir-mango.png'),(7,2,'Kéfir de maracuyá','Kéfir de leche sabor a maracuyá','500 ml',26.00,10,1,'2026-12-09 21:54:34','img/productos/kefir-maracuya.png'),(8,2,'Kéfir de sandía','Kéfir de leche sabor sandía','500 ml',26.00,10,1,'2026-12-09 21:55:39','img/productos/kefir-sandia.png');

-- Datos: pedidos
INSERT INTO `pedidos` VALUES (1,1,'2026-10-20 10:30:00','Miraflores, Lima','Entregado',50.00,'Entrega realizada correctamente.'),(2,2,'2026-10-21 15:00:00','Surco, Lima','Preparando',28.00,'Coordinar horario de entrega.'),(3,3,'2026-12-09 19:43:02','San Borja, Lima','Pendiente',28.00,'Pedido registrado mediante el procedimiento almacenado.');

-- Datos: detalle_pedido
INSERT INTO `detalle_pedido` VALUES (1,1,1,2,15.00,30.00),(2,1,3,1,20.00,20.00),(3,2,2,1,28.00,28.00),(4,3,2,1,28.00,28.00);

-- La tabla usuarios queda vacía intencionalmente.
-- Registra un usuario utilizando una contraseña generada con password_hash() en PHP.

-- =============================================================
-- 3. PROCEDIMIENTOS ALMACENADOS
-- Se omite DEFINER para evitar depender del usuario root@localhost.
-- =============================================================

DROP PROCEDURE IF EXISTS `sp_registrar_pedido`;
DELIMITER $$
CREATE PROCEDURE `sp_registrar_pedido`(
    IN p_id_cliente INT,
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_direccion_entrega VARCHAR(180),
    IN p_observaciones VARCHAR(255),
    OUT p_id_pedido INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_subtotal DECIMAL(10,2);
    DECLARE v_existe_cliente INT DEFAULT 0;
    DECLARE v_existe_producto INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cantidad debe ser mayor que cero.';
    END IF;

    SELECT COUNT(*) INTO v_existe_cliente
    FROM clientes
    WHERE id_cliente = p_id_cliente;

    IF v_existe_cliente = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El cliente indicado no existe.';
    END IF;

    SELECT COUNT(*) INTO v_existe_producto
    FROM productos
    WHERE id_producto = p_id_producto
      AND activo = 1;

    IF v_existe_producto = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El producto no existe o esta inactivo.';
    END IF;

    SELECT stock, precio
    INTO v_stock, v_precio
    FROM productos
    WHERE id_producto = p_id_producto
      AND activo = 1
    FOR UPDATE;

    IF v_stock < p_cantidad THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock insuficiente para completar el pedido.';
    END IF;

    SET v_subtotal = v_precio * p_cantidad;

    INSERT INTO pedidos
        (id_cliente, direccion_entrega, estado, total, observaciones)
    VALUES
        (p_id_cliente, p_direccion_entrega, 'Pendiente', v_subtotal, p_observaciones);

    SET p_id_pedido = LAST_INSERT_ID();

    INSERT INTO detalle_pedido
        (id_pedido, id_producto, cantidad, precio_unitario, subtotal)
    VALUES
        (p_id_pedido, p_id_producto, p_cantidad, v_precio, v_subtotal);

    UPDATE productos
    SET stock = stock - p_cantidad
    WHERE id_producto = p_id_producto;

    COMMIT;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_validar_usuario`;
DELIMITER $$
CREATE PROCEDURE `sp_validar_usuario`(
    IN p_correo VARCHAR(100)
)
BEGIN
    SELECT id_usuario, nombre, correo, password
    FROM usuarios
    WHERE correo = p_correo
      AND estado = TRUE;
END$$
DELIMITER ;

-- =============================================================
-- 4. CONSULTAS DE VERIFICACIÓN
-- Ejecutarlas después de completar la importación.
-- =============================================================

SELECT * FROM categorias;
SELECT * FROM productos;
SELECT * FROM clientes;
SELECT * FROM pedidos;
SELECT * FROM detalle_pedido;
SELECT * FROM contactos;
SELECT * FROM usuarios;

-- Consulta JOIN: pedidos, clientes, detalle y productos.
SELECT
    pe.id_pedido,
    CONCAT(cl.nombres, ' ', cl.apellidos) AS cliente,
    pe.fecha_pedido,
    pe.estado,
    pr.nombre AS producto,
    dp.cantidad,
    dp.precio_unitario,
    dp.subtotal,
    pe.total
FROM pedidos pe
INNER JOIN clientes cl ON pe.id_cliente = cl.id_cliente
INNER JOIN detalle_pedido dp ON pe.id_pedido = dp.id_pedido
INNER JOIN productos pr ON dp.id_producto = pr.id_producto
ORDER BY pe.id_pedido;

-- =============================================================
-- FIN DEL SCRIPT MARAH
-- =============================================================
