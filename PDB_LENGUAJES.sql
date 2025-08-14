/* 
PROYECTO CURSO LENGUAJES BASES DE DATOS G3

INTEGRANTES:
AXEL ARLEY ANDIA
JIMENA TORRES CASTILLO
SEBASTIAN FLORES ROJAS
ROBERTO MURILLO ZUNNIGA

*/

--SHOW CON_NAME

-- TABLA ESTADO

CREATE TABLE Estado (
    id_estado NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    estado NUMBER(*,0),
    CONSTRAINT estado_chk CHECK (estado IN (0,1))
);

-- TABLA TIPO_ESTADO

CREATE TABLE Tipo_Estado (
    id_tipo_estado NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    estado VARCHAR2(50 BYTE),
    id_estado NUMBER,
    CONSTRAINT tipo_estado_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado)
);
SELECT * FROM Tipo_Estado
-- TABLA GESTION_ESTADOS

CREATE TABLE Gestion_Estados (
    id_estado_interno NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    estado VARCHAR2(50),
    id_tipo_estado NUMBER,
    id_estado NUMBER,
    CONSTRAINT gestion_estados_tipo_estado_FK FOREIGN KEY (id_tipo_estado) REFERENCES Tipo_Estado(id_tipo_estado),
    CONSTRAINT gestion_estados_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado)
);

-- TABLA DEPARTAMENTO

CREATE TABLE Departamento (
    id_departamento NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    departamento VARCHAR2(50 BYTE),
    cant_empleados NUMBER(5,0),
    id_estado NUMBER,
    CONSTRAINT departamento_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado)
);

-- TABLA ROL

CREATE TABLE Rol (
    id_rol NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rol VARCHAR2(50 BYTE),
    id_estado NUMBER,
    CONSTRAINT rol_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado)
);

-- TABLA EMPLEADO

CREATE TABLE Empleado (
    id_empleado NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(50 BYTE),
    apellido VARCHAR2(50 BYTE),
    telefono VARCHAR2(8 BYTE),
    correo VARCHAR2(80 BYTE),
    salario NUMBER(10,2),
    id_rol NUMBER,
    id_departamento NUMBER,
    id_estado NUMBER,
    CONSTRAINT empleado_rol_FK FOREIGN KEY (id_rol) REFERENCES Rol(id_rol),
    CONSTRAINT empleado_departamento_FK FOREIGN KEY (id_departamento) REFERENCES Departamento(id_departamento),
    CONSTRAINT empleado_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT empleado_tel_chk CHECK (REGEXP_LIKE(telefono,'^\d{8}$')),
    CONSTRAINT empleado_correo_uq UNIQUE (correo)
);

-- TABLA CLIENTE

CREATE TABLE Cliente (
    id_cliente NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(50 BYTE),
    apellido VARCHAR2(50 BYTE),
    telefono VARCHAR2(8 BYTE),
    correo VARCHAR2(80 BYTE),
    id_estado NUMBER,
    CONSTRAINT cliente_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT cliente_tel_chk CHECK (REGEXP_LIKE(telefono,'^\d{8}$')),
    CONSTRAINT cliente_correo_uq UNIQUE (correo)
);

-- TABLA RESERVACION

CREATE TABLE Reservacion (
    id_reservacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fecha_ingreso TIMESTAMP,
    fecha_salida TIMESTAMP,
    fecha_reserva DATE,
    id_estado_interno NUMBER,
    id_cliente NUMBER,
    id_empleado NUMBER,
    id_estado NUMBER,
    CONSTRAINT reservacion_estado_interno_FK FOREIGN KEY (id_estado_interno) REFERENCES Gestion_Estados(id_estado_interno),
    CONSTRAINT reservacion_cliente_FK FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    CONSTRAINT reservacion_empleado_FK FOREIGN KEY (id_empleado) REFERENCES Empleado(id_empleado),
    CONSTRAINT reservacion_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT reservacion_UK UNIQUE (fecha_ingreso, fecha_salida, id_cliente),
    CONSTRAINT reservacion_fechas_chk CHECK (fecha_salida > fecha_ingreso)
);

-- TABLA TIPO_HABITACION

CREATE TABLE Tipo_Habitacion (
    id_tipo_habitacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tipo VARCHAR2(100 BYTE),
    capacidad NUMBER(2,0),
    stock NUMBER(3,0),
    id_estado NUMBER,
    CONSTRAINT tipo_habitacion_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT tipo_hab_cap_chk CHECK (capacidad > 0),
    CONSTRAINT tipo_hab_stock_chk CHECK (stock >= 0)
);

-- TABLA HABITACION
-- mejora: agregamos imagen_url
CREATE TABLE Habitacion (
    id_habitacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(100 BYTE),
    descripcion VARCHAR2(200 BYTE),
    precio NUMBER(12,2),
    id_tipo_habitacion NUMBER,
    id_estado_interno NUMBER,
    id_estado NUMBER,
    imagen_url VARCHAR2(500),
    CONSTRAINT habitacion_tipo_habitacion_FK FOREIGN KEY (id_tipo_habitacion) REFERENCES Tipo_Habitacion(id_tipo_habitacion),
    CONSTRAINT habitacion_estado_interno_FK FOREIGN KEY (id_estado_interno) REFERENCES Gestion_Estados(id_estado_interno),
    CONSTRAINT habitacion_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT habitacion_precio_chk CHECK (precio >= 0)
);

-- TABLA HABITACION_RESERVACION

CREATE TABLE Habitacion_Reservacion (
    id_habitacion NUMBER,
    id_reservacion NUMBER,
    CONSTRAINT habitacion_reservacion_PK PRIMARY KEY (id_habitacion, id_reservacion),
    CONSTRAINT habitacion_reservacion_habitacion_FK FOREIGN KEY (id_habitacion) REFERENCES Habitacion(id_habitacion),
    CONSTRAINT habitacion_reservacion_reservacion_FK FOREIGN KEY (id_reservacion) REFERENCES Reservacion(id_reservacion)
);

-- TABLA CATEGORIA_EXTRA

CREATE TABLE Categoria_Extra (
    id_categoria NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(50 BYTE),
    descripcion VARCHAR2(100 BYTE),
    id_estado NUMBER,
    CONSTRAINT categoria_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado)
);

-- TABLA EXTRA

CREATE TABLE Extra (
    id_extra NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    descripcion VARCHAR2(100 BYTE),
    precio NUMBER(12,2),
    stock NUMBER(3,0),
    id_categoria NUMBER,
    id_estado_interno NUMBER,
    id_estado NUMBER,
    CONSTRAINT extra_categoria_FK FOREIGN KEY (id_categoria) REFERENCES Categoria_Extra(id_categoria),
    CONSTRAINT extra_estado_interno_FK FOREIGN KEY (id_estado_interno) REFERENCES Gestion_Estados(id_estado_interno),
    CONSTRAINT extra_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT extra_precio_chk CHECK (precio >= 0),
    CONSTRAINT extra_stock_chk CHECK (stock >= 0)
);

-- TABLA EXTRA_HABITACION

CREATE TABLE Extra_Habitacion (
    id_extra_habitacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_habitacion NUMBER,
    id_extra NUMBER,
    cantidad NUMBER(3,0),
    CONSTRAINT extra_habitacion_habitacion_FK FOREIGN KEY (id_habitacion) REFERENCES Habitacion(id_habitacion),
    CONSTRAINT extra_habitacion_extra_FK FOREIGN KEY (id_extra) REFERENCES Extra(id_extra),
    CONSTRAINT extra_hab_cant_chk CHECK (cantidad >= 0)
);

-- TABLA DETALLE_FACTURA

CREATE TABLE Detalle_Factura (
    id_detalle_factura NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cantidad NUMBER(3,0),
    impuesto NUMBER(12,2), -- mejora: subir precision
    subtotal NUMBER(12,2),
    id_reservacion NUMBER,
    id_extra NUMBER,
    id_estado_interno NUMBER,
    id_estado NUMBER,
    CONSTRAINT detalle_factura_reservacion_FK FOREIGN KEY (id_reservacion) REFERENCES Reservacion(id_reservacion),
    CONSTRAINT detalle_factura_extra_FK FOREIGN KEY (id_extra) REFERENCES Extra(id_extra),
    CONSTRAINT detalle_factura_estado_interno_FK FOREIGN KEY (id_estado_interno) REFERENCES Gestion_Estados(id_estado_interno),
    CONSTRAINT detalle_factura_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado)
);

 --DETALLE FACTURA
CREATE OR REPLACE PROCEDURE detalle_factura_por_reservacion (
    p_id_reservacion    IN NUMBER,
    p_id_estado_interno IN NUMBER,
    p_id_estado         IN NUMBER
) AS
  v_dummy NUMBER;
