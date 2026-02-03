-- 1. CREAR Y USAR BASE DE DATOS "piggy_wallet"
-- Requerimientos

-- 1.4
SHOW DATABASES

USE piggy_wallet;

-- 2. CREAR TABLA "Usuario"

CREATE TABLE IF NOT EXISTS Usuario (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL UNIQUE,
    contraseña VARCHAR(255) NOT NULL,
    saldo DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. CREAR TABLA "Transaccion"

CREATE TABLE IF NOT EXISTS Transaccion (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    sender_user_id INT NOT NULL,
    receiver_user_id INT NOT NULL,
    valor DECIMAL(10, 2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_user_id) REFERENCES Usuario(user_id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_user_id) REFERENCES Usuario(user_id) ON DELETE CASCADE,
    CHECK (valor > 0),
    CHECK (sender_user_id != receiver_user_id)
);

-- 4. CREAR TABLA "Moneda"

CREATE TABLE IF NOT EXISTS Moneda (
    currency_id INT PRIMARY KEY AUTO_INCREMENT,
    currency_name VARCHAR(50) NOT NULL,
    currency_symbol VARCHAR(5) NOT NULL
);

-- 1.5

SHOW TABLES

DESCRIBE Moneda

-- 5. INSERTAR DATOS EN LA TABLA "Usuario"

INSERT INTO Usuario (nombre, correo_electronico, contraseña, saldo) VALUES
('Ana Pérez', 'ana.perez@email.com', 'hash123', 50000.00),
('Luis Gómez', 'luis.gomez@email.com', 'hash234', 32000.50),
('María Soto', 'maria.soto@email.com', 'hash345', 150000.00),
('Carlos Díaz', 'carlos.diaz@email.com', 'hash456', 8000.75),
('Fernanda Ruiz', 'fernanda.ruiz@email.com', 'hash567', 42000.00),
('Jorge Muñoz', 'jorge.munoz@email.com', 'hash678', 120000.00),
('Camila Torres', 'camila.torres@email.com', 'hash789', 67000.30),
('Pedro Rojas', 'pedro.rojas@email.com', 'hash890', 5400.00),
('Valentina Morales', 'valentina.morales@email.com', 'hash901', 98000.90),
('Diego Castillo', 'diego.castillo@email.com', 'hash012', 25000.00);

-- 6. INSERTAR DATOS EN LA TABLA "Transaccion"

INSERT INTO Transaccion (sender_user_id, receiver_user_id, valor) VALUES
(1, 2, 5000.00),
(3, 1, 12000.50),
(2, 4, 3000.00),
(5, 6, 20000.00),
(7, 3, 7500.75),
(4, 8, 1500.00),
(9, 10, 9500.00),
(6, 1, 18000.25),
(8, 5, 2200.00),
(10, 7, 6400.60);

-- 7. INSERTAR DATOS EN LA TABLA "Moneda"

INSERT INTO Moneda (currency_name, currency_symbol) VALUES
('Peso Chileno', 'CLP'),
('Dólar Estadounidense', 'USD'),
('Euro', 'EUR'),
('Libra Esterlina', 'GBP'),
('Yen Japonés', 'JPY'),
('Peso Argentino', 'ARS'),
('Real Brasileño', 'BRL'),
('Peso Mexicano', 'MXN'),
('Dólar Canadiense', 'CAD'),
('Franco Suizo', 'CHF');

-- Para poder obtener la moneda elegida por un usuario especifico debo primero conectar la tabla "Moneda"

-- 8. Agregar columna currency_id a "Transaccion"

ALTER TABLE Transaccion
ADD currency_id INT NOT NULL;

-- 9. Asignar valor moneda a las transacciones ya creadas.

UPDATE Transaccion SET currency_id = 1 WHERE transaction_id IN (1,2,3);
UPDATE Transaccion SET currency_id = 2 WHERE transaction_id IN (4,5);
UPDATE Transaccion SET currency_id = 3 WHERE transaction_id IN (6,7);
UPDATE Transaccion SET currency_id = 4 WHERE transaction_id IN (8,9,10);

-- 10. Crear FK hacia "Moneda"

ALTER TABLE Transaccion
ADD CONSTRAINT fk_transaccion_moneda
FOREIGN KEY (currency_id)
REFERENCES Moneda(currency_id);

-- 11. Consulta para obtener el nombre de la moneda elegida por un usuario especifico "user_id = 1"

SELECT DISTINCT m.currency_name
FROM Transaccion t
JOIN Moneda m ON t.currency_id = m.currency_id
WHERE t.sender_user_id = 1
OR t.receiver_user_id = 1;

-- 12. Consulta para obtener el nombre de la moneda elegida por un usuario especifico "user_id = 2"

SELECT DISTINCT m.currency_name
FROM Transaccion t
JOIN Moneda m ON t.currency_id = m.currency_id
WHERE t.sender_user_id = 2
   OR t.receiver_user_id = 2;

-- 13. Consulta para obtener todas las transacciones registradas

SELECT * FROM transaccion;

-- 14. Consulta para obtener todas las transacciones hechas por un usuario específico "user_id = 3"

SELECT * FROM transaccion
WHERE sender_user_id = 3

-- 15. Sentencia DML para modificar el campo correo electrónico de un usuario específico

UPDATE Usuario
SET correo_electronico = 'p.rojas@email.com'
WHERE user_id = 8;

SELECT * FROM usuario
WHERE user_id = 8

-- 16. Sentencia para eliminar datos de una transacción

DELETE FROM transaccion
WHERE transaction_id = 10

-- NO DATA

SELECT * FROM transaccion
WHERE transaction_id = 10

-- 17. Lección 2:
--a. Ejecutar consultas SELECT básicas sobre la tabla usuario.
--b. Implementar filtros dinámicos con WHERE y operadores lógicos.

SELECT
    user_id,
    nombre,
    fecha_nacimiento
FROM Usuario 
WHERE saldo < 10000;

--c. Unir las tablas "Transaccion" y "Usuario" mediante INNER JOIN

SELECT 
    t.transaction_id,
    u.nombre,
    t.valor,
    t.transaction_date
FROM Transaccion t
INNER JOIN Usuario u
    ON t.sender_user_id = u.user_id;

-- 18. Obtener el total de transacciones hechas por usuario

SELECT 
    u.user_id,
    u.nombre,
    COUNT(t.transaction_id) AS total_transacciones
FROM Usuario u
INNER JOIN Transaccion t
    ON u.user_id = t.sender_user_id
GROUP BY u.user_id, u.nombre;

-- 19. Obtener el total de transacciones recibidas por usuario

SELECT 
    u.user_id,
    u.nombre,
    COUNT(t.transaction_id) AS total_transacciones
FROM Usuario u
INNER JOIN Transaccion t
    ON u.user_id = t.receiver_user_id
GROUP BY u.user_id, u.nombre;

-- 20. Vista top 5 usuarios con mayor saldo

CREATE VIEW vista_top5_usuarios_mayor_saldo AS
SELECT
    user_id,
    nombre,
    saldo
FROM Usuario
ORDER BY saldo DESC
LIMIT 5;

SELECT * FROM vista_top5_usuarios_mayor_saldo;

-- 21. INSERT, UPDATE Y DELETE

DESCRIBE Transaccion

SELECT * FROM Transaccion

INSERT INTO Transaccion (
    sender_user_id,
    receiver_user_id,
    valor,
    currency_id
    ) 
    VALUES(5,1,600000,1)

-- Actualiza la última transacción

UPDATE Transaccion
SET receiver_user_id = 2
ORDER BY transaction_id DESC
LIMIT 1;

-- Elimina la última transacción

DELETE FROM transaccion
ORDER BY transaction_id DESC
LIMIT 1;

-- 22. Actualiza el saldo de usuario despues de una transacción

START TRANSACTION;

UPDATE Usuario
SET saldo = saldo - 5000
WHERE user_id = 1;

UPDATE Usuario
SET saldo = saldo + 5000
WHERE user_id = 2;

COMMIT;

-- Actualiza saldo para user_id 1

UPDATE Usuario
SET saldo = 4500
WHERE user_id = 1;

-- 23. Transacción con START TRANSACTION Y ROLLBACK
START TRANSACTION;

-- ROLLBACK por saldo insuficiente
UPDATE Usuario
SET saldo = saldo - 5000
WHERE user_id = 1
  AND saldo >= 5000;

ROLLBACK;

-- 24. Transacción con START TRANSACTION Y COMMIT (user_id 3 a user_id 4)

START TRANSACTION;

UPDATE Usuario
SET saldo = saldo - 5000
WHERE user_id = 3
  AND saldo >= 5000;

-- Suma el valor a usuario de destino
UPDATE Usuario
SET saldo = saldo + 5000
WHERE user_id = 4;

-- Insertar la transacción SOLO si fue válida
INSERT INTO Transaccion (
    sender_user_id,
    receiver_user_id,
    valor,
    currency_id
)
SELECT 3, 4, 5000, 1
FROM Usuario
WHERE user_id = 3
  AND saldo >= 0;

COMMIT;

-- 25. Error simulado de integridad referencial

START TRANSACTION;

UPDATE Usuario
SET saldo = saldo - 5000
WHERE user_id = 1
  AND saldo >= 5000;

INSERT INTO Transaccion (
    sender_user_id,
    receiver_user_id,
    valor,
    currency_id
)
VALUES (1,999,5000,1);

COMMIT;

--

ROLLBACK;


-------- lock wait solver --------

SHOW PROCESSLIST;
SELECT CONCAT('KILL ',id,';') FROM information_schema.PROCESSLIST WHERE User='root';

-- 26. Como la tabla Usuario se creo con el atributo "fecha_creacion", se agregará otro atributo de "fecha_nacimiento"

ALTER TABLE Usuario
ADD fecha_nacimiento DATE NOT NULL DEFAULT '2026-03-02';

SHOW CREATE TABLE Usuario;
SHOw CREATE TABLE Moneda;
SHOW CREATE TABLE Transaccion;

DESCRIBE Usuario;
DESCRIBE Moneda;
DESCRIBE Transaccion;