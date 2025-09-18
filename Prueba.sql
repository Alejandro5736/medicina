-- Sentencias de borrado para evitar errores de objetos existentes
-- Borrar tablas en orden inverso para evitar problemas con claves foráneas
DROP TABLE PAGOS;
DROP TABLE DETALLE_RECETA;
DROP TABLE RECETAS;
DROP TABLE MEDICAMENTOS;
DROP TABLE DIAGNOSTICO;
DROP TABLE PACIENTES;
DROP TABLE DIGITADOR;
DROP TABLE MEDICOS;
DROP TABLE ESPECIALIDAD;
DROP TABLE COMUNA;

-- Creación de la tabla ESPECIALIDAD (Caso 1)
CREATE TABLE ESPECIALIDAD (
    esp_id NUMBER GENERATED ALWAYS AS IDENTITY,
    esp_nombre VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_especialidad PRIMARY KEY (esp_id)
);

-- Creación de la tabla COMUNA (Caso 1)
CREATE TABLE COMUNA (
    com_id NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 1101 INCREMENT BY 1),
    com_nombre VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_comuna PRIMARY KEY (com_id)
);

-- Creación de la tabla MEDICOS (Caso 1)
CREATE TABLE MEDICOS (
    med_id VARCHAR2(20) NOT NULL,
    med_nombre VARCHAR2(100) NOT NULL,
    med_especialidad_id NUMBER,
    med_licencia VARCHAR2(50),
    med_telefono VARCHAR2(15) UNIQUE,
    med_dv CHAR(1) NOT NULL,
    CONSTRAINT pk_medicos PRIMARY KEY (med_id),
    CONSTRAINT fk_medico_especialidad FOREIGN KEY (med_especialidad_id) REFERENCES ESPECIALIDAD(esp_id),
    CONSTRAINT chk_medico_dv CHECK (med_dv IN ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'K'))
);

-- Creación de la tabla PACIENTES (Caso 1)
CREATE TABLE PACIENTES (
    pac_id VARCHAR2(20) NOT NULL,
    pac_nombre VARCHAR2(100) NOT NULL,
    pac_fecha_nacimiento DATE NOT NULL,
    pac_direccion VARCHAR2(255),
    pac_telefono VARCHAR2(15),
    pac_dv CHAR(1) NOT NULL,
    pac_comuna_id NUMBER,
    CONSTRAINT pk_pacientes PRIMARY KEY (pac_id),
    CONSTRAINT fk_paciente_comuna FOREIGN KEY (pac_comuna_id) REFERENCES COMUNA(com_id),
    CONSTRAINT chk_paciente_dv CHECK (pac_dv IN ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'K'))
);

-- Creación de la tabla DIAGNOSTICO (Caso 1)
CREATE TABLE DIAGNOSTICO (
    dia_id NUMBER GENERATED ALWAYS AS IDENTITY,
    dia_descripcion VARCHAR2(255) NOT NULL,
    CONSTRAINT pk_diagnostico PRIMARY KEY (dia_id)
);

-- Creación de la tabla MEDICAMENTOS (Caso 1)
CREATE TABLE MEDICAMENTOS (
    med_id NUMBER GENERATED ALWAYS AS IDENTITY,
    med_nombre VARCHAR2(100) NOT NULL,
    med_dosis VARCHAR2(50) NOT NULL,
    med_stock NUMBER NOT NULL,
    med_tipo VARCHAR2(50),
    CONSTRAINT pk_medicamentos PRIMARY KEY (med_id)
);

-- Creación de la tabla DIGITADOR (Caso 1)
CREATE TABLE DIGITADOR (
    dig_id VARCHAR2(20) NOT NULL,
    dig_nombre VARCHAR2(100) NOT NULL,
    dig_dv CHAR(1) NOT NULL,
    CONSTRAINT pk_digitador PRIMARY KEY (dig_id),
    CONSTRAINT chk_digitador_dv CHECK (dig_dv IN ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'K'))
);

-- Creación de la tabla RECETAS (corregida para incluir las columnas del diagrama y requisitos)
CREATE TABLE RECETAS (
    rec_id NUMBER GENERATED ALWAYS AS IDENTITY,
    rec_fecha_emision DATE NOT NULL,
    rec_observaciones VARCHAR2(255),
    rec_fecha_expiracion DATE,
    rec_tipo VARCHAR2(20),
    rec_paciente_id VARCHAR2(20),
    rec_medico_id VARCHAR2(20),
    rec_diagnostico_id NUMBER,
    CONSTRAINT pk_recetas PRIMARY KEY (rec_id),
    CONSTRAINT fk_receta_paciente FOREIGN KEY (rec_paciente_id) REFERENCES PACIENTES(pac_id),
    CONSTRAINT fk_receta_medico FOREIGN KEY (rec_medico_id) REFERENCES MEDICOS(med_id),
    CONSTRAINT fk_receta_diagnostico FOREIGN KEY (rec_diagnostico_id) REFERENCES DIAGNOSTICO(dia_id),
    CONSTRAINT chk_receta_tipo CHECK (rec_tipo IN ('digital', 'magistral', 'retenida', 'general', 'veterinaria'))
);

-- Creación de la tabla DETALLE_RECETA (Caso 1)
CREATE TABLE DETALLE_RECETA (
    det_id NUMBER GENERATED ALWAYS AS IDENTITY,
    det_receta_id NUMBER NOT NULL,
    det_medicamento_id NUMBER NOT NULL,
    det_cantidad NUMBER NOT NULL,
    det_dosis_indicada VARCHAR2(50),
    CONSTRAINT pk_detalle_receta PRIMARY KEY (det_id),
    CONSTRAINT fk_detalle_receta FOREIGN KEY (det_receta_id) REFERENCES RECETAS(rec_id),
    CONSTRAINT fk_detalle_medicamento FOREIGN KEY (det_medicamento_id) REFERENCES MEDICAMENTOS(med_id)
);

-- Creación de la tabla PAGOS (Caso 1)
CREATE TABLE PAGOS (
    pag_id NUMBER GENERATED ALWAYS AS IDENTITY,
    pag_monto NUMBER(10, 2) NOT NULL,
    pag_fecha DATE NOT NULL,
    pag_receta_id NUMBER,
    CONSTRAINT pk_pagos PRIMARY KEY (pag_id),
    CONSTRAINT fk_pago_receta FOREIGN KEY (pag_receta_id) REFERENCES RECETAS(rec_id)
);

---

### Reglas adicionales del Caso 2 (Sentencias `ALTER TABLE`)

-- Agregar el precio unitario del medicamento y su restricción
ALTER TABLE MEDICAMENTOS
ADD (
    med_precio_unitario NUMBER(10, 2)
);

ALTER TABLE MEDICAMENTOS
ADD CONSTRAINT chk_precio_medicamento CHECK (med_precio_unitario BETWEEN 1000 AND 2000000);

-- Agregar el método de pago y su restricción
ALTER TABLE PAGOS
ADD (
    pag_metodo VARCHAR2(20)
);

ALTER TABLE PAGOS
ADD CONSTRAINT chk_metodo_pago CHECK (pag_metodo IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA'));