DROP DATABASE IF EXISTS ecobarrio_circular;
CREATE DATABASE ecobarrio_circular
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ecobarrio_circular;

CREATE TABLE comuna (
    id_comuna        INT AUTO_INCREMENT NOT NULL,
    nombre_comuna    VARCHAR(80) NOT NULL,
    sector_rm        VARCHAR(40) NOT NULL,
    CONSTRAINT pk_comuna PRIMARY KEY (id_comuna),
    CONSTRAINT uk_comuna_nombre UNIQUE (nombre_comuna),
    CONSTRAINT ck_comuna_sector CHECK (sector_rm IN ('NORTE', 'SUR', 'ORIENTE', 'PONIENTE', 'CENTRO'))
) ENGINE=InnoDB;

CREATE TABLE punto_acopio (
    id_acopio         INT AUTO_INCREMENT NOT NULL,
    id_acopio_padre   INT NULL,
    id_comuna         INT NOT NULL,
    codigo_punto      VARCHAR(20)   NOT NULL,
    nombre_punto      VARCHAR(120)  NOT NULL,
    nivel_jerarquia   VARCHAR(25)   NOT NULL,
    direccion         VARCHAR(200)  NOT NULL,
    capacidad_max_kg  DECIMAL(10,2) NOT NULL,
    activo            TINYINT       DEFAULT 1 NOT NULL,
    CONSTRAINT pk_punto_acopio PRIMARY KEY (id_acopio),
    CONSTRAINT uk_acopio_codigo UNIQUE (codigo_punto),
    CONSTRAINT fk_acopio_padre FOREIGN KEY (id_acopio_padre) REFERENCES punto_acopio(id_acopio),
    CONSTRAINT fk_acopio_comuna FOREIGN KEY (id_comuna) REFERENCES comuna(id_comuna),
    CONSTRAINT ck_acopio_nivel CHECK (nivel_jerarquia IN ('SEDE_CENTRAL', 'CENTRO_ZONAL', 'PUNTO_LIMPIO')),
    CONSTRAINT ck_acopio_cap CHECK (capacidad_max_kg > 0)
) ENGINE=InnoDB;

CREATE TABLE socio (
    id_socio          INT AUTO_INCREMENT NOT NULL,
    id_comuna         INT NOT NULL,
    rut               VARCHAR(15)  NOT NULL,
    nombre_razon      VARCHAR(150) NOT NULL,
    tipo_socio        VARCHAR(25)  NOT NULL,
    telefono          VARCHAR(25)  NOT NULL,
    correo            VARCHAR(120),
    direccion         VARCHAR(200) NOT NULL,
    saldo_puntos      INT          DEFAULT 0 NOT NULL,
    fecha_registro    DATETIME     DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_socio PRIMARY KEY (id_socio),
    CONSTRAINT uk_socio_rut UNIQUE (rut),
    CONSTRAINT fk_socio_comuna FOREIGN KEY (id_comuna) REFERENCES comuna(id_comuna),
    CONSTRAINT ck_socio_tipo CHECK (tipo_socio IN ('VECINO', 'JUNTA_VECINOS', 'COMERCIO_LOCAL')),
    CONSTRAINT ck_socio_puntos CHECK (saldo_puntos >= 0)
) ENGINE=InnoDB;

CREATE TABLE monitor (
    id_monitor        INT AUTO_INCREMENT NOT NULL,
    id_acopio         INT NOT NULL,
    rut               VARCHAR(15)  NOT NULL,
    nombre_completo   VARCHAR(130) NOT NULL,
    telefono          VARCHAR(25)  NOT NULL,
    activo            TINYINT      DEFAULT 1 NOT NULL,
    CONSTRAINT pk_monitor PRIMARY KEY (id_monitor),
    CONSTRAINT uk_monitor_rut UNIQUE (rut),
    CONSTRAINT fk_monitor_acopio FOREIGN KEY (id_acopio) REFERENCES punto_acopio(id_acopio)
) ENGINE=InnoDB;