BEGIN
  -- si no existe salir
  BEGIN
    SELECT 1 INTO v_dummy
      FROM Reservacion
     WHERE id_reservacion = p_id_reservacion
       AND id_estado_interno = 4
       FETCH FIRST 1 ROWS ONLY;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN;
  END;

  --limpiar líneas previas para evitar duplicados
  DELETE FROM Detalle_Factura WHERE id_reservacion = p_id_reservacion;

  FOR r IN (
    SELECT 
      eh.id_extra,
      SUM(eh.cantidad) AS total_cantidad,
      e.precio,
      SUM(eh.cantidad * e.precio) AS subtotal,
      ROUND(SUM(eh.cantidad * e.precio) * 0.13, 2) AS impuesto
    FROM habitacion_reservacion hr
    JOIN extra_habitacion eh ON hr.id_habitacion = eh.id_habitacion
    JOIN extra e ON e.id_extra = eh.id_extra
    WHERE hr.id_reservacion = p_id_reservacion
    GROUP BY eh.id_extra, e.precio
  )
  LOOP
    INSERT INTO Detalle_Factura (
      cantidad, impuesto, subtotal, id_reservacion, id_extra, id_estado_interno, id_estado
    ) VALUES (
      r.total_cantidad, r.impuesto, r.subtotal, p_id_reservacion, r.id_extra, p_id_estado_interno, p_id_estado
    );
  END LOOP;

  COMMIT;
END;
/

-- TABLA FACTURA
CREATE TABLE Factura (
    id_factura NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    total_impuesto NUMBER(38,2),
    total NUMBER(12,2),
    fecha TIMESTAMP,
    id_reservacion NUMBER,
    id_estado_interno NUMBER,
    id_estado NUMBER,
    CONSTRAINT factura_reservacion_FK FOREIGN KEY (id_reservacion) REFERENCES Reservacion(id_reservacion),
    CONSTRAINT factura_estado_interno_FK FOREIGN KEY (id_estado_interno) REFERENCES Gestion_Estados(id_estado_interno),
    CONSTRAINT factura_estado_FK FOREIGN KEY (id_estado) REFERENCES Estado(id_estado),
    CONSTRAINT factura_reservacion_UK UNIQUE (id_reservacion)
);


CREATE OR REPLACE PROCEDURE factura_por_reservacion (
  p_id_reservacion    IN NUMBER,
  p_id_estado_interno IN NUMBER,
  p_id_estado         IN NUMBER
) AS
  v_total          NUMBER(12,2);
  v_total_impuesto NUMBER(12,2);
  v_count          NUMBER;
BEGIN
  --validar que la reserva esté en estado interno = 4 confirmada
  SELECT COUNT(*)
    INTO v_count
    FROM Reservacion
   WHERE id_reservacion = p_id_reservacion
     AND id_estado_interno = 4;

  IF v_count = 0 THEN
    RETURN;
  END IF;

  -- Totales desde detalle
  SELECT NVL(SUM(subtotal), 0), NVL(SUM(impuesto), 0)
    INTO v_total, v_total_impuesto
    FROM Detalle_Factura
   WHERE id_reservacion = p_id_reservacion;

  -- upsert con MERGE llave unica = id_reservacion
  MERGE INTO Factura f
  USING (SELECT p_id_reservacion AS id_reservacion FROM dual) s
     ON (f.id_reservacion = s.id_reservacion)
  WHEN MATCHED THEN
    UPDATE SET
      f.total_impuesto    = v_total_impuesto,
      f.total             = v_total + v_total_impuesto,
      f.fecha             = SYSTIMESTAMP,
      f.id_estado_interno = p_id_estado_interno,
      f.id_estado         = p_id_estado
  WHEN NOT MATCHED THEN
    INSERT (total_impuesto, total, fecha, id_reservacion, id_estado_interno, id_estado)
    VALUES (v_total_impuesto, v_total + v_total_impuesto, SYSTIMESTAMP,
            p_id_reservacion, p_id_estado_interno, p_id_estado);

  COMMIT;
END;
/

--INSERTS

--ESTADO
INSERT INTO Estado (estado) VALUES (1);-- activo
INSERT INTO Estado (estado) VALUES (0);-- inactivo

SELECT * FROM Estado


-- TIPO ESTADO
INSERT INTO Tipo_Estado (estado, id_estado) VALUES ('Estado Factura', 1);
INSERT INTO Tipo_Estado (estado, id_estado) VALUES ('Estado Reservación', 1);
INSERT INTO Tipo_Estado (estado, id_estado) VALUES ('Estado Inventario', 1);

--SELECT * FROM Tipo_Estado

--GESTION DE ESTADOS
INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado) VALUES ('Confirmada', 1, 1);
INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado) VALUES ('Pendiente', 1, 1);
INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado) VALUES ('Cancelada', 1, 1);

INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado) VALUES ('Confirmada', 2, 1);
INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado) VALUES ('Cancelada', 2, 1);

INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado)VALUES ('Disponible', 3, 1);
INSERT INTO Gestion_Estados (estado, id_tipo_estado, id_estado)VALUES ('Agotado', 3, 1);

SELECT * FROM Gestion_Estados;

--DEPARTAMENTO
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Recepción', 8, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Limpieza', 15, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Mantenimiento', 6, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Cocina', 12, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Restaurante', 10, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Administración', 5, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Eventos y Banquetes', 7, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Seguridad', 4, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Servicio al Cliente', 6, 1);
INSERT INTO Departamento (departamento, cant_empleados, id_estado) VALUES ('Spa y Bienestar', 3, 1);

--SELECT * FROM Departamento;

--ROL
INSERT INTO Rol (rol, id_estado) VALUES ('Gerente General', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Recepcionista', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Camarero', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Chef', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Técnico de Mantenimiento', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Administrador', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Guardia de Seguridad', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Masajista', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Organizador de Eventos', 1);
INSERT INTO Rol (rol, id_estado) VALUES ('Servicio al Cliente', 1);


--EMPLEADO
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Luis', 'Ramírez', '87000001', 'luis.ramirez@hotel.com', 2500.00, 1, 6, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('María', 'González', '87000002', 'maria.gonzalez@hotel.com', 1200.00, 2, 1, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Carlos', 'Vargas', '87000003', 'carlos.vargas@hotel.com', 1100.00, 2, 1, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Ana', 'Mora', '87000004', 'ana.mora@hotel.com', 1050.00, 3, 2, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Jorge', 'Pérez', '87000005', 'jorge.perez@hotel.com', 1070.00, 3, 2, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Sofía', 'Araya', '87000006', 'sofia.araya@hotel.com', 1800.00, 4, 4, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Esteban', 'Castro', '87000007', 'esteban.castro@hotel.com', 1850.00, 4, 4, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Laura', 'Ulate', '87000008', 'laura.ulate@hotel.com', 1300.00, 5, 3, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Andrés', 'Soto', '87000009', 'andres.soto@hotel.com', 1280.00, 5, 3, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Patricia', 'Hernández', '87000010', 'patricia.hernandez@hotel.com', 2000.00, 6, 6, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Fernando', 'Marín', '87000011', 'fernando.marin@hotel.com', 950.00, 7, 8, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Daniela', 'Campos', '87000012', 'daniela.campos@hotel.com', 1000.00, 7, 8, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Diego', 'Méndez', '87000013', 'diego.mendez@hotel.com', 1150.00, 8, 10, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Rebeca', 'Alpízar', '87000014', 'rebeca.alpizar@hotel.com', 1170.00, 8, 10, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Héctor', 'Jiménez', '87000015', 'hector.jimenez@hotel.com', 1400.00, 9, 7, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Fabiola', 'Vega', '87000016', 'fabiola.vega@hotel.com', 1380.00, 9, 7, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Oscar', 'Lopez', '87000017', 'oscar.lopez@hotel.com', 1250.00, 10, 9, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Valeria', 'Cruz', '87000018', 'valeria.cruz@hotel.com', 1270.00, 10, 9, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('José', 'Navarro', '87000019', 'jose.navarro@hotel.com', 1200.00, 6, 6, 1);
INSERT INTO Empleado (nombre, apellido, telefono, correo, salario, id_rol, id_departamento, id_estado) VALUES ('Camila', 'Salas', '87000020', 'camila.salas@hotel.com', 1150.00, 2, 1, 1);


