BEGIN
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE "'||t.table_name||'" CASCADE CONSTRAINTS';
  END LOOP;
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_SALUD'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_EMPLEADO'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

CREATE TABLE AFP (
  id_afp  NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 210 INCREMENT BY 6) NOT NULL,
  nom_afp VARCHAR2(255) NOT NULL,
  CONSTRAINT PK_AFP PRIMARY KEY (id_afp),
  CONSTRAINT UQ_AFP_NOM UNIQUE (nom_afp)
);

CREATE TABLE REGION (
  id_region  NUMBER(4)     NOT NULL,
  nom_region VARCHAR2(255) NOT NULL,
  CONSTRAINT PK_REG PRIMARY KEY (id_region),
  CONSTRAINT UQ_REG_NOM UNIQUE (nom_region)
);

CREATE TABLE COMUNA (
  id_comuna  NUMBER(4)     NOT NULL,
  nom_comuna VARCHAR2(100) NOT NULL,
  cod_region NUMBER(4)     NOT NULL,
  CONSTRAINT PK_COM PRIMARY KEY (id_comuna),
  CONSTRAINT UQ_COM_NOM_REG UNIQUE (nom_comuna, cod_region),
  CONSTRAINT FK_COM_REG FOREIGN KEY (cod_region) REFERENCES REGION(id_region)
);

CREATE TABLE PREVISION_SALUD (
  id_salud  NUMBER(4)    NOT NULL,
  nom_salud VARCHAR2(40) NOT NULL,
  CONSTRAINT PK_SALUD PRIMARY KEY (id_salud),
  CONSTRAINT UQ_SALUD_NOM UNIQUE (nom_salud)
);

CREATE TABLE MEDIO_PAGO (
  id_mpago     NUMBER(3)    NOT NULL,
  nombre_mpago VARCHAR2(50) NOT NULL,
  CONSTRAINT PK_MPAGO PRIMARY KEY (id_mpago),
  CONSTRAINT UQ_MPAGO_NOM UNIQUE (nombre_mpago)
);

CREATE TABLE MARCA (
  id_marca     NUMBER(3)    NOT NULL,
  nombre_marca VARCHAR2(25) NOT NULL,
  CONSTRAINT PK_MAR PRIMARY KEY (id_marca),
  CONSTRAINT UQ_MAR_NOM UNIQUE (nombre_marca)
);

CREATE TABLE CATEGORIA (
  id_categoria     NUMBER(3)      NOT NULL,
  nombre_categoria VARCHAR2(255)  NOT NULL,
  CONSTRAINT PK_CAT PRIMARY KEY (id_categoria),
  CONSTRAINT UQ_CAT_NOM UNIQUE (nombre_categoria)
);

CREATE TABLE PROVEEDOR (
  id_proveedor     NUMBER(5)      NOT NULL,
  nombre_proveedor VARCHAR2(150)  NOT NULL,
  rut_proveedor    VARCHAR2(12)   NOT NULL,
  telefono         VARCHAR2(12),
  email            VARCHAR2(200),
  direccion        VARCHAR2(200),
  cod_comuna       NUMBER(4)      NOT NULL,
  CONSTRAINT PK_PROV PRIMARY KEY (id_proveedor),
  CONSTRAINT UQ_PROV_RUT UNIQUE (rut_proveedor),
  CONSTRAINT UQ_PROV_EMAIL UNIQUE (email),
  CONSTRAINT FK_PROV_COM FOREIGN KEY (cod_comuna) REFERENCES COMUNA(id_comuna)
);