CREATE TABLE categoria_material (
    id_categoria      INT AUTO_INCREMENT NOT NULL,
    nombre_categoria  VARCHAR(60)  NOT NULL,
    descripcion       VARCHAR(250),
    CONSTRAINT pk_categoria PRIMARY KEY (id_categoria),
    CONSTRAINT uk_cat_nombre UNIQUE (nombre_categoria)
) ENGINE=InnoDB;

CREATE TABLE material (
    id_material           INT AUTO_INCREMENT NOT NULL,
    id_categoria          INT NOT NULL,
    codigo_material       VARCHAR(20)   NOT NULL,
    nombre_material       VARCHAR(100)  NOT NULL,
    puntos_por_kg         INT           NOT NULL,
    precio_ref_venta_kg   DECIMAL(10,2) NOT NULL,
    ficha_tecnica_json    JSON          NOT NULL,
    CONSTRAINT pk_material PRIMARY KEY (id_material),
    CONSTRAINT uk_mat_codigo UNIQUE (codigo_material),
    CONSTRAINT fk_mat_categoria FOREIGN KEY (id_categoria) REFERENCES categoria_material(id_categoria),
    CONSTRAINT ck_mat_valores CHECK (puntos_por_kg > 0 AND precio_ref_venta_kg >= 0)
) ENGINE=InnoDB;

CREATE TABLE campania_contingencia (
    id_campania       INT AUTO_INCREMENT NOT NULL,
    nombre_campania   VARCHAR(140) NOT NULL,
    tipo_emergencia   VARCHAR(40)  NOT NULL,
    fecha_inicio      DATE         NOT NULL,
    fecha_fin         DATE         NOT NULL,
    factor_bono_pts   DECIMAL(4,2) DEFAULT 1.00 NOT NULL,
    descripcion       VARCHAR(400) NOT NULL,
    CONSTRAINT pk_campania PRIMARY KEY (id_campania),
    CONSTRAINT ck_camp_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT ck_camp_bono CHECK (factor_bono_pts >= 1.00)
) ENGINE=InnoDB;

CREATE TABLE entrega_residuo (
    id_entrega        INT AUTO_INCREMENT NOT NULL,
    id_socio          INT NOT NULL,
    id_acopio         INT NOT NULL,
    id_monitor        INT NOT NULL,
    id_campania       INT NULL,
    fecha_entrega     DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observacion       VARCHAR(300),
    CONSTRAINT pk_entrega PRIMARY KEY (id_entrega),
    CONSTRAINT fk_ent_socio FOREIGN KEY (id_socio) REFERENCES socio(id_socio),
    CONSTRAINT fk_ent_acopio FOREIGN KEY (id_acopio) REFERENCES punto_acopio(id_acopio),
    CONSTRAINT fk_ent_monitor FOREIGN KEY (id_monitor) REFERENCES monitor(id_monitor),
    CONSTRAINT fk_ent_campania FOREIGN KEY (id_campania) REFERENCES campania_contingencia(id_campania)
) ENGINE=InnoDB;

CREATE TABLE detalle_entrega (
    id_detalle          INT AUTO_INCREMENT NOT NULL,
    id_entrega          INT NOT NULL,
    id_material         INT NOT NULL,
    peso_kg             DECIMAL(10,3) NOT NULL,
    puntos_generados    INT           DEFAULT 0 NOT NULL,
    CONSTRAINT pk_detalle_entrega PRIMARY KEY (id_detalle),
    CONSTRAINT uk_ent_mat UNIQUE (id_entrega, id_material),
    CONSTRAINT fk_det_entrega FOREIGN KEY (id_entrega) REFERENCES entrega_residuo(id_entrega),
    CONSTRAINT fk_det_material FOREIGN KEY (id_material) REFERENCES material(id_material),
    CONSTRAINT ck_det_peso CHECK (peso_kg > 0)
) ENGINE=InnoDB;