--CLIENTE
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Carlos', 'Hernández', '88000001', 'carlos.hernandez@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('María', 'Jiménez', '88000002', 'maria.jimenez@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Andrés', 'Salazar', '88000003', 'andres.salazar@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Lucía', 'González', '88000004', 'lucia.gonzalez@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Daniel', 'Castillo', '88000005', 'daniel.castillo@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Paola', 'Morales', '88000006', 'paola.morales@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('José', 'Ramírez', '88000007', 'jose.ramirez@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Ana', 'Sánchez', '88000008', 'ana.sanchez@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Luis', 'Cordero', '88000009', 'luis.cordero@mail.com', 1);
INSERT INTO Cliente (nombre, apellido, telefono, correo, id_estado) VALUES ('Valeria', 'Arce', '88000010', 'valeria.arce@mail.com', 1);


--TIPO HABITACION
INSERT INTO Tipo_Habitacion (tipo, capacidad, stock, id_estado) VALUES ('Habitación Estándar', 2, 10, 1);
INSERT INTO Tipo_Habitacion (tipo, capacidad, stock, id_estado) VALUES ('Habitación Doble', 4, 5, 1);
INSERT INTO Tipo_Habitacion (tipo, capacidad, stock, id_estado) VALUES ('Suite', 2, 2, 1);



--HABITACION
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 101', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://www.cataloniahotels.com/es/blog/wp-content/uploads/2024/01/tipos-habitaciones-hotel.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 102', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://52b85234.delivery.rocketcdn.me/wp-content/uploads/2024/03/Como-decorar-una-habitacion-de-un-hotel.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 103', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTZs-ConUJUMfjEiQv16poXilbgh4Btn9OHrQ&s');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 104', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://52b85234.delivery.rocketcdn.me/wp-content/uploads/2024/03/Suite-Hotel-Fariones-Playa-Lanzarote.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 105', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRTaY5gCJnrkORFu7B2UNu3GvkvsTXZBdZyDQ&s');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 106', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://www.hotelescolsubsidio.com/media/uploads/galeriahabitaciones/torre-palmas-habitacion-penalisa-2.jpg?q=pr:sharp/rs:fill/w:740/h:525/f:jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 107', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://www.hotelmarbellamexico.com/wp-content/uploads/2024/09/habitacion-king-size-estandar-hotel-marbella-mexico-01-1.webp');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 108', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://images.mirai.com/INFOROOMS/100376355/gMTRa4gTj2qTSjgroLJ5/gMTRa4gTj2qTSjgroLJ5_large.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 109', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://www.theprincipalmadridhotel.com/content/imgsxml/galerias/panel_habitaciones/1/1766.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Estándar 110', 'Habitación estándar con cama queen', 75.00, 1, 6, 1, 'https://www.mator.es/wp-content/uploads/2020/09/limpiezahabitaciondehotel.jpg');

INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Doble 201', 'Habitación doble con dos camas individuales', 100.00, 2, 6, 1, 'https://dondedormiresdespertar.es/wp-content/uploads/2024/06/habitacion_accesible_2.webp');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Doble 202', 'Habitación doble con dos camas individuales', 100.00, 2, 6, 1, 'https://granhotelnagari.com/wp-content/uploads/2022/04/habitacionesSMS.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Doble 203', 'Habitación doble con dos camas individuales', 100.00, 2, 6, 1, 'https://hips.hearstapps.com/hmg-prod/images/10-dormitorio-hotel-la-zambra-65b8e51256009.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Doble 204', 'Habitación doble con dos camas individuales', 100.00, 2, 6, 1, 'https://images.mirai.com/INFOROOMS/100161192/q91wbQ4rYbAhygIaBu8J/q91wbQ4rYbAhygIaBu8J_large.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Doble 205', 'Habitación doble con dos camas individuales', 100.00, 2, 6, 1, 'https://www.sofitelbarucalablanca.com/wp-content/uploads/sites/19/2023/04/T3P_1220-HDR-1170x780.jpg');

INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Suite 301', 'Suite con cama king y sala de estar', 180.00, 3, 6, 1, 'https://media.revistaad.es/photos/65c21a5605ba5d3cad2a23ba/16:9/w_2560%2Cc_limit/atr.royalmansion-bedroom2-mr.jpg');
INSERT INTO Habitacion (nombre, descripcion, precio, id_tipo_habitacion, id_estado_interno, id_estado, imagen_url) VALUES ('Suite 302', 'Suite con cama king y sala de estar', 180.00, 3, 6, 1, 'https://cf.bstatic.com/xdata/images/hotel/max1024x768/588668143.jpg?k=dc852b6b40e3f6f067533f0382dc3953f5de169a55e2616c029baaa423dd2d83&o=&hp=1');



--RESERVACION
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-01 14:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-03 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-15', 'YYYY-MM-DD'), 4, 1, 1, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-02 15:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-04 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-16', 'YYYY-MM-DD'), 4, 2, 2, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-03 13:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-05 10:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-17', 'YYYY-MM-DD'), 4, 3, 3, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-04 14:30', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-06 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-18', 'YYYY-MM-DD'), 4, 4, 4, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-05 15:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-07 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-19', 'YYYY-MM-DD'), 4, 5, 5, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-06 14:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-08 12:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-20', 'YYYY-MM-DD'), 4, 6, 6, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-07 13:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-09 11:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-21', 'YYYY-MM-DD'), 4, 7, 7, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-08 15:00', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-10 10:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-22', 'YYYY-MM-DD'), 4, 8, 8, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-09 14:30', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-11 12:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-23', 'YYYY-MM-DD'), 5, 9, 9, 1);
INSERT INTO Reservacion (fecha_ingreso, fecha_salida, fecha_reserva, id_estado_interno, id_cliente, id_empleado, id_estado)VALUES (TO_TIMESTAMP('2025-08-10 13:30', 'YYYY-MM-DD HH24:MI'), TO_TIMESTAMP('2025-08-12 11:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2025-07-24', 'YYYY-MM-DD'), 5, 10, 10, 1);

--HABITACION_RESERVACION
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (1, 1);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (2, 2);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (3, 3);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (4, 4);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (5, 5);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (6, 6);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (7, 7);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (8, 8);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (9, 9);
INSERT INTO Habitacion_Reservacion (id_habitacion, id_reservacion) VALUES (10, 10);

--CATEGORIA_EXTRAS
INSERT INTO Categoria_Extra (nombre, descripcion, id_estado) VALUES ('Comidas', 'Platos fuertes y especiales del día', 1);
INSERT INTO Categoria_Extra (nombre, descripcion, id_estado) VALUES ('Snacks', 'Snacks para huéspedes', 1);
INSERT INTO Categoria_Extra (nombre, descripcion, id_estado) VALUES ('Bebidas', 'Bebidas frías y calientes', 1);

--EXTRAS
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Desayuno continental', 8.50, 20, 1, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Almuerzo ejecutivo', 12.00, 15, 1, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Cena gourmet', 18.00, 10, 1, 6, 1);

INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Galletas surtidas', 3.00, 50, 2, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Chips de papas', 2.50, 40, 2, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Mix de nueces', 4.00, 25, 2, 6, 1);

INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Agua embotellada', 1.50, 100, 3, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Refresco en lata', 2.00, 80, 3, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Café americano', 2.00, 60, 3, 6, 1);
INSERT INTO Extra (descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)VALUES ('Jugo natural', 3.50, 30, 3, 6, 1);


--EXTRA_HABITACION
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (1, 1, 2);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (1, 4, 3);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (2, 2, 1);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (2, 5, 2);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (3, 3, 1);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (3, 6, 1);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (4, 1, 1);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (5, 7, 4);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (6, 8, 3);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (7, 9, 2);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (8, 10, 2);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (9, 3, 1);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (9, 5, 2);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (10, 2, 2);
INSERT INTO Extra_Habitacion (id_habitacion, id_extra, cantidad) VALUES (10, 6, 1);