CREATE TABLE PRODUCTO (
  id_producto      NUMBER(4)      NOT NULL,
  nombre_producto  VARCHAR2(100)  NOT NULL,
  precio_unitario  NUMBER         NOT NULL,
  origen_nacional  CHAR(1)        NOT NULL,
  stock_minimo     NUMBER(3)      NOT NULL,
  activo           CHAR(1)        NOT NULL,
  cod_marca        NUMBER(3)      NOT NULL,
  cod_categoria    NUMBER(3)      NOT NULL,
  cod_proveedor    NUMBER(5)      NOT NULL,
  CONSTRAINT PK_PROD PRIMARY KEY (id_producto),
  CONSTRAINT UQ_PROD_NOM_PROV UNIQUE (nombre_producto, cod_proveedor),
  CONSTRAINT CK_PROD_STOCK_MIN CHECK (stock_minimo >= 3),
  CONSTRAINT FK_PROD_MAR FOREIGN KEY (cod_marca) REFERENCES MARCA(id_marca),
  CONSTRAINT FK_PROD_CAT FOREIGN KEY (cod_categoria) REFERENCES CATEGORIA(id_categoria),
  CONSTRAINT FK_PROD_PROV FOREIGN KEY (cod_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

CREATE TABLE VENTA (
  id_venta     NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 5050 INCREMENT BY 3) NOT NULL,
  fecha_venta  DATE,
  total_venta  NUMBER(10),
  cod_mpago    NUMBER(3),
  cod_empleado NUMBER(4),
  CONSTRAINT PK_VTA PRIMARY KEY (id_venta),
  CONSTRAINT FK_VTA_MPAGO FOREIGN KEY (cod_mpago) REFERENCES MEDIO_PAGO(id_mpago)
);

CREATE TABLE EMPLEADO (
  id_empleado         NUMBER(4)    NOT NULL,
  rut_empleado        VARCHAR2(12) NOT NULL,
  nombre_empleado     VARCHAR2(25) NOT NULL,
  apellido_paterno    VARCHAR2(25) NOT NULL,
  apellido_materno    VARCHAR2(25),
  fecha_contratacion  DATE,
  sueldo_base         NUMBER(10),
  bono_jefatura       NUMBER(10),
  activo              CHAR(1)      NOT NULL,
  tipo_empleado       VARCHAR2(25),
  cod_empleado        NUMBER(4),
  cod_salud           NUMBER(4),
  cod_afp             NUMBER(5),
  
  CONSTRAINT PK_EMP PRIMARY KEY (id_empleado),
  CONSTRAINT UQ_EMP_RUT UNIQUE (rut_empleado),
  CONSTRAINT CK_EMP_SUELDO CHECK (sueldo_base IS NULL OR sueldo_base >= 400000),
  CONSTRAINT FK_EMP_JEFE FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO(id_empleado),
  CONSTRAINT FK_EMP_SALUD FOREIGN KEY (cod_salud) REFERENCES PREVISION_SALUD(id_salud),
  CONSTRAINT FK_EMP_AFP FOREIGN KEY (cod_afp) REFERENCES AFP(id_afp)
);

CREATE TABLE ADMINISTRATIVO (
  id_empleado NUMBER(4) NOT NULL,
  CONSTRAINT PK_ADMIN PRIMARY KEY (id_empleado),
  CONSTRAINT FK_ADMIN_EMP FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE VENDEDOR (
  id_empleado    NUMBER(4)  NOT NULL,
  comision_venta NUMBER(5,2),
  CONSTRAINT PK_VEND PRIMARY KEY (id_empleado),
  CONSTRAINT CK_VEND_COMISION CHECK (comision_venta IS NULL OR (comision_venta >= 0 AND comision_venta <= 0.25)),
  CONSTRAINT FK_VEND_EMP FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE DETALLE_VENTA (
  cod_venta    NUMBER(4) NOT NULL,
  cod_producto NUMBER(4) NOT NULL,
  cantidad     NUMBER(6) NOT NULL,
  CONSTRAINT PK_DET_VTA PRIMARY KEY (cod_venta, cod_producto),
  CONSTRAINT CK_DET_VTA_CANT CHECK (cantidad > 0),
  CONSTRAINT FK_DET_VTA_VTA FOREIGN KEY (cod_venta) REFERENCES VENTA(id_venta),
  CONSTRAINT FK_DET_VTA_PROD FOREIGN KEY (cod_producto) REFERENCES PRODUCTO(id_producto)
);

CREATE SEQUENCE SEQ_SALUD START WITH 2050 INCREMENT BY 10 NOCACHE;
CREATE SEQUENCE SEQ_EMPLEADO START WITH 750 INCREMENT BY 3 NOCACHE;

ALTER TABLE VENTA ADD CONSTRAINT FK_VTA_EMP
  FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO(id_empleado);


INSERT INTO PREVISION_SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD.NEXTVAL,'Fonasa');
INSERT INTO PREVISION_SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD.NEXTVAL,'Isapre Colmena');
INSERT INTO PREVISION_SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD.NEXTVAL,'Isapre Banmédica');
INSERT INTO PREVISION_SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD.NEXTVAL,'Isapre Cruz Blanca');

INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat');
INSERT INTO AFP (nom_afp) VALUES ('AFP Cuprum');
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida');
INSERT INTO AFP (nom_afp) VALUES ('AFP PlanVital');

INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (11,'Efectivo');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (12,'Tarjeta Debito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (13,'Tarjeta Credito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (14,'Cheque');

INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'11111111-1','Marcela','González','Pérez',DATE '2022-03-15',950000,80000,'S','Administrativo',NULL,2050,210);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'22222222-2','José','Muñoz','Ramírez',DATE '2021-07-10',900000,75000,'S','Administrativo',NULL,2060,216);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'33333333-3','Verónica','Soto','Alarcón',DATE '2020-01-05',880000,70000,'S','Vendedor',NULL,2060,228);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'44444444-4','Luis','Reyes','Fuentes',DATE '2023-04-01',560000,NULL,'S','Vendedor',NULL,2070,228);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'55555555-5','Claudia','Fernández','Lagos',DATE '2023-04-15',600000,NULL,'S','Vendedor',NULL,2070,216);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'66666666-6','Carlos','Navarro','Vega',DATE '2023-05-01',610000,NULL,'S','Administrativo',NULL,2060,210);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'77777777-7','Javiera','Pino','Rojas',DATE '2023-05-10',650000,NULL,'S','Administrativo',NULL,2050,210);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'88888888-8','Diego','Mella','Contreras',DATE '2023-05-12',620000,NULL,'S','Vendedor',NULL,2060,216);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'99999999-9','Fernanda','Salas','Herrera',DATE '2023-05-18',570000,NULL,'S','Vendedor',NULL,2070,228);
INSERT INTO EMPLEADO VALUES (SEQ_EMPLEADO.NEXTVAL,'10101010-0','Tomás','Vidal','Espinoza',DATE '2023-06-01',530000,NULL,'S','Vendedor',NULL,2050,222);

INSERT INTO ADMINISTRATIVO (id_empleado) SELECT id_empleado FROM EMPLEADO WHERE rut_empleado IN ('11111111-1','22222222-2','66666666-6','77777777-7');

INSERT INTO VENDEDOR (id_empleado, comision_venta) SELECT id_empleado, 0.10 FROM EMPLEADO WHERE rut_empleado='33333333-3';
INSERT INTO VENDEDOR (id_empleado, comision_venta) SELECT id_empleado, 0.12 FROM EMPLEADO WHERE rut_empleado='44444444-4';
INSERT INTO VENDEDOR (id_empleado, comision_venta) SELECT id_empleado, 0.11 FROM EMPLEADO WHERE rut_empleado='55555555-5';
INSERT INTO VENDEDOR (id_empleado, comision_venta) SELECT id_empleado, 0.13 FROM EMPLEADO WHERE rut_empleado='88888888-8';
INSERT INTO VENDEDOR (id_empleado, comision_venta) SELECT id_empleado, 0.09 FROM EMPLEADO WHERE rut_empleado='99999999-9';
INSERT INTO VENDEDOR (id_empleado, comision_venta) SELECT id_empleado, 0.15 FROM EMPLEADO WHERE rut_empleado='10101010-0';

INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) SELECT DATE '2023-05-12',225990,12,(SELECT id_empleado FROM EMPLEADO WHERE rut_empleado='77777777-7') FROM DUAL;
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) SELECT DATE '2023-10-23',524990,13,(SELECT id_empleado FROM EMPLEADO WHERE rut_empleado='10101010-0') FROM DUAL;
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) SELECT DATE '2023-02-17',466990,11,(SELECT id_empleado FROM EMPLEADO WHERE rut_empleado='44444444-4') FROM DUAL;

COMMIT;


--Informe 1
SELECT e.id_empleado "IDENTIFICADOR",
       RTRIM(e.nombre_empleado || ' ' || e.apellido_paterno || ' ' || NVL(e.apellido_materno,'')) "NOMBRE COMPLETO",
       e.sueldo_base "SALARIO",
       e.bono_jefatura "BONIFICACION",
       (e.sueldo_base + e.bono_jefatura) "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.activo = 'S' AND e.bono_jefatura IS NOT NULL
ORDER BY (e.sueldo_base + e.bono_jefatura) DESC, e.apellido_paterno DESC;

--Informe 2
SELECT RTRIM(e.nombre_empleado || ' ' || e.apellido_paterno || ' ' || NVL(e.apellido_materno,'')) "EMPLEADO",
       e.sueldo_base "SUELDO",
       0.08 "POSIBLE AUMENTO",
       ROUND(e.sueldo_base * 1.08) "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.sueldo_base BETWEEN 550000 AND 800000
ORDER BY e.sueldo_base ASC;