CREATE TABLE alerta_auditoria (
    id_alerta         INT AUTO_INCREMENT NOT NULL,
    id_entrega        INT NOT NULL,
    peso_detectado_kg DECIMAL(10,3) NOT NULL,
    mensaje_alerta    VARCHAR(300)  NOT NULL,
    fecha_alerta      DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL,
    revisada          TINYINT DEFAULT 0 NOT NULL,
    CONSTRAINT pk_alerta PRIMARY KEY (id_alerta),
    CONSTRAINT uk_alerta_entrega UNIQUE (id_entrega),
    CONSTRAINT fk_ale_entrega FOREIGN KEY (id_entrega) REFERENCES entrega_residuo(id_entrega),
    CONSTRAINT ck_alerta_peso CHECK (peso_detectado_kg > 50)
) ENGINE=InnoDB;

CREATE TABLE producto_ecologico (
    id_producto       INT AUTO_INCREMENT NOT NULL,
    nombre_producto   VARCHAR(120) NOT NULL,
    costo_puntos      INT          NOT NULL,
    stock_disponible  INT          DEFAULT 0 NOT NULL,
    CONSTRAINT pk_prod_eco PRIMARY KEY (id_producto),
    CONSTRAINT ck_prod_eco CHECK (costo_puntos > 0 AND stock_disponible >= 0)
) ENGINE=InnoDB;

CREATE TABLE canje_puntos (
    id_canje          INT AUTO_INCREMENT NOT NULL,
    id_socio          INT NOT NULL,
    id_producto       INT NOT NULL,
    cantidad          INT NOT NULL,
    puntos_usados     INT DEFAULT 0 NOT NULL,
    fecha_canje       DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_canje PRIMARY KEY (id_canje),
    CONSTRAINT fk_can_socio FOREIGN KEY (id_socio) REFERENCES socio(id_socio),
    CONSTRAINT fk_can_prod FOREIGN KEY (id_producto) REFERENCES producto_ecologico(id_producto),
    CONSTRAINT ck_can_cant CHECK (cantidad > 0 AND puntos_usados >= 0)
) ENGINE=InnoDB;

CREATE TABLE planta_recicladora (
    id_planta          INT AUTO_INCREMENT NOT NULL,
    rut_empresa        VARCHAR(15)  NOT NULL,
    razon_social       VARCHAR(150) NOT NULL,
    contacto_comercial VARCHAR(120) NOT NULL,
    telefono           VARCHAR(25)  NOT NULL,
    CONSTRAINT pk_planta PRIMARY KEY (id_planta),
    CONSTRAINT uk_planta_rut UNIQUE (rut_empresa)
) ENGINE=InnoDB;

CREATE TABLE despacho_venta (
    id_despacho       INT AUTO_INCREMENT NOT NULL,
    id_planta         INT NOT NULL,
    id_acopio_origen  INT NOT NULL,
    nro_guia          VARCHAR(30) NOT NULL,
    fecha_retiro      DATETIME    NOT NULL,
    CONSTRAINT pk_despacho PRIMARY KEY (id_despacho),
    CONSTRAINT uk_desp_guia UNIQUE (nro_guia),
    CONSTRAINT fk_desp_planta FOREIGN KEY (id_planta) REFERENCES planta_recicladora(id_planta),
    CONSTRAINT fk_desp_acopio FOREIGN KEY (id_acopio_origen) REFERENCES punto_acopio(id_acopio)
) ENGINE=InnoDB;

CREATE TABLE detalle_despacho (
    id_despacho        INT NOT NULL,
    id_material        INT NOT NULL,
    kilos_vendidos     DECIMAL(10,3) NOT NULL,
    precio_acordado_kg DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_det_despacho PRIMARY KEY (id_despacho, id_material),
    CONSTRAINT fk_ddesp_desp FOREIGN KEY (id_despacho) REFERENCES despacho_venta(id_despacho),
    CONSTRAINT fk_ddesp_mat FOREIGN KEY (id_material) REFERENCES material(id_material),
    CONSTRAINT ck_ddesp_valores CHECK (kilos_vendidos > 0 AND precio_acordado_kg > 0)
) ENGINE=InnoDB;