--DETALLE FACTURA
BEGIN detalle_factura_por_reservacion(1, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(2, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(3, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(4, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(5, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(6, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(7, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(8, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(9, 1, 1); END;
/
BEGIN detalle_factura_por_reservacion(10, 1, 1); END;
/

--FACTURA
BEGIN factura_por_reservacion(1, 1, 1); END;
/
BEGIN factura_por_reservacion(2, 1, 1); END;
/
BEGIN factura_por_reservacion(3, 1, 1); END;
/
BEGIN factura_por_reservacion(4, 1, 1); END;
/
BEGIN factura_por_reservacion(5, 1, 1); END;
/
BEGIN factura_por_reservacion(6, 1, 1); END;
/
BEGIN factura_por_reservacion(7, 1, 1); END;
/
BEGIN factura_por_reservacion(8, 1, 1); END;
/
BEGIN factura_por_reservacion(9, 1, 1); END;
/
BEGIN factura_por_reservacion(10, 1, 1); END;
/


--crear Vista para usar en cards

CREATE OR REPLACE VIEW vw_habitaciones_con_tipo AS
SELECT
    h.id_habitacion,
    h.nombre AS nombre_habitacion,
    h.descripcion,
    h.precio,
    t.tipo AS tipo_habitacion,
    t.capacidad,
    t.stock,
    h.imagen_url
FROM
    Habitacion h
JOIN
    Tipo_Habitacion t
ON
    h.id_tipo_habitacion = t.id_tipo_habitacion;


DESC Gestion_Estados;

--PAQUETES

--CRUDS
--CRUD TIPO_HABITACION
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_TIPO_HABITACION AS
    --Insert para tipo de habitacion
    PROCEDURE insertar_tipo_habitacion(
        p_tipo IN VARCHAR2,
        p_capacidad IN NUMBER,
        p_stock IN NUMBER,
        p_id_estado IN NUMBER);
        
    --Update para editar un tipo de habitacion
    PROCEDURE actualizar_tipo_habitacion(
        p_id_tipo_habitacion IN NUMBER,
        p_tipo IN VARCHAR2,
        p_capacidad IN NUMBER,
        p_stock IN NUMBER);
        
    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_tipo_habitacion(
    p_id_tipo_habitacion IN NUMBER,
    p_nuevo_estado IN NUMBER);

END;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_TIPO_HABITACION AS
    --Insert para tipo de habitacion
    PROCEDURE insertar_tipo_habitacion(
        p_tipo IN VARCHAR2,
        p_capacidad IN NUMBER,
        p_stock IN NUMBER,
        p_id_estado IN NUMBER)
    AS
    BEGIN
        INSERT INTO Tipo_Habitacion(tipo,capacidad,stock,id_estado)VALUES(
            p_tipo,p_capacidad,p_stock,p_id_estado);

        COMMIT;
    END;
    
    --Update para editar un tipo de habitacion
    PROCEDURE actualizar_tipo_habitacion(
        p_id_tipo_habitacion IN NUMBER,
        p_tipo IN VARCHAR2,
        p_capacidad IN NUMBER,
        p_stock IN NUMBER)
    AS
    BEGIN
        UPDATE Tipo_Habitacion
        SET
            tipo =p_tipo,
            capacidad =p_capacidad,
            stock =p_stock
        WHERE id_tipo_habitacion =p_id_tipo_habitacion;
        
        DBMS_OUTPUT.PUT_LINE('Actualización realizada');

        COMMIT;
    END;
    
    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_tipo_habitacion(
        p_id_tipo_habitacion IN NUMBER,
        p_nuevo_estado IN NUMBER) 
    AS
    BEGIN
        UPDATE Tipo_Habitacion
        SET id_estado =p_nuevo_estado
        WHERE id_tipo_habitacion =p_id_tipo_habitacion;
    
        COMMIT;
    END;

END;
/

--Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_TIPO_HABITACION.insertar_tipo_habitacion(
        p_tipo=>:txt_tipo,
        p_capacidad=>:num_capacidad,
        p_stock=>:num_stock,
        p_id_estado=>1);--cuando se inserta un tipo esta activo como predeterminado
END;
/

--Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_TIPO_HABITACION.actualizar_tipo_habitacion(
        p_id_tipo_habitacion=>:num_id_tipo_habitacion,
        p_tipo=>:txt_tipo,
        p_capacidad=>:num_capacidad,
        p_stock=>:num_stock);
END;
/

--Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_TIPO_HABITACION.eliminar_tipo_habitacion(
        p_id_tipo_habitacion=>:num_id_tipo_habitacion,
        p_nuevo_estado=>2);--el estado pasa a ser Inactivo
END;
/

SELECT * FROM Tipo_Habitacion;


--CRUD HABITACION
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_HABITACION AS
    --Insert para habitacion
    PROCEDURE insertar_habitacion(
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_id_tipo_habitacion IN NUMBER,
        p_id_estado_interno IN NUMBER,
        p_id_estado IN NUMBER);

    --Update para editar una habitacion
    PROCEDURE actualizar_habitacion(
        p_id_habitacion IN NUMBER,
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_id_tipo_habitacion IN NUMBER,
        p_id_estado_interno IN NUMBER);

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_habitacion(
        p_id_habitacion IN NUMBER,
        p_nuevo_estado IN NUMBER);
        
    --Cursor para ver las habitaciones activas
    PROCEDURE cursor_habitaciones_activas(p_cursor OUT SYS_REFCURSOR);
END;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_HABITACION AS
    --Insert para habitacion
    PROCEDURE insertar_habitacion(
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_id_tipo_habitacion IN NUMBER,
        p_id_estado_interno IN NUMBER,
        p_id_estado IN NUMBER) 
    AS
    BEGIN
        INSERT INTO Habitacion(nombre,descripcion,precio,id_tipo_habitacion,id_estado_interno,id_estado) VALUES(
            p_nombre,p_descripcion,p_precio,p_id_tipo_habitacion,p_id_estado_interno,p_id_estado);

        COMMIT;
    END;

    --Update para editar una habitacion
    PROCEDURE actualizar_habitacion(
        p_id_habitacion IN NUMBER,
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_id_tipo_habitacion IN NUMBER,
        p_id_estado_interno IN NUMBER) 
    AS
    BEGIN
        UPDATE Habitacion
        SET
            nombre =p_nombre,
            descripcion =p_descripcion,
            precio =p_precio,
            id_tipo_habitacion =p_id_tipo_habitacion,
            id_estado_interno =p_id_estado_interno
        WHERE id_habitacion =p_id_habitacion;

        COMMIT;
    END;
    
    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_habitacion(
        p_id_habitacion IN NUMBER,
        p_nuevo_estado IN NUMBER) 
    AS
    BEGIN
        UPDATE Habitacion
        SET id_estado =p_nuevo_estado
        WHERE id_habitacion =p_id_habitacion;

        COMMIT;
    END;
    
    --Cursor para ver las habitaciones activas, desarrollado
    PROCEDURE cursor_habitaciones_activas(p_cursor OUT SYS_REFCURSOR) AS
    BEGIN
        OPEN p_cursor FOR
            SELECT h.id_habitacion,h.nombre,h.descripcion,h.precio,h.id_tipo_habitacion,th.tipo AS tipo_habitacion,h.id_estado_interno,h.id_estado
            FROM Habitacion h JOIN Tipo_Habitacion th ON h.id_tipo_habitacion =th.id_tipo_habitacion WHERE h.id_estado =1;--la habitacion tiene que estar activa
    END;

END;
/

--Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_HABITACION.insertar_habitacion(
        p_nombre=>:txt_nombre,
        p_descripcion=>:txt_descripcion,
        p_precio=>:num_precio,
        p_id_tipo_habitacion=>:sel_tipo,
        p_id_estado_interno=>:sel_estado_interno,
        p_id_estado=>1);
END;
/

--Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_HABITACION.actualizar_habitacion(
        p_id_habitacion=>:num_id_habitacion,
        p_nombre=>:txt_nombre,
        p_descripcion=>:txt_descripcion,
        p_precio=>:num_precio,
        p_id_tipo_habitacion=>:sel_tipo,
        p_id_estado_interno=>:sel_estado_interno);
END;
/

--Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_HABITACION.eliminar_habitacion(
        p_id_habitacion=>:num_id_habitacion,
        p_nuevo_estado=>2);
END;
/

--Cursor (cuando se presione el boton en APEX)
DECLARE
    v_cursor SYS_REFCURSOR;
    v_id_habitacion NUMBER;
    v_nombre VARCHAR2(100);
    v_descripcion VARCHAR2(200);
    v_precio NUMBER(12,2);
    v_id_tipo_habitacion NUMBER;
    v_tipo_habitacion VARCHAR2(100);
    v_id_estado_interno NUMBER;
    v_id_estado NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Habitaciones Activas ---');

    --Se utiliza el procediemiento cursor_habitaciones_activas del paquete PKG_ACCESO_DATOS_HABITACION
    PKG_ACCESO_DATOS_HABITACION.cursor_habitaciones_activas(v_cursor);

    --Se recorre el cursor que contiene todas las filas de la tabla habitaciones
    LOOP
        FETCH v_cursor INTO v_id_habitacion,v_nombre,v_descripcion,v_precio,v_id_tipo_habitacion,v_tipo_habitacion,v_id_estado_interno,v_id_estado;
        EXIT WHEN v_cursor%NOTFOUND;--terminar si no encuentra el cursor
    
        --Output en consola para cada una de las filas
        DBMS_OUTPUT.PUT_LINE(
            'ID: ' || v_id_habitacion ||
            ' | Nombre: ' || v_nombre ||
            ' | Descripción: ' || v_descripcion ||
            ' | Precio: ' || v_precio ||
            ' | Tipo ID: ' || v_id_tipo_habitacion ||
            ' | Tipo: ' || v_tipo_habitacion ||
            ' | Estado Interno: ' || v_id_estado_interno ||
            ' | Estado: ' || v_id_estado);
    END LOOP;

    CLOSE v_cursor;--se cierra el cursor
END;
/

--CRUD CLIENTE
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_CLIENTE AS
    --Insert para cliente
    PROCEDURE insertar_cliente(
        p_nombre IN VARCHAR2,
        p_apellido IN VARCHAR2,
        p_telefono IN VARCHAR2,
        p_correo IN VARCHAR2,
        p_id_estado IN NUMBER);

    --Update para editar un cliente
    PROCEDURE actualizar_cliente(
        p_id_cliente IN NUMBER,
        p_nombre IN VARCHAR2,
        p_apellido IN VARCHAR2,
        p_telefono IN VARCHAR2,
        p_correo IN VARCHAR2);

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_cliente(
        p_id_cliente IN NUMBER,
        p_nuevo_estado IN NUMBER);
END;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_CLIENTE AS

    --Insert para cliente
    PROCEDURE insertar_cliente(
        p_nombre IN VARCHAR2,
        p_apellido IN VARCHAR2,
        p_telefono IN VARCHAR2,
        p_correo IN VARCHAR2,
        p_id_estado IN NUMBER)
    AS
    BEGIN
        INSERT INTO Cliente(nombre,apellido,telefono,correo,id_estado) VALUES(
            p_nombre,p_apellido,p_telefono,p_correo,p_id_estado);
        
        COMMIT;
    END;

    --Update para editar un cliente
    PROCEDURE actualizar_cliente(
        p_id_cliente IN NUMBER,
        p_nombre IN VARCHAR2,
        p_apellido IN VARCHAR2,
        p_telefono IN VARCHAR2,
        p_correo IN VARCHAR2)
    AS
    BEGIN
        UPDATE Cliente
        SET nombre = p_nombre,
            apellido = p_apellido,
            telefono = p_telefono,
            correo = p_correo
        WHERE id_cliente = p_id_cliente;

        COMMIT;
    END;

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_cliente(
        p_id_cliente IN NUMBER,
        p_nuevo_estado IN NUMBER)
    AS
    BEGIN
        UPDATE Cliente
        SET id_estado = p_nuevo_estado
        WHERE id_cliente = p_id_cliente;

        COMMIT;
    END;

END;
/

--Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_CLIENTE.insertar_cliente(
        p_nombre=>:txt_nombre,
        p_apellido=>:txt_apellido,
        p_telefono=>:txt_telefono,
        p_correo=>:txt_correo,
        p_id_estado=>1);
END;
/

--Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_CLIENTE.actualizar_cliente(
        p_id_cliente=>:num_id_cliente,
        p_nombre=>:txt_nombre,
        p_apellido=>:txt_apellido,
        p_telefono=>:txt_telefono,
        p_correo=>:txt_correo);
END;
/

--Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_CLIENTE.eliminar_cliente(
        p_id_cliente=>:num_id_cliente,
        p_nuevo_estado=>2);
END;
/

--CRUD DEPARTAMENTO
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_DEPARTAMENTO AS
    --Insert para departamento
    PROCEDURE insertar_departamento(
        p_departamento IN VARCHAR2,
        p_cant_empleados IN NUMBER,
        p_id_estado IN NUMBER);

    --Update para editar un departamento
    PROCEDURE actualizar_departamento(
        p_id_departamento IN NUMBER,
        p_departamento IN VARCHAR2,
        p_cant_empleados IN NUMBER);

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_departamento(
        p_id_departamento IN NUMBER,
        p_nuevo_estado IN NUMBER);
END;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_DEPARTAMENTO AS
    --Insert para departamento
    PROCEDURE insertar_departamento(
        p_departamento IN VARCHAR2,
        p_cant_empleados IN NUMBER,
        p_id_estado IN NUMBER)
    AS
    BEGIN
        INSERT INTO Departamento(departamento,cant_empleados,id_estado) VALUES(
            p_departamento,p_cant_empleados,p_id_estado);
        COMMIT;
    END;

    --Update para editar un departamento
    PROCEDURE actualizar_departamento(
        p_id_departamento IN NUMBER,
        p_departamento IN VARCHAR2,
        p_cant_empleados IN NUMBER)
    AS
    BEGIN
        UPDATE Departamento
        SET departamento =p_departamento,
            cant_empleados =p_cant_empleados
        WHERE id_departamento =p_id_departamento;

        COMMIT;
    END;
    
    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_departamento(
        p_id_departamento IN NUMBER,
        p_nuevo_estado IN NUMBER)
    AS
    BEGIN
        UPDATE Departamento
        SET id_estado =p_nuevo_estado
        WHERE id_departamento =p_id_departamento;

        COMMIT;
    END;

END;
/

--Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_DEPARTAMENTO.insertar_departamento(
        p_departamento=>:txt_departamento,
        p_cant_empleados=>:num_empleados,
        p_id_estado=>1);
END;
/

--Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_DEPARTAMENTO.actualizar_departamento(
        p_id_departamento=>:num_id_departamento,
        p_departamento=>:txt_departamento,
        p_cant_empleados=>:num_empleados);
END;
/

--Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_DEPARTAMENTO.eliminar_departamento(
        p_id_departamento=>:num_id_departamento,
        p_nuevo_estado=>2);
END;
/

--CRUD ROL   
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_ROL AS
    --Insert para rol
    PROCEDURE insertar_rol(
        p_rol IN VARCHAR2,
        p_id_estado IN NUMBER);

    --Update para editar un rol
    PROCEDURE actualizar_rol(
        p_id_rol IN NUMBER,
        p_rol IN VARCHAR2);

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_rol(
        p_id_rol IN NUMBER,
        p_nuevo_estado IN NUMBER);
END;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_ROL AS
    --Insert para rol
    PROCEDURE insertar_rol(
        p_rol IN VARCHAR2,
        p_id_estado IN NUMBER)
    AS
    BEGIN
        INSERT INTO Rol(rol,id_estado) VALUES(
            p_rol,p_id_estado);
        COMMIT;
    END;

    --Update para editar un rol
    PROCEDURE actualizar_rol(
        p_id_rol IN NUMBER,
        p_rol IN VARCHAR2)
    AS
    BEGIN
        UPDATE Rol
        SET rol =p_rol
        WHERE id_rol =p_id_rol;

        COMMIT;
    END;

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_rol(
        p_id_rol IN NUMBER,
        p_nuevo_estado IN NUMBER)
    AS
    BEGIN
        UPDATE Rol
        SET id_estado =p_nuevo_estado
        WHERE id_rol =p_id_rol;

        COMMIT;
    END;

END;
/

--Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_ROL.insertar_rol(
        p_rol=>:txt_rol,
        p_id_estado=>1);
END;
/

--Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_ROL.actualizar_rol(
        p_id_rol=>:num_id_rol,
        p_rol=>:txt_rol);
END;
/

--Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_ROL.eliminar_rol(
        p_id_rol=>:num_id_rol,
        p_nuevo_estado=>2);
END;
/

--CRUD Categoria Extra
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_CATEGORIA_EXTRA AS
    --Insert para Categoria Extra
    PROCEDURE insertar_categoria_extra(
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2,
        p_id_estado IN NUMBER);

    --Update para editar una Categoria Extra
    PROCEDURE actualizar_categoria_extra(
        p_id_categoria IN NUMBER,
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2);

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_categoria_extra(
        p_id_categoria IN NUMBER,
        p_nuevo_estado IN NUMBER);
END;
/

--implementacion
CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_CATEGORIA_EXTRA AS
    PROCEDURE insertar_categoria_extra(
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2,
        p_id_estado IN NUMBER)
    AS
    BEGIN
        INSERT INTO Categoria_Extra(nombre, descripcion, id_estado)
        VALUES (p_nombre, p_descripcion, p_id_estado);
        COMMIT;
    END;

    PROCEDURE actualizar_categoria_extra(
        p_id_categoria IN NUMBER,
        p_nombre IN VARCHAR2,
        p_descripcion IN VARCHAR2)
    AS
    BEGIN
        UPDATE Categoria_Extra
        SET nombre = p_nombre,
            descripcion = p_descripcion
        WHERE id_categoria = p_id_categoria;
        COMMIT;
    END;

    PROCEDURE eliminar_categoria_extra(
        p_id_categoria IN NUMBER,
        p_nuevo_estado IN NUMBER)
    AS
    BEGIN
        UPDATE Categoria_Extra
        SET id_estado = p_nuevo_estado
        WHERE id_categoria = p_id_categoria;
        COMMIT;
    END;
END;
/

--Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_CATEGORIA_EXTRA.insertar_categoria_extra(
        p_nombre => :txt_nombre,
        p_descripcion => :txt_descripcion,
        p_id_estado => 1);
END;
/

-- Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_CATEGORIA_EXTRA.actualizar_categoria_extra(
        p_id_categoria => :num_id_categoria,
        p_nombre => :txt_nombre,
        p_descripcion => :txt_descripcion);
END;
/

-- Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_CATEGORIA_EXTRA.eliminar_categoria_extra(
        p_id_categoria => :num_id_categoria,
        p_nuevo_estado => 2);
END;
/

--CRUD Extra
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_EXTRA AS
    --Insert para Extra
    PROCEDURE insertar_extra(
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_stock IN NUMBER,
        p_id_categoria IN NUMBER,
        p_id_estado_interno IN NUMBER,
        p_id_estado IN NUMBER);

    --Update para editar una Extra
    PROCEDURE actualizar_extra(
        p_id_extra IN NUMBER,
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_stock IN NUMBER,
        p_id_categoria IN NUMBER,
        p_id_estado_interno IN NUMBER);

    --Update para eliminar en base de datos con la tabla de estados
    PROCEDURE eliminar_extra(
        p_id_extra IN NUMBER,
        p_nuevo_estado IN NUMBER);
END;
/

--Implementacipn 
CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_EXTRA AS
    PROCEDURE insertar_extra(
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_stock IN NUMBER,
        p_id_categoria IN NUMBER,
        p_id_estado_interno IN NUMBER,
        p_id_estado IN NUMBER)
    AS
    BEGIN
        INSERT INTO Extra(descripcion, precio, stock, id_categoria, id_estado_interno, id_estado)
        VALUES (p_descripcion, p_precio, p_stock, p_id_categoria, p_id_estado_interno, p_id_estado);
        COMMIT;
    END;

    PROCEDURE actualizar_extra(
        p_id_extra IN NUMBER,
        p_descripcion IN VARCHAR2,
        p_precio IN NUMBER,
        p_stock IN NUMBER,
        p_id_categoria IN NUMBER,
        p_id_estado_interno IN NUMBER)
    AS
    BEGIN
        UPDATE Extra
        SET descripcion = p_descripcion,
            precio = p_precio,
            stock = p_stock,
            id_categoria = p_id_categoria,
            id_estado_interno = p_id_estado_interno
        WHERE id_extra = p_id_extra;
        COMMIT;
    END;

    PROCEDURE eliminar_extra(
        p_id_extra IN NUMBER,
        p_nuevo_estado IN NUMBER)
    AS
    BEGIN
        UPDATE Extra
        SET id_estado = p_nuevo_estado
        WHERE id_extra = p_id_extra;
        COMMIT;
    END;
END;
/

-- Insertar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_EXTRA.insertar_extra(
        p_descripcion => :txt_descripcion,
        p_precio => :num_precio,
        p_stock => :num_stock,
        p_id_categoria => :sel_categoria,
        p_id_estado_interno => :sel_estado_interno,
        p_id_estado => 1);
END;
/

-- Actualizar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_EXTRA.actualizar_extra(
        p_id_extra => :num_id_extra,
        p_descripcion => :txt_descripcion,
        p_precio => :num_precio,
        p_stock => :num_stock,
        p_id_categoria => :sel_categoria,
        p_id_estado_interno => :sel_estado_interno);
END;
/

-- Eliminar (cuando se presione el boton en APEX)
BEGIN
    PKG_ACCESO_DATOS_EXTRA.eliminar_extra(
        p_id_extra => :num_id_extra,
        p_nuevo_estado => 2);
END;
/

--CRUD Extra Habitacion
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_EXTRA_HABITACION AS
    --Insert para Extra Habitacion
    PROCEDURE insertar_extra_habitacion(
        p_id_habitacion IN NUMBER,
        p_id_extra IN NUMBER,
        p_cantidad IN NUMBER);

    --Update para editar una Extra Habitacion
    PROCEDURE actualizar_extra_habitacion(
        p_id_extra_habitacion IN NUMBER,
        p_id_habitacion IN NUMBER,
        p_id_extra IN NUMBER,
        p_cantidad IN NUMBER);

    --Update para eliminar en base de datos con la tabla de extra habtiacion
    PROCEDURE eliminar_extra_habitacion(
        p_id_extra_habitacion IN NUMBER);
END;
/

--Implementacion
CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_EXTRA_HABITACION AS
    PROCEDURE insertar_extra_habitacion(
        p_id_habitacion IN NUMBER,
        p_id_extra IN NUMBER,
        p_cantidad IN NUMBER)
    AS
    BEGIN
        INSERT INTO Extra_Habitacion(id_habitacion, id_extra, cantidad)
        VALUES (p_id_habitacion, p_id_extra, p_cantidad);
        COMMIT;
    END;

    PROCEDURE actualizar_extra_habitacion(
        p_id_extra_habitacion IN NUMBER,
        p_id_habitacion IN NUMBER,
        p_id_extra IN NUMBER,
        p_cantidad IN NUMBER)
    AS
    BEGIN
        UPDATE Extra_Habitacion
        SET id_habitacion = p_id_habitacion,
            id_extra = p_id_extra,
            cantidad = p_cantidad
        WHERE id_extra_habitacion = p_id_extra_habitacion;
        COMMIT;
    END;

    PROCEDURE eliminar_extra_habitacion(
        p_id_extra_habitacion IN NUMBER)
    AS
    BEGIN
        DELETE FROM Extra_Habitacion
        WHERE id_extra_habitacion = p_id_extra_habitacion;
        COMMIT;
    END;
END;
/

-- Vista que muestra los Extras junto con su categoría estado interno y estado general
CREATE OR REPLACE VIEW vw_extras_con_categoria_estado AS
SELECT
    e.id_extra,
    e.descripcion AS descripcion_extra,
    e.precio,
    e.stock,
    ce.nombre AS categoria,
    ce.descripcion AS descripcion_categoria,
    ge.estado AS estado_interno,
    est.estado AS estado_general,
    e.id_estado_interno,
    e.id_estado,
    e.id_categoria

FROM
    -- Tabla principal de extras
    Extra e
    JOIN Categoria_Extra ce ON e.id_categoria = ce.id_categoria
    JOIN Gestion_Estados ge ON e.id_estado_interno = ge.id_estado_interno
    JOIN Estado est ON e.id_estado = est.id_estado;
    
SELECT * FROM vw_extras_con_categoria_estado;


-- CRUD DETALLE FACTURA
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_DETALLE_FACTURA AS
  -- Inserta una linea de detalle de extra
  PROCEDURE insertar_detalle_extra(
    p_id_reservacion IN NUMBER,
    p_id_extra IN NUMBER,
    p_cantidad IN NUMBER,
    p_precio_unitario IN NUMBER,
    p_id_estado_interno IN NUMBER,
    p_id_estado IN NUMBER);

  -- Obtiene detalle por reservacion
  FUNCTION obtener_detalles_por_reservacion(
    p_id_reservacion IN NUMBER
  ) RETURN SYS_REFCURSOR;
END PKG_ACCESO_DATOS_DETALLE_FACTURA;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_DETALLE_FACTURA AS
  PROCEDURE insertar_detalle_extra(
    p_id_reservacion IN NUMBER,
    p_id_extra IN NUMBER,
    p_cantidad IN NUMBER,
    p_precio_unitario IN NUMBER,
    p_id_estado_interno IN NUMBER,
    p_id_estado IN NUMBER) IS
  BEGIN
    INSERT INTO Detalle_Factura(cantidad, impuesto, subtotal, id_reservacion, id_extra, id_estado_interno, id_estado)
    VALUES(
      p_cantidad,
      ROUND(p_cantidad * p_precio_unitario * 0.13, 2),
      ROUND(p_cantidad * p_precio_unitario, 2),
      p_id_reservacion,
      p_id_extra,
      p_id_estado_interno,
      p_id_estado
    );
  END;

  FUNCTION obtener_detalles_por_reservacion(
    p_id_reservacion IN NUMBER
  ) RETURN SYS_REFCURSOR IS
    v_cursor SYS_REFCURSOR;
  BEGIN
    OPEN v_cursor FOR
      SELECT * FROM Detalle_Factura
      WHERE id_reservacion = p_id_reservacion;
    RETURN v_cursor;
  END;
END PKG_ACCESO_DATOS_DETALLE_FACTURA;
/

-- CRUD FACTURA
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_FACTURA AS
  -- Inserta o actualiza factura por reservacion
  PROCEDURE upsert_factura(
    p_id_reservacion IN NUMBER,
    p_id_estado_interno IN NUMBER,
    p_id_estado IN NUMBER);

  -- Obtiene una factura por reservacion
  FUNCTION obtener_factura_por_reservacion(
    p_id_reservacion IN NUMBER
  ) RETURN SYS_REFCURSOR;
END PKG_ACCESO_DATOS_FACTURA;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_FACTURA AS
  PROCEDURE upsert_factura(
    p_id_reservacion IN NUMBER,
    p_id_estado_interno IN NUMBER,
    p_id_estado IN NUMBER) IS
  BEGIN
    factura_por_reservacion(p_id_reservacion, p_id_estado_interno, p_id_estado);
  END;

  FUNCTION obtener_factura_por_reservacion(
    p_id_reservacion IN NUMBER
  ) RETURN SYS_REFCURSOR IS
    v_cursor SYS_REFCURSOR;
  BEGIN
    OPEN v_cursor FOR
      SELECT * FROM Factura WHERE id_reservacion = p_id_reservacion;
    RETURN v_cursor;
  END;
END PKG_ACCESO_DATOS_FACTURA;
/

--ESTADO
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_ESTADO AS
  FUNCTION obtener_nombre_estado (
    p_id_estado IN NUMBER
  ) RETURN NUMBER;

  FUNCTION obtener_todos_los_estados RETURN SYS_REFCURSOR;
END PKG_ACCESO_DATOS_ESTADO;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_ESTADO AS

  FUNCTION obtener_nombre_estado (
    p_id_estado IN NUMBER
  ) RETURN NUMBER IS
    v_estado NUMBER;
  BEGIN
    SELECT estado INTO v_estado
    FROM ESTADO
    WHERE id_estado = p_id_estado;

    RETURN v_estado;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END obtener_nombre_estado;

  FUNCTION obtener_todos_los_estados RETURN SYS_REFCURSOR IS
    v_cursor SYS_REFCURSOR;
  BEGIN
    OPEN v_cursor FOR
      SELECT * FROM ESTADO;
    RETURN v_cursor;
  END obtener_todos_los_estados;

END PKG_ACCESO_DATOS_ESTADO;
/

-- PKG_ACCESO_DATOS_EMPLEADO
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_EMPLEADO AS
  PROCEDURE insertar_empleado(
    p_nombre IN VARCHAR2, p_apellido IN VARCHAR2, p_telefono IN VARCHAR2, p_correo IN VARCHAR2,
    p_salario IN NUMBER, p_id_rol IN NUMBER, p_id_departamento IN NUMBER, p_id_estado IN NUMBER);
  PROCEDURE actualizar_empleado(
    p_id_empleado IN NUMBER, p_nombre IN VARCHAR2, p_apellido IN VARCHAR2, p_telefono IN VARCHAR2,
    p_correo IN VARCHAR2, p_salario IN NUMBER, p_id_rol IN NUMBER, p_id_departamento IN NUMBER);
  PROCEDURE eliminar_empleado(
    p_id_empleado IN NUMBER, p_nuevo_estado IN NUMBER);
  PROCEDURE cursor_empleados_activos(p_cursor OUT SYS_REFCURSOR);
END;
/
CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_EMPLEADO AS
  PROCEDURE insertar_empleado(
    p_nombre IN VARCHAR2, p_apellido IN VARCHAR2, p_telefono IN VARCHAR2, p_correo IN VARCHAR2,
    p_salario IN NUMBER, p_id_rol IN NUMBER, p_id_departamento IN NUMBER, p_id_estado IN NUMBER) IS
  BEGIN
    INSERT INTO Empleado(nombre,apellido,telefono,correo,salario,id_rol,id_departamento,id_estado)
    VALUES(p_nombre,p_apellido,p_telefono,p_correo,p_salario,p_id_rol,p_id_departamento,p_id_estado);
    COMMIT;
  END;

  PROCEDURE actualizar_empleado(
    p_id_empleado IN NUMBER, p_nombre IN VARCHAR2, p_apellido IN VARCHAR2, p_telefono IN VARCHAR2,
    p_correo IN VARCHAR2, p_salario IN NUMBER, p_id_rol IN NUMBER, p_id_departamento IN NUMBER) IS
  BEGIN
    UPDATE Empleado
    SET nombre=p_nombre, apellido=p_apellido, telefono=p_telefono, correo=p_correo,
        salario=p_salario, id_rol=p_id_rol, id_departamento=p_id_departamento
    WHERE id_empleado=p_id_empleado;
    COMMIT;
  END;

  PROCEDURE eliminar_empleado(p_id_empleado IN NUMBER, p_nuevo_estado IN NUMBER) IS
  BEGIN
    UPDATE Empleado SET id_estado=p_nuevo_estado WHERE id_empleado=p_id_empleado;
    COMMIT;
  END;

  PROCEDURE cursor_empleados_activos(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT e.id_empleado, e.nombre, e.apellido, e.telefono, e.correo, e.salario,
             r.rol, d.departamento, e.id_estado
      FROM Empleado e
      JOIN Rol r ON r.id_rol=e.id_rol
      JOIN Departamento d ON d.id_departamento=e.id_departamento
      WHERE e.id_estado=1;
  END;
END;
/

-- PKG_ACCESO_DATOS_RESERVACION (CRUD + cancelar)
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_RESERVACION AS
  PROCEDURE insertar_reservacion(
    p_fecha_ingreso IN TIMESTAMP, p_fecha_salida IN TIMESTAMP, p_fecha_reserva IN DATE,
    p_id_estado_interno IN NUMBER, p_id_cliente IN NUMBER, p_id_empleado IN NUMBER, p_id_estado IN NUMBER);
    
  PROCEDURE actualizar_reservacion(
    p_id_reservacion IN NUMBER,
    p_fecha_ingreso IN TIMESTAMP, p_fecha_salida IN TIMESTAMP,
    p_id_estado_interno IN NUMBER, p_id_empleado IN NUMBER);
  PROCEDURE cancelar_reservacion(p_id_reservacion IN NUMBER); -- cambia a cancelada
  PROCEDURE cursor_reservas_confirmadas(p_cursor OUT SYS_REFCURSOR);
END;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_RESERVACION AS
  PROCEDURE insertar_reservacion(
    p_fecha_ingreso IN TIMESTAMP, p_fecha_salida IN TIMESTAMP, p_fecha_reserva IN DATE,
    p_id_estado_interno IN NUMBER, p_id_cliente IN NUMBER, p_id_empleado IN NUMBER, p_id_estado IN NUMBER) IS
  BEGIN
    INSERT INTO Reservacion(fecha_ingreso,fecha_salida,fecha_reserva,id_estado_interno,id_cliente,id_empleado,id_estado)
    VALUES(p_fecha_ingreso,p_fecha_salida,p_fecha_reserva,p_id_estado_interno,p_id_cliente,p_id_empleado,p_id_estado);
    COMMIT;
  END;

  PROCEDURE actualizar_reservacion(
    p_id_reservacion IN NUMBER,
    p_fecha_ingreso IN TIMESTAMP, p_fecha_salida IN TIMESTAMP,
    p_id_estado_interno IN NUMBER, p_id_empleado IN NUMBER) IS
  BEGIN
    UPDATE Reservacion
    SET fecha_ingreso=p_fecha_ingreso,
        fecha_salida =p_fecha_salida,
        id_estado_interno=p_id_estado_interno,
        id_empleado=p_id_empleado
    WHERE id_reservacion=p_id_reservacion;
    COMMIT;
  END;

  PROCEDURE cancelar_reservacion(p_id_reservacion IN NUMBER) IS
  BEGIN
    UPDATE Reservacion SET id_estado_interno=5 WHERE id_reservacion=p_id_reservacion;
    COMMIT;
  END;

  PROCEDURE cursor_reservas_confirmadas(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT r.id_reservacion, r.fecha_ingreso, r.fecha_salida, c.nombre||' '||c.apellido AS cliente,
             e.nombre||' '||e.apellido AS empleado
      FROM Reservacion r
      JOIN Cliente c ON c.id_cliente=r.id_cliente
      JOIN Empleado e ON e.id_empleado=r.id_empleado
      WHERE r.id_estado_interno=4;
  END;
END;
/

-- PKG_ACCESO_DATOS_HABITACION_RESERVACION
CREATE OR REPLACE PACKAGE PKG_ACCESO_DATOS_RESERVACION AS
  PROCEDURE insertar_reservacion(
    p_fecha_ingreso     IN TIMESTAMP,
    p_fecha_salida      IN TIMESTAMP,
    p_fecha_reserva     IN DATE,
    p_id_estado_interno IN NUMBER,
    p_id_cliente        IN NUMBER,
    p_id_empleado       IN NUMBER,
    p_id_estado         IN NUMBER,
    p_id_habitacion     IN NUMBER -- NUEVO
  );

  PROCEDURE actualizar_reservacion(
    p_id_reservacion    IN NUMBER,
    p_fecha_ingreso     IN TIMESTAMP,
    p_fecha_salida      IN TIMESTAMP,
    p_id_estado_interno IN NUMBER,
    p_id_empleado       IN NUMBER,
    p_id_habitacion     IN NUMBER -- NUEVO
  );

  PROCEDURE cancelar_reservacion(p_id_reservacion IN NUMBER);
  PROCEDURE cursor_reservas_confirmadas(p_cursor OUT SYS_REFCURSOR);
END;
/
CREATE OR REPLACE PACKAGE BODY PKG_ACCESO_DATOS_RESERVACION AS
  PROCEDURE insertar_reservacion(
    p_fecha_ingreso     IN TIMESTAMP,
    p_fecha_salida      IN TIMESTAMP,
    p_fecha_reserva     IN DATE,
    p_id_estado_interno IN NUMBER,
    p_id_cliente        IN NUMBER,
    p_id_empleado       IN NUMBER,
    p_id_estado         IN NUMBER,
    p_id_habitacion     IN NUMBER
  ) IS
  BEGIN
    INSERT INTO Reservacion(
      fecha_ingreso, fecha_salida, fecha_reserva,
      id_estado_interno, id_cliente, id_empleado, id_estado,
      id_habitacion
    )
    VALUES(
      p_fecha_ingreso, p_fecha_salida,
      NVL(p_fecha_reserva, TRUNC(SYSDATE)),
      p_id_estado_interno, p_id_cliente, p_id_empleado, p_id_estado,
      p_id_habitacion
    );
    COMMIT;
  END;

  PROCEDURE actualizar_reservacion(
    p_id_reservacion    IN NUMBER,
    p_fecha_ingreso     IN TIMESTAMP,
    p_fecha_salida      IN TIMESTAMP,
    p_id_estado_interno IN NUMBER,
    p_id_empleado       IN NUMBER,
    p_id_habitacion     IN NUMBER
  ) IS
  BEGIN
    UPDATE Reservacion
       SET fecha_ingreso     = p_fecha_ingreso,
           fecha_salida      = p_fecha_salida,
           id_estado_interno = p_id_estado_interno,
           id_empleado       = p_id_empleado,
           id_habitacion     = p_id_habitacion
     WHERE id_reservacion    = p_id_reservacion;
    COMMIT;
  END;

  PROCEDURE cancelar_reservacion(p_id_reservacion IN NUMBER) IS
  BEGIN
    UPDATE Reservacion SET id_estado_interno = 5 WHERE id_reservacion = p_id_reservacion;
    COMMIT;
  END;

  PROCEDURE cursor_reservas_confirmadas(p_cursor OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_cursor FOR
      SELECT r.id_reservacion, r.fecha_ingreso, r.fecha_salida,
             c.nombre||' '||c.apellido AS cliente,
             e.nombre||' '||e.apellido AS empleado,
             r.id_habitacion
        FROM Reservacion r
        JOIN Cliente c  ON c.id_cliente  = r.id_cliente
        JOIN Empleado e ON e.id_empleado = r.id_empleado
       WHERE r.id_estado_interno = 4;
  END;
END;
/
SELECT * FROM EMPLEADO

SELECT id_rol, rol FROM Rol ORDER BY id_rol;
SELECT id_departamento, departamento FROM Departamento ORDER BY id_departamento;


-- alter para agregar el id habitacion a la tabla reservas
ALTER TABLE Reservacion
  ADD (id_habitacion NUMBER);

ALTER TABLE Reservacion
  ADD CONSTRAINT reservacion_habitacion_fk
  FOREIGN KEY (id_habitacion)
  REFERENCES Habitacion(id_habitacion);


--merge para poder asignar la primera habitacion asignada a cada reservacion
MERGE INTO Reservacion r
USING (
  SELECT hr.id_reservacion,
         MIN(hr.id_habitacion) AS id_habitacion
    FROM Habitacion_Reservacion hr
   GROUP BY hr.id_reservacion
) s
ON (r.id_reservacion = s.id_reservacion)
WHEN MATCHED THEN
  UPDATE SET r.id_habitacion = s.id_habitacion
  WHERE r.id_habitacion IS NULL;



-- trigger para sincronizar RESERVACION.ID_HABITACION y se refleje en HABITACION_RESERVACION sin duplicados
CREATE OR REPLACE TRIGGER trg_reservacion_sync_hr
AFTER INSERT OR UPDATE OF id_habitacion ON Reservacion
FOR EACH ROW
WHEN (NEW.id_habitacion IS NOT NULL)
DECLARE
  v_dummy NUMBER;
BEGIN
  -- si no existe el vínculo, lo creamos
  SELECT 1 INTO v_dummy
  FROM Habitacion_Reservacion
  WHERE id_habitacion = :NEW.id_habitacion
    AND id_reservacion = :NEW.id_reservacion;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    INSERT INTO Habitacion_Reservacion(id_habitacion, id_reservacion)
    VALUES (:NEW.id_habitacion, :NEW.id_reservacion);
END;

/
-- trigger para evitar el overlap

CREATE OR REPLACE TRIGGER trg_reservacion_no_overlap
BEFORE INSERT OR UPDATE OF id_habitacion, fecha_ingreso, fecha_salida, id_estado_interno
ON Reservacion
FOR EACH ROW
WHEN (NEW.id_habitacion IS NOT NULL)
DECLARE
  v_count NUMBER;
BEGIN
  -- validacion básica de rango
  IF :NEW.fecha_salida <= :NEW.fecha_ingreso THEN
    RAISE_APPLICATION_ERROR(-20001, 'La fecha de salida debe ser mayor que la de ingreso.');
  END IF;
  IF :NEW.id_estado_interno = 5 THEN
    RETURN;
  END IF;

-- verificacion si exciste alguna reservacion que choqiue con otra
  SELECT COUNT(*)
    INTO v_count
    FROM Reservacion r
   WHERE r.id_habitacion = :NEW.id_habitacion
     AND r.id_reservacion <> NVL(:NEW.id_reservacion, -1)
     AND r.id_estado_interno <> 5
     AND (:NEW.fecha_ingreso < r.fecha_salida)
     AND (:NEW.fecha_salida  > r.fecha_ingreso);

  IF v_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'La habitación ya está reservada en el rango seleccionado.');
  END IF;
END;
/
-- VISTA PARA EL LISTADO RESERVAS (RESERVACION EN APEX)
CREATE OR REPLACE VIEW vw_reservas_con_totales AS
SELECT
    r.id_reservacion,
    r.fecha_reserva,
    r.fecha_ingreso,
    r.fecha_salida,
    c.nombre || ' ' || c.apellido                 AS cliente,
    h.id_habitacion,
    h.nombre                                      AS habitacion,
    NVL(h.precio, 0)                              AS precio_noche,
    -- noches calculadas (mínimo 1)
    GREATEST(
      TRUNC(CAST(r.fecha_salida AS DATE)) - TRUNC(CAST(r.fecha_ingreso AS DATE)),
      1
    )                                             AS noches,
    -- precio base por toda la estadía
    NVL(h.precio, 0) *
    GREATEST(
      TRUNC(CAST(r.fecha_salida AS DATE)) - TRUNC(CAST(r.fecha_ingreso AS DATE)),
      1
    )                                             AS precio_base_total,
    ge.estado                                     AS estado_interno,
    es.estado                                     AS estado_general,
    NVL(SUM(df.subtotal), 0)                      AS subtotal_extras,
    NVL(SUM(df.impuesto), 0)                      AS impuesto_extras,
    -- total = precio base (todas las noches) + extras + impuestos de extras
    NVL(h.precio, 0) *
    GREATEST(
      TRUNC(CAST(r.fecha_salida AS DATE)) - TRUNC(CAST(r.fecha_ingreso AS DATE)),
      1
    )
    + NVL(SUM(df.subtotal), 0)
    + NVL(SUM(df.impuesto), 0)                    AS total_estimado
FROM Reservacion r
JOIN Cliente            c  ON c.id_cliente          = r.id_cliente
LEFT JOIN Habitacion    h  ON h.id_habitacion       = r.id_habitacion
LEFT JOIN Detalle_Factura df ON df.id_reservacion   = r.id_reservacion
JOIN Gestion_Estados    ge ON ge.id_estado_interno  = r.id_estado_interno
JOIN Estado             es ON es.id_estado          = r.id_estado
GROUP BY
    r.id_reservacion, r.fecha_reserva, r.fecha_ingreso, r.fecha_salida,
    c.nombre, c.apellido,
    h.id_habitacion, h.nombre, h.precio,
    ge.estado, es.estado;
    
-- VISTA PARA VARIOS CARDS EN HOME

CREATE OR REPLACE VIEW VW_HABITACIONES_CARDS AS 
SELECT
H.ID_HABITACION,
H.NOMBRE,
H.DESCRIPCION,
H.PRECIO,
TH.TIPO AS TIPO_HABITACION,
TH.CAPACIDAD,
H.IMAGEN_URL,
GE.ESTADO AS ESTADO_INTERNO,
E.ESTADO AS ESTADO_GENERAL,
CASE
WHEN E.ESTADO = 1 AND UPPER(GE.ESTADO) = 'DISPONIBLE'
THEN 'S' ELSE 'N'
END AS DISPONIBLE
FROM HABITACION H
JOIN TIPO_HABITACION TH ON TH.ID_TIPO_HABITACION = H.ID_TIPO_HABITACION
JOIN GESTION_ESTADOS GE ON GE.ID_ESTADO_INTERNO = H.ID_ESTADO_INTERNO
JOIN ESTADO E ON E.ID_ESTADO = H.ID_ESTADO

-- PROCEDIMIENTOS CON EXPRESIONES REGULARES.

-- SE CREA PAQUETE CLIENTE PARA ALMACENAR LOS PROCEDIMIENTOS
CREATE OR REPLACE PACKAGE PKG_CLIENTE AS
    -- Procedimiento para listar clientes con correos válidos
    PROCEDURE LISTAR_CLIENTES_CORREO_VALIDO;

    -- Procedimiento para mostrar solo el dominio del correo
    PROCEDURE MOSTRAR_DOMINIO_CORREOS;

    -- Procedimiento para normalizar números de teléfono
    PROCEDURE NORMALIZAR_TELEFONOS;
END PKG_CLIENTE;
/
CREATE OR REPLACE PACKAGE BODY PKG_CLIENTE AS

    -- Procedimiento: LISTAR_CLIENTES_CORREO_VALIDO
    -- Objetivo: Mostrar solo clientes cuyo correo cumpla con el formato válido
    
    PROCEDURE LISTAR_CLIENTES_CORREO_VALIDO IS
    BEGIN
        FOR reg IN (
            SELECT id_cliente, nombre, correo
            FROM cliente
            WHERE REGEXP_LIKE(correo, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('Cliente: ' || reg.nombre || ' | Correo: ' || reg.correo);
        END LOOP;
    END LISTAR_CLIENTES_CORREO_VALIDO;
    
    -- Procedimiento: MOSTRAR_DOMINIO_CORREOS
    -- Objetivo: Extraer y mostrar solo el dominio de los correos
    
    PROCEDURE MOSTRAR_DOMINIO_CORREOS IS
    BEGIN
        FOR reg IN (
            SELECT nombre,
                   REGEXP_SUBSTR(correo, '@(.+)$', 1, 1, NULL, 1) AS dominio
            FROM cliente
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('Cliente: ' || reg.nombre || ' | Dominio: ' || reg.dominio);
        END LOOP;
    END MOSTRAR_DOMINIO_CORREOS;
    
    -- Procedimiento: NORMALIZAR_TELEFONOS
    -- Objetivo: Quitar caracteres no numéricos de los teléfonos
    
    PROCEDURE NORMALIZAR_TELEFONOS IS
    BEGIN
        FOR reg IN (
            SELECT id_cliente,
                   telefono,
                   REGEXP_REPLACE(telefono, '[^0-9]', '') AS telefono_limpio
            FROM cliente
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('Cliente ID: ' || reg.id_cliente ||
                                 ' | Original: ' || reg.telefono ||
                                 ' | Limpio: ' || reg.telefono_limpio);
        END LOOP;
    END NORMALIZAR_TELEFONOS;

END PKG_CLIENTE;
/

-- SE CREA PAQUETE HABITACION PARA ALMACENAR LOS PROCEDIMIENTOS
CREATE OR REPLACE PACKAGE PKG_HABITACION AS
    -- Procedimiento para listar habitaciones con su ID y nombre
    PROCEDURE LISTAR_HABITACIONES_CODIGO;
END PKG_HABITACION;
/

CREATE OR REPLACE PACKAGE BODY PKG_HABITACION AS

    PROCEDURE LISTAR_HABITACIONES_CODIGO IS
        CURSOR cur_habitaciones IS
            SELECT id_habitacion, nombre
            FROM Habitacion
            ORDER BY id_habitacion;
    BEGIN
        FOR reg IN cur_habitaciones LOOP
            DBMS_OUTPUT.PUT_LINE('ID: ' || reg.id_habitacion || ' | Nombre: ' || reg.nombre);
        END LOOP;
    END LISTAR_HABITACIONES_CODIGO;

    -- Procedimiento para validar el nombre de la habitación con expresión regular
    PROCEDURE VALIDAR_NOMBRE_HABITACION(p_nombre IN VARCHAR2) IS
    BEGIN
        -- Solo letras, números y espacios, máximo 100 caracteres
        IF NOT REGEXP_LIKE(p_nombre, '^[A-Za-z0-9 ]{1,100}$') THEN
            RAISE_APPLICATION_ERROR(-20010, 'Nombre de habitación inválido. Solo se permiten letras, números y espacios.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Nombre válido: ' || p_nombre);
        END IF;
    END VALIDAR_NOMBRE_HABITACION;

END PKG_HABITACION;
/

BEGIN
    PKG_CLIENTE.NORMALIZAR_TELEFONOS;
END;
/

BEGIN
    PKG_CLIENTE.MOSTRAR_DOMINIO_CORREOS;
END;
/

BEGIN
    PKG_CLIENTE.LISTAR_CLIENTES_CORREO_VALIDO;
END;
/

BEGIN
    PKG_HABITACION.LISTAR_HABITACIONES_CODIGO;
END;
/