CREATE VIEW vw_total_despachos AS
SELECT
    dv.id_despacho,
    dv.nro_guia,
    pr.razon_social,
    dv.fecha_retiro,
    COALESCE(SUM(dd.kilos_vendidos * dd.precio_acordado_kg), 0) AS monto_total_venta
FROM despacho_venta dv
INNER JOIN planta_recicladora pr ON dv.id_planta = pr.id_planta
LEFT JOIN detalle_despacho dd ON dv.id_despacho = dd.id_despacho
GROUP BY dv.id_despacho, dv.nro_guia, pr.razon_social, dv.fecha_retiro;

DELIMITER //

CREATE TRIGGER trg_validar_jerarquia
BEFORE INSERT ON punto_acopio
FOR EACH ROW
BEGIN
    DECLARE v_nivel_padre VARCHAR(25);
    DECLARE v_cant_central INT DEFAULT 0;

    IF NEW.nivel_jerarquia = 'SEDE_CENTRAL' THEN
        SELECT COUNT(*) INTO v_cant_central FROM punto_acopio WHERE nivel_jerarquia = 'SEDE_CENTRAL';
        IF NEW.id_acopio_padre IS NOT NULL OR v_cant_central > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sede central invalida';
        END IF;
    ELSE
        SELECT MAX(nivel_jerarquia) INTO v_nivel_padre FROM punto_acopio WHERE id_acopio = NEW.id_acopio_padre;
        IF v_nivel_padre IS NULL
           OR (NEW.nivel_jerarquia = 'CENTRO_ZONAL' AND v_nivel_padre <> 'SEDE_CENTRAL')
           OR (NEW.nivel_jerarquia = 'PUNTO_LIMPIO' AND v_nivel_padre <> 'CENTRO_ZONAL') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jerarquia de acopio invalida';
        END IF;
    END IF;
END//

CREATE TRIGGER trg_bloquear_cambio_jerarquia
BEFORE UPDATE ON punto_acopio
FOR EACH ROW
BEGIN
    IF NEW.nivel_jerarquia <> OLD.nivel_jerarquia
       OR COALESCE(NEW.id_acopio_padre, -1) <> COALESCE(OLD.id_acopio_padre, -1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se permite modificar la jerarquia';
    END IF;
END//

CREATE TRIGGER trg_validar_entrega
BEFORE INSERT ON entrega_residuo
FOR EACH ROW
BEGIN
    DECLARE v_nivel_acopio VARCHAR(25);
    DECLARE v_acopio_activo TINYINT;
    DECLARE v_monitor_activo TINYINT;
    DECLARE v_camp_inicio DATE;
    DECLARE v_camp_fin DATE;

    SELECT nivel_jerarquia, activo INTO v_nivel_acopio, v_acopio_activo
      FROM punto_acopio WHERE id_acopio = NEW.id_acopio;

    IF v_nivel_acopio IS NULL OR v_nivel_acopio <> 'PUNTO_LIMPIO' OR v_acopio_activo <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Entrega debe ser en PUNTO_LIMPIO activo';
    END IF;

    SELECT activo INTO v_monitor_activo FROM monitor WHERE id_monitor = NEW.id_monitor;
    IF v_monitor_activo IS NULL OR v_monitor_activo <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Monitor inactivo';
    END IF;

    IF NEW.id_campania IS NOT NULL THEN
        SELECT fecha_inicio, fecha_fin INTO v_camp_inicio, v_camp_fin
          FROM campania_contingencia WHERE id_campania = NEW.id_campania;
        IF v_camp_inicio IS NULL OR DATE(NEW.fecha_entrega) < v_camp_inicio OR DATE(NEW.fecha_entrega) > v_camp_fin THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fecha fuera de vigencia de campania';
        END IF;
    END IF;
END//

CREATE TRIGGER trg_calcular_puntos_y_alerta
BEFORE INSERT ON detalle_entrega
FOR EACH ROW
BEGIN
    DECLARE v_pts_kg INT;
    DECLARE v_id_socio INT;
    DECLARE v_factor_bono DECIMAL(4,2) DEFAULT 1.00;
    DECLARE v_puntos_calculados INT;
    DECLARE v_peso_total DECIMAL(10,3);
    DECLARE v_existe_alerta INT DEFAULT 0;

    SELECT puntos_por_kg INTO v_pts_kg FROM material WHERE id_material = NEW.id_material;

    SELECT e.id_socio, IFNULL(c.factor_bono_pts, 1.00)
      INTO v_id_socio, v_factor_bono
      FROM entrega_residuo e
      LEFT JOIN campania_contingencia c ON e.id_campania = c.id_campania
     WHERE e.id_entrega = NEW.id_entrega;

    SET v_puntos_calculados = ROUND(NEW.peso_kg * v_pts_kg * v_factor_bono);
    SET NEW.puntos_generados = v_puntos_calculados;

    UPDATE socio SET saldo_puntos = saldo_puntos + v_puntos_calculados WHERE id_socio = v_id_socio;

    SELECT COALESCE(SUM(peso_kg), 0) + NEW.peso_kg INTO v_peso_total
      FROM detalle_entrega WHERE id_entrega = NEW.id_entrega;

    SELECT COUNT(*) INTO v_existe_alerta FROM alerta_auditoria WHERE id_entrega = NEW.id_entrega;

    IF v_peso_total > 50 AND v_existe_alerta = 0 THEN
        INSERT INTO alerta_auditoria (id_entrega, peso_detectado_kg, mensaje_alerta)
        VALUES (NEW.id_entrega, v_peso_total, CONCAT('ALERTA: Entrega acumulada de ', v_peso_total, ' kg supera el umbral de 50 kg.'));
    END IF;
END//

CREATE TRIGGER trg_procesar_canje
BEFORE INSERT ON canje_puntos
FOR EACH ROW
BEGIN
    DECLARE v_costo INT;
    DECLARE v_total INT;

    IF NEW.cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cantidad invalida';
    END IF;

    SELECT costo_puntos INTO v_costo FROM producto_ecologico WHERE id_producto = NEW.id_producto FOR UPDATE;
    IF v_costo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Producto inexistente';
    END IF;

    SET v_total = v_costo * NEW.cantidad;

    UPDATE producto_ecologico
       SET stock_disponible = stock_disponible - NEW.cantidad
     WHERE id_producto = NEW.id_producto AND stock_disponible >= NEW.cantidad;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente';
    END IF;

    UPDATE socio
       SET saldo_puntos = saldo_puntos - v_total
     WHERE id_socio = NEW.id_socio AND saldo_puntos >= v_total;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Puntos insuficientes';
    END IF;

    SET NEW.puntos_usados = v_total;
END//

CREATE TRIGGER trg_validar_despacho_insert
BEFORE INSERT ON despacho_venta
FOR EACH ROW
BEGIN
    DECLARE v_nivel VARCHAR(25);
    SELECT nivel_jerarquia INTO v_nivel FROM punto_acopio WHERE id_acopio = NEW.id_acopio_origen;
    IF v_nivel IS NULL OR v_nivel <> 'SEDE_CENTRAL' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Origen debe ser SEDE_CENTRAL';
    END IF;
END//

CREATE TRIGGER trg_validar_despacho_update
BEFORE UPDATE ON despacho_venta
FOR EACH ROW
BEGIN
    DECLARE v_nivel VARCHAR(25);
    SELECT nivel_jerarquia INTO v_nivel FROM punto_acopio WHERE id_acopio = NEW.id_acopio_origen;
    IF v_nivel IS NULL OR v_nivel <> 'SEDE_CENTRAL' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Origen debe ser SEDE_CENTRAL';
    END IF;
END//

DELIMITER ;

INSERT INTO comuna (nombre_comuna, sector_rm) VALUES
('La Granja', 'SUR'),
('La Florida', 'SUR'),
('San Joaquín', 'SUR'),
('Puente Alto', 'SUR');

INSERT INTO punto_acopio (id_acopio_padre, id_comuna, codigo_punto, nombre_punto, nivel_jerarquia, direccion, capacidad_max_kg) VALUES
(NULL, 1, 'SC-01', 'Planta Central EcoBarrio La Granja', 'SEDE_CENTRAL', 'Av. Santa Rosa 8450', 25000.00);

INSERT INTO punto_acopio (id_acopio_padre, id_comuna, codigo_punto, nombre_punto, nivel_jerarquia, direccion, capacidad_max_kg) VALUES
(1, 1, 'CZ-01', 'Centro Zonal Sur-Poniente',          'CENTRO_ZONAL', 'Av. Linares 0412',        6000.00),
(1, 2, 'CZ-02', 'Centro Zonal La Florida Cordillera', 'CENTRO_ZONAL', 'Av. Vicuña Mackenna 9100',7500.00);

INSERT INTO punto_acopio (id_acopio_padre, id_comuna, codigo_punto, nombre_punto, nivel_jerarquia, direccion, capacidad_max_kg) VALUES
(2, 1, 'PL-01', 'Punto Limpio Villa Brasilia',        'PUNTO_LIMPIO', 'Pasaje Río Negro 1120',   1200.00),
(2, 3, 'PL-02', 'Punto Limpio Plaza San Joaquín',     'PUNTO_LIMPIO', 'Carlos Valdovinos 2890',  1500.00),
(3, 2, 'PL-03', 'Punto Limpio Parque Walker Martínez','PUNTO_LIMPIO', 'Walker Martínez 1840',    1800.00);

INSERT INTO socio (id_comuna, rut, nombre_razon, tipo_socio, telefono, correo, direccion) VALUES
(1, '16.482.910-3', 'Camila Andrea Soto Muñoz',        'VECINO',         '+56987451230', 'camila.soto@gmail.com',     'Los Aromos 452'),
(1, '76.891.230-K', 'Junta de Vecinos Villa Brasilia', 'JUNTA_VECINOS',  '+56965412398', 'jjvv.brasilia@gmail.com',   'Av. Coronel 1290'),
(2, '14.920.311-8', 'Rodrigo Esteban Pérez Vera',      'VECINO',         '+56974125896', 'rperez.florida@gmail.com',  'El Ulmo 789'),
(3, '77.123.456-2', 'Minimarket El Sol de San Joaquín','COMERCIO_LOCAL', '+56951234789', 'contacto@minimarketsol.cl', 'Santa Elena 3410');

INSERT INTO monitor (id_acopio, rut, nombre_completo, telefono) VALUES
(4, '18.345.678-9', 'Matías Ignacio Rojas Silva',   '+56991234567'),
(5, '19.876.543-2', 'Valentina Paz Contreras Díaz', '+56982345678'),
(6, '17.654.321-0', 'Sebastián Andrés Mora Tapia',  '+56973456789');

INSERT INTO categoria_material (nombre_categoria, descripcion) VALUES
('Plásticos', 'Envases rígidos y flexibles clasificados por tipo de resina'),
('Cartones y Papeles', 'Cartón corrugado limpio, papel blanco y Kraft'),
('Metales', 'Latas de aluminio, chatarra ferrosa y cobre'),
('Electrónicos Menores', 'Residuos de aparatos eléctricos y electrónicos (RAEE)'),
('Vidrios', 'Envases de vidrio reciclable');

INSERT INTO material (id_categoria, codigo_material, nombre_material, puntos_por_kg, precio_ref_venta_kg, ficha_tecnica_json) VALUES
(1, 'MAT-PET1', 'Botellas PET Transparente', 15, 320.00,
 '{"polimero": "PET-1", "nivel_limpieza": "Enjuagado sin restos orgánicos", "retiro_etiquetas": true, "aplastado_obligatorio": true}'),
(1, 'MAT-HDPE', 'Plástico HDPE Envases Detergente', 12, 280.00,
 '{"polimero": "HDPE-2", "nivel_limpieza": "Sin residuos químicos", "retiro_etiquetas": false, "colores_aceptados": ["blanco", "azul", "verde"]}'),
(2, 'MAT-CART', 'Cartón Corrugado Seco', 8, 140.00,
 '{"humedad_maxima_pct": 10, "libre_de_grasa": true, "desarmado_y_enfardado": true}'),
(3, 'MAT-ALUM', 'Latas de Aluminio Compactadas', 30, 1150.00,
 '{"aleacion": "Aluminio 3004", "libre_de_liquidos": true, "acepta_aplastado": true}'),
(4, 'MAT-RAEE', 'Placas y Cables Electrónicos Menores', 45, 2400.00,
 '{"estado_bateria": "Retirada previamente", "componentes_peligrosos": ["condensadores", "litio"], "voltaje_maximo_v": 24, "requiere_aislamiento": true}'),
(5, 'MAT-VID', 'Botellas de Vidrio', 5, 90.00,
 '{"sin_tapas": true, "nivel_limpieza": "Sin residuos organicos"}');

INSERT INTO campania_contingencia (nombre_campania, tipo_emergencia, fecha_inicio, fecha_fin, factor_bono_pts, descripcion) VALUES
('Operativo Limpieza Post-Temporal Invierno 2026', 'TEMPORAL_CLIMATICO', '2026-06-15', '2026-07-15', 1.50,
 'Recolección extraordinaria de cartones, plásticos y RAEE dañados tras sistema frontal en comunas del sector sur.');

INSERT INTO entrega_residuo (id_socio, id_acopio, id_monitor, id_campania, fecha_entrega, observacion) VALUES
(1, 4, 1, NULL, '2026-05-10 10:30:00', 'Entrega domiciliaria semanal limpia'),
(3, 6, 3, NULL, '2026-05-12 15:45:00', 'Botellas y latas clasificadas'),
(4, 5, 2, NULL, '2026-05-18 11:20:00', 'Descarte masivo de embalajes de bodega'),
(2, 4, 1, 1,    '2026-06-20 09:15:00', 'Acopio comunitario operativo post-temporal');

INSERT INTO detalle_entrega (id_entrega, id_material, peso_kg) VALUES
(1, 1, 12.500),
(1, 4, 4.200),
(2, 2, 18.000),
(3, 3, 68.500),
(3, 1, 14.000),
(4, 5, 22.000);

INSERT INTO producto_ecologico (nombre_producto, costo_puntos, stock_disponible) VALUES
('Compostera Domiciliaria 40L', 1200, 15),
('Set de Bolsas Reutilizables Yute', 250, 50),
('Kit Huerta Urbana Semillas Nativas', 400, 30);

INSERT INTO canje_puntos (id_socio, id_producto, cantidad) VALUES
(1, 2, 1);

INSERT INTO planta_recicladora (rut_empresa, razon_social, contacto_comercial, telefono) VALUES
('96.789.450-1', 'Reciclajes Industriales del Pacífico S.A.', 'Fernanda Valdés', '+56224567890'),
('76.543.210-8', 'Recuperadora Metálica y RAEE Chile Ltda.',  'Carlos Bustamante', '+56229876543');

INSERT INTO despacho_venta (id_planta, id_acopio_origen, nro_guia, fecha_retiro) VALUES
(1, 1, 'GD-2026-001', '2026-05-25 14:00:00'),
(2, 1, 'GD-2026-002', '2026-06-28 16:30:00');

INSERT INTO detalle_despacho (id_despacho, id_material, kilos_vendidos, precio_acordado_kg) VALUES
(1, 1, 26.500, 320.00),
(1, 3, 68.500, 140.00),
(2, 4, 4.200, 1150.00),
(2, 5, 22.000, 2400.00);

DROP ROLE IF EXISTS 'administrador_cooperativa', 'monitor_terreno';
CREATE ROLE 'administrador_cooperativa', 'monitor_terreno';

GRANT ALL PRIVILEGES ON ecobarrio_circular.* TO 'administrador_cooperativa';

GRANT SELECT ON ecobarrio_circular.material TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.categoria_material TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.punto_acopio TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.socio TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.monitor TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.campania_contingencia TO 'monitor_terreno';
GRANT INSERT ON ecobarrio_circular.entrega_residuo TO 'monitor_terreno';
GRANT INSERT ON ecobarrio_circular.detalle_entrega TO 'monitor_terreno';

DROP USER IF EXISTS 'admin_ebc'@'localhost', 'monitor_ebc'@'localhost';
CREATE USER 'admin_ebc'@'localhost' IDENTIFIED BY 'AdminEBC_2026!';
CREATE USER 'monitor_ebc'@'localhost' IDENTIFIED BY 'MonitorEBC_2026!';

GRANT 'administrador_cooperativa' TO 'admin_ebc'@'localhost';
GRANT 'monitor_terreno' TO 'monitor_ebc'@'localhost';
SET DEFAULT ROLE ALL TO 'admin_ebc'@'localhost', 'monitor_ebc'@'localhost';
FLUSH PRIVILEGES;

WITH RECURSIVE jerarquia_acopio AS (
    SELECT id_acopio, id_acopio_padre, codigo_punto, nombre_punto, nivel_jerarquia,
           0 AS profundidad,
           CAST(nombre_punto AS CHAR(500)) AS ruta_trazabilidad
      FROM punto_acopio
     WHERE id_acopio_padre IS NULL
    UNION ALL
    SELECT p.id_acopio, p.id_acopio_padre, p.codigo_punto, p.nombre_punto, p.nivel_jerarquia,
           j.profundidad + 1,
           CONCAT(j.ruta_trazabilidad, ' -> ', p.nombre_punto)
      FROM punto_acopio p
      INNER JOIN jerarquia_acopio j ON p.id_acopio_padre = j.id_acopio
)
SELECT codigo_punto, nivel_jerarquia, profundidad, ruta_trazabilidad
  FROM jerarquia_acopio
 ORDER BY profundidad, codigo_punto;

SELECT codigo_material,
       nombre_material,
       puntos_por_kg,
       JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica_json, '$.polimero')) AS tipo_polimero,
       JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica_json, '$.nivel_limpieza')) AS condicion_limpieza,
       JSON_EXTRACT(ficha_tecnica_json, '$.componentes_peligrosos') AS riesgo_raee
  FROM material;

SELECT c.nombre_comuna,
       pa.nombre_punto,
       COUNT(DISTINCT e.id_entrega) AS total_entregas,
       SUM(de.peso_kg) AS total_kilos_reciclados,
       SUM(de.puntos_generados) AS total_puntos_otorgados
  FROM detalle_entrega de
  INNER JOIN entrega_residuo e ON de.id_entrega = e.id_entrega
  INNER JOIN punto_acopio pa ON e.id_acopio = pa.id_acopio
  INNER JOIN comuna c ON pa.id_comuna = c.id_comuna
 GROUP BY c.nombre_comuna, pa.nombre_punto
HAVING SUM(de.peso_kg) > 10
 ORDER BY total_kilos_reciclados DESC;

SELECT s.rut, s.nombre_razon, s.tipo_socio, s.saldo_puntos
  FROM socio s
 ORDER BY s.saldo_puntos DESC;

SELECT a.id_alerta,
       a.id_entrega,
       s.nombre_razon,
       a.peso_detectado_kg,
       a.mensaje_alerta,
       a.fecha_alerta
  FROM alerta_auditoria a
 INNER JOIN entrega_residuo e ON a.id_entrega = e.id_entrega
 INNER JOIN socio s ON e.id_socio = s.id_socio;

SELECT * FROM vw_total_despachos;

SELECT id_entrega,
       SUM(peso_kg) AS peso_total_kg,
       SUM(puntos_generados) AS puntos_totales
  FROM detalle_entrega
 GROUP BY id_entrega;
