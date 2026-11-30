-- =============================================================================
-- EvenTix: estructura de la base de datos (MySQL 8, utf8mb4)
--
-- Generado desde backend/prisma/schema.prisma, sin conectarse a ninguna base:
--   cd backend
--   npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script
--
-- El origen de verdad es schema.prisma: si cambia, vuelve a generar este archivo.
-- Uso en una base vacía:
--   CREATE DATABASE eventix CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--   mysql -u <usuario> -p eventix < database/schema.sql
-- =============================================================================

-- CreateTable
CREATE TABLE `Usuario` (
    `id` VARCHAR(191) NOT NULL,
    `email` VARCHAR(191) NOT NULL,
    `passwordHash` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `apellido` VARCHAR(191) NULL,
    `nombreProductora` VARCHAR(191) NULL,
    `telefono` VARCHAR(191) NULL,
    `documento` VARCHAR(191) NULL,
    `fechaNac` DATETIME(3) NULL,
    `fotoUrl` VARCHAR(191) NULL,
    `fotoPublicId` VARCHAR(191) NULL,
    `preferencias` JSON NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `eliminadoAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `Usuario_email_key`(`email`),
    UNIQUE INDEX `Usuario_telefono_key`(`telefono`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `IdentidadUsuario` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `nombresLegales` VARCHAR(191) NOT NULL,
    `apellidosLegales` VARCHAR(191) NOT NULL,
    `documentType` VARCHAR(20) NOT NULL,
    `documentCountry` VARCHAR(2) NOT NULL,
    `documentMask` VARCHAR(32) NOT NULL,
    `tieneComplemento` BOOLEAN NOT NULL DEFAULT false,
    `identityHmac` VARCHAR(64) NOT NULL,
    `identityKeyVersion` INTEGER NOT NULL,
    `suffixHmac` VARCHAR(64) NOT NULL,
    `suffixKeyVersion` INTEGER NOT NULL,
    `consentAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `IdentidadUsuario_usuarioId_key`(`usuarioId`),
    INDEX `IdentidadUsuario_suffixHmac_suffixKeyVersion_idx`(`suffixHmac`, `suffixKeyVersion`),
    UNIQUE INDEX `IdentidadUsuario_identityHmac_identityKeyVersion_key`(`identityHmac`, `identityKeyVersion`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `AuditoriaIdentidad` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `accion` VARCHAR(40) NOT NULL,
    `detalle` VARCHAR(500) NULL,
    `actorId` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `AuditoriaIdentidad_usuarioId_createdAt_idx`(`usuarioId`, `createdAt`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `InvitacionUsuario` (
    `id` VARCHAR(191) NOT NULL,
    `email` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `apellido` VARCHAR(191) NULL,
    `telefono` VARCHAR(191) NULL,
    `role` ENUM('ADMIN', 'ORGANIZADOR', 'CLIENTE', 'JEFE_NEGOCIO', 'AYUDANTE', 'ENCARGADO_ACCESO', 'RECARGADOR', 'DEVOLUCIONES') NOT NULL,
    `tokenHash` VARCHAR(191) NOT NULL,
    `expiresAt` DATETIME(3) NOT NULL,
    `estado` ENUM('PENDIENTE', 'ACEPTADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    `creadoPorId` VARCHAR(191) NOT NULL,
    `aceptadaAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `InvitacionUsuario_tokenHash_key`(`tokenHash`),
    INDEX `InvitacionUsuario_email_estado_idx`(`email`, `estado`),
    INDEX `InvitacionUsuario_creadoPorId_fkey`(`creadoPorId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `UsuarioRol` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `role` ENUM('ADMIN', 'ORGANIZADOR', 'CLIENTE', 'JEFE_NEGOCIO', 'AYUDANTE', 'ENCARGADO_ACCESO', 'RECARGADOR', 'DEVOLUCIONES') NOT NULL,

    UNIQUE INDEX `UsuarioRol_usuarioId_role_key`(`usuarioId`, `role`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `PasswordResetToken` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `tokenHash` VARCHAR(191) NOT NULL,
    `expiresAt` DATETIME(3) NOT NULL,
    `used` BOOLEAN NOT NULL DEFAULT false,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `PasswordResetToken_tokenHash_key`(`tokenHash`),
    INDEX `PasswordResetToken_usuarioId_fkey`(`usuarioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `StaffEvento` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `role` ENUM('ADMIN', 'ORGANIZADOR', 'CLIENTE', 'JEFE_NEGOCIO', 'AYUDANTE', 'ENCARGADO_ACCESO', 'RECARGADOR', 'DEVOLUCIONES') NOT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `StaffEvento_eventoId_fkey`(`eventoId`),
    UNIQUE INDEX `StaffEvento_usuarioId_eventoId_role_key`(`usuarioId`, `eventoId`, `role`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SolicitudEvento` (
    `reembolsoHoras` INTEGER NOT NULL DEFAULT 48,
    `id` VARCHAR(191) NOT NULL,
    `organizadorId` VARCHAR(191) NOT NULL,
    `nombreEvento` VARCHAR(191) NOT NULL,
    `descripcion` TEXT NOT NULL,
    `ubicacion` VARCHAR(191) NOT NULL,
    `ubicacionUrl` VARCHAR(500) NULL,
    `capacidad` INTEGER NULL,
    `empresa` VARCHAR(191) NULL,
    `fechaInicio` DATE NOT NULL,
    `fechaFin` DATE NULL,
    `horaInicio` VARCHAR(5) NOT NULL,
    `horaFin` VARCHAR(5) NOT NULL,
    `mapaUrl` VARCHAR(191) NULL,
    `mapaNombre` VARCHAR(191) NULL,
    `spotifyUrl` VARCHAR(500) NULL,
    `estado` ENUM('PENDIENTE', 'APROBADA', 'RECHAZADA', 'EVENTO_CREADO') NOT NULL DEFAULT 'PENDIENTE',
    `observaciones` TEXT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `SolicitudEvento_organizadorId_fkey`(`organizadorId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `CategoriaEvento` (
    `id` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `slug` VARCHAR(191) NOT NULL,
    `esMusical` BOOLEAN NOT NULL DEFAULT false,
    `orden` INTEGER NOT NULL DEFAULT 0,
    `activa` BOOLEAN NOT NULL DEFAULT true,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `CategoriaEvento_nombre_key`(`nombre`),
    UNIQUE INDEX `CategoriaEvento_slug_key`(`slug`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `EventoCategoriaEvento` (
    `eventoId` VARCHAR(191) NOT NULL,
    `categoriaEventoId` VARCHAR(191) NOT NULL,

    INDEX `EventoCategoriaEvento_categoriaEventoId_idx`(`categoriaEventoId`),
    PRIMARY KEY (`eventoId`, `categoriaEventoId`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SolicitudCategoriaEvento` (
    `solicitudId` VARCHAR(191) NOT NULL,
    `categoriaEventoId` VARCHAR(191) NOT NULL,

    INDEX `SolicitudCategoriaEvento_categoriaEventoId_idx`(`categoriaEventoId`),
    PRIMARY KEY (`solicitudId`, `categoriaEventoId`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Evento` (
    `reembolsoHoras` INTEGER NOT NULL DEFAULT 48,
    `id` VARCHAR(191) NOT NULL,
    `solicitudId` VARCHAR(191) NULL,
    `organizadorId` VARCHAR(191) NOT NULL,
    `titulo` VARCHAR(191) NOT NULL,
    `descripcion` TEXT NOT NULL,
    `fotoUrl` VARCHAR(191) NULL,
    `fotoPublicId` VARCHAR(191) NULL,
    `ubicacion` VARCHAR(191) NOT NULL,
    `ubicacionUrl` VARCHAR(500) NULL,
    `servicios` JSON NULL,
    `cronograma` JSON NULL,
    `tipoAcceso` ENUM('QR_DIGITAL', 'MANILLA', 'AMBOS') NOT NULL DEFAULT 'QR_DIGITAL',
    `estado` ENUM('BORRADOR', 'PUBLICADO', 'FINALIZADO', 'CANCELADO') NOT NULL DEFAULT 'BORRADOR',
    `mapaUrl` VARCHAR(191) NULL,
    `capacidad` INTEGER NULL,
    `puntoRetiroManilla` VARCHAR(191) NULL,
    `horarioRetiroManilla` VARCHAR(191) NULL,
    `qrPagoUrl` VARCHAR(500) NULL,
    `qrPagoPublicId` VARCHAR(191) NULL,
    `instruccionesPago` TEXT NULL,
    `spotifyUrl` VARCHAR(500) NULL,
    `permiteTransferencias` BOOLEAN NOT NULL DEFAULT true,
    `transferenciaHasta` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `Evento_solicitudId_key`(`solicitudId`),
    INDEX `Evento_organizadorId_fkey`(`organizadorId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `FechaEvento` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `fecha` DATE NOT NULL,
    `horaInicio` VARCHAR(5) NOT NULL,
    `horaFin` VARCHAR(5) NOT NULL,

    UNIQUE INDEX `FechaEvento_eventoId_fecha_key`(`eventoId`, `fecha`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `CategoriaEntrada` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `precio` DECIMAL(10, 2) NOT NULL,
    `descuento` INTEGER NOT NULL DEFAULT 0,
    `beneficios` JSON NULL,
    `cupo` INTEGER NOT NULL,

    INDEX `CategoriaEntrada_eventoId_fkey`(`eventoId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `CategoriaFecha` (
    `id` VARCHAR(191) NOT NULL,
    `categoriaId` VARCHAR(191) NOT NULL,
    `fechaId` VARCHAR(191) NOT NULL,
    `disponible` BOOLEAN NOT NULL DEFAULT true,

    INDEX `CategoriaFecha_fechaId_fkey`(`fechaId`),
    UNIQUE INDEX `CategoriaFecha_categoriaId_fechaId_key`(`categoriaId`, `fechaId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `MapaHistorial` (
    `id` VARCHAR(191) NOT NULL,
    `solicitudId` VARCHAR(191) NULL,
    `eventoId` VARCHAR(191) NULL,
    `mapaUrl` VARCHAR(191) NOT NULL,
    `mapaNombre` VARCHAR(191) NULL,
    `tipo` ENUM('CREACION', 'ACTUALIZACION') NOT NULL,
    `nota` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `MapaHistorial_eventoId_fkey`(`eventoId`),
    INDEX `MapaHistorial_solicitudId_fkey`(`solicitudId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `TicketPool` (
    `id` VARCHAR(191) NOT NULL,
    `categoriaId` VARCHAR(191) NOT NULL,
    `codigoQr` VARCHAR(191) NOT NULL,
    `codigo` VARCHAR(191) NOT NULL,
    `estado` VARCHAR(191) NOT NULL DEFAULT 'GENERADO',
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `TicketPool_codigoQr_key`(`codigoQr`),
    UNIQUE INDEX `TicketPool_codigo_key`(`codigo`),
    INDEX `TicketPool_categoriaId_fkey`(`categoriaId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `CompraEntrada` (
    `reembolsoHasta` DATETIME(3) NULL,
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `estado` ENUM('PENDIENTE', 'APROBADA', 'RECHAZADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    `montoTotal` DECIMAL(12, 2) NOT NULL,
    `comprobanteUrl` VARCHAR(191) NULL,
    `observaciones` TEXT NULL,
    `revisadoPorId` VARCHAR(191) NULL,
    `revisadoAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `CompraEntrada_eventoId_fkey`(`eventoId`),
    INDEX `CompraEntrada_usuarioId_fkey`(`usuarioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `CompraEntradaItem` (
    `id` VARCHAR(191) NOT NULL,
    `compraId` VARCHAR(191) NOT NULL,
    `categoriaId` VARCHAR(191) NOT NULL,
    `fechaId` VARCHAR(191) NULL,
    `cantidad` INTEGER NOT NULL DEFAULT 1,
    `precioUnit` DECIMAL(10, 2) NOT NULL,
    `paraNombre` VARCHAR(191) NULL,
    `paraEmail` VARCHAR(191) NULL,
    `paraTelefono` VARCHAR(191) NULL,
    `entradaId` VARCHAR(191) NULL,

    UNIQUE INDEX `CompraEntradaItem_entradaId_key`(`entradaId`),
    INDEX `CompraEntradaItem_categoriaId_fkey`(`categoriaId`),
    INDEX `CompraEntradaItem_compraId_fkey`(`compraId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `PagoQR` (
    `id` VARCHAR(191) NOT NULL,
    `compraId` VARCHAR(191) NOT NULL,
    `referencia` VARCHAR(191) NULL,
    `comprobanteUrl` VARCHAR(191) NULL,
    `monto` DECIMAL(12, 2) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `PagoQR_compraId_key`(`compraId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Entrada` (
    `id` VARCHAR(191) NOT NULL,
    `compraId` VARCHAR(191) NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `categoriaId` VARCHAR(191) NOT NULL,
    `fechaId` VARCHAR(191) NULL,
    `titularId` VARCHAR(191) NULL,
    `ticketPoolId` VARCHAR(191) NULL,
    `codigoQr` VARCHAR(191) NOT NULL,
    `codigo` VARCHAR(191) NOT NULL,
    `estado` ENUM('GENERADA', 'ASIGNADA', 'USADA', 'REEMBOLSADA', 'ANULADA') NOT NULL DEFAULT 'GENERADA',
    `titularEstado` ENUM('SIN_ASIGNAR', 'INVITACION_PENDIENTE', 'ASIGNADA', 'CANCELADA', 'REVOCADA') NOT NULL DEFAULT 'SIN_ASIGNAR',
    `tokenVersion` INTEGER NOT NULL DEFAULT 1,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `Entrada_ticketPoolId_key`(`ticketPoolId`),
    UNIQUE INDEX `Entrada_codigoQr_key`(`codigoQr`),
    UNIQUE INDEX `Entrada_codigo_key`(`codigo`),
    INDEX `Entrada_categoriaId_fkey`(`categoriaId`),
    INDEX `Entrada_compraId_fkey`(`compraId`),
    INDEX `Entrada_eventoId_fkey`(`eventoId`),
    INDEX `Entrada_fechaId_fkey`(`fechaId`),
    INDEX `Entrada_titularId_fkey`(`titularId`),
    INDEX `Entrada_titularEstado_idx`(`titularEstado`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `AsignacionEntrada` (
    `id` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NOT NULL,
    `remitenteId` VARCHAR(191) NOT NULL,
    `destinatarioEmail` VARCHAR(191) NOT NULL,
    `destinatarioId` VARCHAR(191) NULL,
    `tokenHash` VARCHAR(191) NULL,
    `tipo` ENUM('INVITACION', 'TRANSFERENCIA') NOT NULL DEFAULT 'INVITACION',
    `estado` ENUM('PENDIENTE', 'ACEPTADA', 'RECHAZADA', 'CANCELADA', 'EXPIRADA') NOT NULL DEFAULT 'PENDIENTE',
    `expiresAt` DATETIME(3) NULL,
    `acceptedAt` DATETIME(3) NULL,
    `cancelledAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `AsignacionEntrada_tokenHash_key`(`tokenHash`),
    INDEX `AsignacionEntrada_entradaId_estado_idx`(`entradaId`, `estado`),
    INDEX `AsignacionEntrada_destinatarioEmail_estado_idx`(`destinatarioEmail`, `estado`),
    INDEX `AsignacionEntrada_destinatarioId_estado_idx`(`destinatarioId`, `estado`),
    INDEX `AsignacionEntrada_remitenteId_fkey`(`remitenteId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `VerificacionIdentidadIntento` (
    `id` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `encargadoId` VARCHAR(191) NULL,
    `coincidio` BOOLEAN NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `VerificacionIdentidadIntento_entradaId_createdAt_idx`(`entradaId`, `createdAt`),
    INDEX `VerificacionIdentidadIntento_eventoId_createdAt_idx`(`eventoId`, `createdAt`),
    INDEX `VerificacionIdentidadIntento_encargadoId_idx`(`encargadoId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `ReembolsoEntrada` (
    `id` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `motivo` TEXT NULL,
    `estado` ENUM('SOLICITADO', 'APROBADO', 'RECHAZADO', 'PAGADO') NOT NULL DEFAULT 'SOLICITADO',
    `monto` DECIMAL(12, 2) NULL,
    `evidenciaUrl` VARCHAR(191) NULL,
    `pagadoAt` DATETIME(3) NULL,
    `pagadoPorId` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `ReembolsoEntrada_entradaId_key`(`entradaId`),
    INDEX `ReembolsoEntrada_usuarioId_fkey`(`usuarioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Credencial` (
    `id` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NOT NULL,
    `codigoQr` VARCHAR(191) NOT NULL,
    `version` INTEGER NOT NULL DEFAULT 1,
    `activa` BOOLEAN NOT NULL DEFAULT true,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `Credencial_entradaId_key`(`entradaId`),
    UNIQUE INDEX `Credencial_codigoQr_key`(`codigoQr`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Manilla` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NULL,
    `credencialId` VARCHAR(191) NULL,
    `codigoFisico` VARCHAR(191) NOT NULL,
    `vinculada` BOOLEAN NOT NULL DEFAULT false,
    `vinculadaAt` DATETIME(3) NULL,
    `puntoRetiroId` VARCHAR(191) NULL,
    `entregadaPorId` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `Manilla_entradaId_key`(`entradaId`),
    UNIQUE INDEX `Manilla_credencialId_key`(`credencialId`),
    INDEX `Manilla_entregadaPorId_fkey`(`entregadaPorId`),
    INDEX `Manilla_puntoRetiroId_fkey`(`puntoRetiroId`),
    UNIQUE INDEX `Manilla_eventoId_codigoFisico_key`(`eventoId`, `codigoFisico`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `PuntoRetiroManilla` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `ubicacion` VARCHAR(191) NULL,
    `horario` VARCHAR(191) NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,

    INDEX `PuntoRetiroManilla_eventoId_fkey`(`eventoId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SupervisorPuntoRetiro` (
    `id` VARCHAR(191) NOT NULL,
    `puntoRetiroId` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `SupervisorPuntoRetiro_usuarioId_fkey`(`usuarioId`),
    UNIQUE INDEX `SupervisorPuntoRetiro_puntoRetiroId_usuarioId_key`(`puntoRetiroId`, `usuarioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `AccesoEvento` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NOT NULL,
    `fechaId` VARCHAR(191) NULL,
    `encargadoId` VARCHAR(191) NULL,
    `tipo` ENUM('INGRESO', 'SALIDA', 'REINGRESO') NOT NULL,
    `fotoIngresoUrl` VARCHAR(191) NULL,
    `verificacionIdentidad` BOOLEAN NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `AccesoEvento_encargadoId_fkey`(`encargadoId`),
    INDEX `AccesoEvento_entradaId_fkey`(`entradaId`),
    INDEX `AccesoEvento_eventoId_fkey`(`eventoId`),
    INDEX `AccesoEvento_fechaId_fkey`(`fechaId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `AccesoRechazo` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `entradaId` VARCHAR(191) NOT NULL,
    `fechaId` VARCHAR(191) NULL,
    `encargadoId` VARCHAR(191) NULL,
    `sentido` VARCHAR(10) NOT NULL,
    `motivo` VARCHAR(300) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `AccesoRechazo_eventoId_fechaId_idx`(`eventoId`, `fechaId`),
    INDEX `AccesoRechazo_entradaId_idx`(`entradaId`),
    INDEX `AccesoRechazo_encargadoId_idx`(`encargadoId`),
    INDEX `AccesoRechazo_fechaId_fkey`(`fechaId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SaldoEvento` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `saldo` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `SaldoEvento_eventoId_fkey`(`eventoId`),
    UNIQUE INDEX `SaldoEvento_usuarioId_eventoId_key`(`usuarioId`, `eventoId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `TransaccionSaldo` (
    `id` VARCHAR(191) NOT NULL,
    `saldoEventoId` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `operadorId` VARCHAR(191) NULL,
    `tipo` ENUM('RECARGA', 'COMPRA_PRODUCTO', 'DEVOLUCION', 'AJUSTE') NOT NULL,
    `monto` DECIMAL(12, 2) NOT NULL,
    `saldoResultante` DECIMAL(12, 2) NOT NULL,
    `estado` ENUM('COMPLETADA', 'PENDIENTE', 'ANULADA', 'ERROR') NOT NULL DEFAULT 'COMPLETADA',
    `nota` VARCHAR(191) NULL,
    `ventaId` VARCHAR(191) NULL,
    `evidenciaUrl` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `TransaccionSaldo_eventoId_fkey`(`eventoId`),
    INDEX `TransaccionSaldo_operadorId_fkey`(`operadorId`),
    INDEX `TransaccionSaldo_saldoEventoId_fkey`(`saldoEventoId`),
    INDEX `TransaccionSaldo_usuarioId_fkey`(`usuarioId`),
    INDEX `TransaccionSaldo_ventaId_fkey`(`ventaId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `IncidenciaRecarga` (
    `id` VARCHAR(191) NOT NULL,
    `transaccionId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `recargadorId` VARCHAR(191) NOT NULL,
    `tipo` ENUM('MONTO_INCORRECTO', 'CLIENTE_EQUIVOCADO', 'RECARGA_DUPLICADA', 'NO_SE_REFLEJA', 'OTRO') NOT NULL,
    `descripcion` VARCHAR(500) NOT NULL,
    `estado` ENUM('ABIERTA', 'RESUELTA') NOT NULL DEFAULT 'ABIERTA',
    `resolucion` VARCHAR(500) NULL,
    `resueltaPorId` VARCHAR(191) NULL,
    `resueltaAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `IncidenciaRecarga_transaccionId_idx`(`transaccionId`),
    INDEX `IncidenciaRecarga_eventoId_idx`(`eventoId`),
    INDEX `IncidenciaRecarga_recargadorId_idx`(`recargadorId`),
    INDEX `IncidenciaRecarga_resueltaPorId_idx`(`resueltaPorId`),
    INDEX `IncidenciaRecarga_estado_idx`(`estado`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Negocio` (
    `id` VARCHAR(191) NOT NULL,
    `duenoId` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `descripcion` TEXT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,
    `ciudad` VARCHAR(191) NULL,
    `direccion` VARCHAR(191) NULL,
    `emailContacto` VARCHAR(191) NULL,
    `logoPublicId` VARCHAR(191) NULL,
    `logoUrl` VARCHAR(191) NULL,
    `matriculaComercio` VARCHAR(191) NULL,
    `nit` VARCHAR(191) NULL,
    `razonSocial` VARCHAR(191) NULL,
    `representanteDocumento` VARCHAR(191) NULL,
    `representanteNombre` VARCHAR(191) NULL,
    `rubro` ENUM('COMIDA', 'BEBIDAS', 'POSTRES_SNACKS', 'MERCHANDISING', 'ARTESANIA', 'SERVICIOS', 'OTRO') NULL,
    `telefono` VARCHAR(191) NULL,
    `tipoSociedad` ENUM('PERSONA_NATURAL', 'UNIPERSONAL', 'SRL', 'SA', 'COOPERATIVA', 'OTRO') NULL,
    `eventoId` VARCHAR(191) NULL,

    UNIQUE INDEX `Negocio_duenoId_key`(`duenoId`),
    UNIQUE INDEX `Negocio_nit_key`(`nit`),
    INDEX `Negocio_eventoId_fkey`(`eventoId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SolicitudNegocio` (
    `id` VARCHAR(191) NOT NULL,
    `negocioId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `estado` ENUM('PENDIENTE', 'ACEPTADA', 'RECHAZADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    `mensaje` TEXT NULL,
    `respuesta` TEXT NULL,
    `respondidoPorId` VARCHAR(191) NULL,
    `respondidoAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `SolicitudNegocio_eventoId_estado_idx`(`eventoId`, `estado`),
    INDEX `SolicitudNegocio_negocioId_eventoId_idx`(`negocioId`, `eventoId`),
    INDEX `SolicitudNegocio_respondidoPorId_idx`(`respondidoPorId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Producto` (
    `id` VARCHAR(191) NOT NULL,
    `negocioId` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NOT NULL,
    `precio` DECIMAL(10, 2) NOT NULL,
    `descripcion` VARCHAR(500) NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,
    `categoria` ENUM('COMIDA', 'BEBIDA', 'SNACK', 'POSTRE', 'MERCHANDISING', 'OTRO') NOT NULL DEFAULT 'OTRO',
    `fotoPublicId` VARCHAR(191) NULL,
    `fotoUrl` VARCHAR(191) NULL,
    `stock` INTEGER NULL,

    INDEX `Producto_negocioId_fkey`(`negocioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `RolNegocio` (
    `id` VARCHAR(191) NOT NULL,
    `negocioId` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(50) NOT NULL,
    `descripcion` VARCHAR(255) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `RolNegocio_negocioId_nombre_key`(`negocioId`, `nombre`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `AyudanteNegocio` (
    `id` VARCHAR(191) NOT NULL,
    `negocioId` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NOT NULL,
    `jefeId` VARCHAR(191) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `estado` ENUM('PENDIENTE_INVITACION', 'ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'PENDIENTE_INVITACION',
    `rolId` VARCHAR(191) NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `rolFuncion` VARCHAR(191) NOT NULL DEFAULT 'cajero',

    UNIQUE INDEX `AyudanteNegocio_usuarioId_key`(`usuarioId`),
    INDEX `AyudanteNegocio_jefeId_fkey`(`jefeId`),
    INDEX `AyudanteNegocio_negocioId_fkey`(`negocioId`),
    INDEX `AyudanteNegocio_rolId_idx`(`rolId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `InvitacionAyudante` (
    `id` VARCHAR(191) NOT NULL,
    `ayudanteId` VARCHAR(191) NOT NULL,
    `tokenHash` VARCHAR(191) NOT NULL,
    `expiraAt` DATETIME(3) NOT NULL,
    `aceptadaAt` DATETIME(3) NULL,
    `estado` ENUM('PENDIENTE', 'ACEPTADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `InvitacionAyudante_tokenHash_key`(`tokenHash`),
    INDEX `InvitacionAyudante_ayudanteId_estado_idx`(`ayudanteId`, `estado`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Venta` (
    `id` VARCHAR(191) NOT NULL,
    `negocioId` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `ayudanteId` VARCHAR(191) NOT NULL,
    `clienteId` VARCHAR(191) NULL,
    `entradaId` VARCHAR(191) NULL,
    `total` DECIMAL(12, 2) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `Venta_ayudanteId_fkey`(`ayudanteId`),
    INDEX `Venta_eventoId_fkey`(`eventoId`),
    INDEX `Venta_negocioId_fkey`(`negocioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `DetalleVenta` (
    `id` VARCHAR(191) NOT NULL,
    `ventaId` VARCHAR(191) NOT NULL,
    `productoId` VARCHAR(191) NOT NULL,
    `cantidad` INTEGER NOT NULL DEFAULT 1,
    `precioUnit` DECIMAL(10, 2) NOT NULL,
    `subtotal` DECIMAL(12, 2) NOT NULL,

    INDEX `DetalleVenta_productoId_fkey`(`productoId`),
    INDEX `DetalleVenta_ventaId_fkey`(`ventaId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `RetiroGanancias` (
    `motivoRechazo` VARCHAR(500) NULL,
    `pagadoPorId` VARCHAR(191) NULL,
    `pagadoAt` DATETIME(3) NULL,
    `id` VARCHAR(191) NOT NULL,
    `negocioId` VARCHAR(191) NOT NULL,
    `monto` DECIMAL(12, 2) NOT NULL,
    `estado` VARCHAR(191) NOT NULL DEFAULT 'SOLICITADO',
    `evidenciaUrl` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `RetiroGanancias_negocioId_fkey`(`negocioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `LiquidacionEvento` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `montoTotal` DECIMAL(14, 2) NOT NULL,
    `estado` ENUM('PENDIENTE', 'APROBADA', 'RECHAZADA', 'ENTREGADA') NOT NULL DEFAULT 'PENDIENTE',
    `aprobadoPorId` VARCHAR(191) NULL,
    `aprobadoAt` DATETIME(3) NULL,
    `entregadoPorId` VARCHAR(191) NULL,
    `entregadoAt` DATETIME(3) NULL,
    `evidenciaUrl` VARCHAR(191) NULL,
    `nota` TEXT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    UNIQUE INDEX `LiquidacionEvento_eventoId_key`(`eventoId`),
    INDEX `LiquidacionEvento_aprobadoPorId_fkey`(`aprobadoPorId`),
    INDEX `LiquidacionEvento_entregadoPorId_fkey`(`entregadoPorId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Archivo` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NULL,
    `url` VARCHAR(191) NOT NULL,
    `tipo` VARCHAR(191) NOT NULL,
    `nombre` VARCHAR(191) NULL,
    `meta` JSON NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `Archivo_usuarioId_fkey`(`usuarioId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `BusquedaEventoPopular` (
    `terminoNorm` VARCHAR(120) NOT NULL,
    `termino` VARCHAR(120) NOT NULL,
    `busquedas` INTEGER NOT NULL DEFAULT 1,
    `updatedAt` DATETIME(3) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `BusquedaEventoPopular_busquedas_updatedAt_idx`(`busquedas` DESC, `updatedAt` DESC),
    PRIMARY KEY (`terminoNorm`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `BusquedaEventoReciente` (
    `id` VARCHAR(191) NOT NULL,
    `usuarioId` VARCHAR(191) NULL,
    `visitorKey` VARCHAR(64) NULL,
    `termino` VARCHAR(120) NOT NULL,
    `terminoNorm` VARCHAR(120) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `BusquedaEventoReciente_usuarioId_createdAt_idx`(`usuarioId`, `createdAt` DESC),
    INDEX `BusquedaEventoReciente_visitorKey_createdAt_idx`(`visitorKey`, `createdAt` DESC),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `IncidenciaEvento` (
    `id` VARCHAR(191) NOT NULL,
    `eventoId` VARCHAR(191) NOT NULL,
    `autorId` VARCHAR(191) NOT NULL,
    `clave` VARCHAR(191) NOT NULL,
    `descripcion` VARCHAR(500) NOT NULL,
    `resolucion` VARCHAR(500) NULL,
    `resueltaPorId` VARCHAR(191) NULL,
    `resueltaAt` DATETIME(3) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `IncidenciaEvento_eventoId_createdAt_idx`(`eventoId`, `createdAt`),
    UNIQUE INDEX `IncidenciaEvento_eventoId_autorId_clave_key`(`eventoId`, `autorId`, `clave`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `IdentidadUsuario` ADD CONSTRAINT `IdentidadUsuario_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AuditoriaIdentidad` ADD CONSTRAINT `AuditoriaIdentidad_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `InvitacionUsuario` ADD CONSTRAINT `InvitacionUsuario_creadoPorId_fkey` FOREIGN KEY (`creadoPorId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `UsuarioRol` ADD CONSTRAINT `UsuarioRol_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `PasswordResetToken` ADD CONSTRAINT `PasswordResetToken_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `StaffEvento` ADD CONSTRAINT `StaffEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `StaffEvento` ADD CONSTRAINT `StaffEvento_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SolicitudEvento` ADD CONSTRAINT `SolicitudEvento_organizadorId_fkey` FOREIGN KEY (`organizadorId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `EventoCategoriaEvento` ADD CONSTRAINT `EventoCategoriaEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `EventoCategoriaEvento` ADD CONSTRAINT `EventoCategoriaEvento_categoriaEventoId_fkey` FOREIGN KEY (`categoriaEventoId`) REFERENCES `CategoriaEvento`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SolicitudCategoriaEvento` ADD CONSTRAINT `SolicitudCategoriaEvento_solicitudId_fkey` FOREIGN KEY (`solicitudId`) REFERENCES `SolicitudEvento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SolicitudCategoriaEvento` ADD CONSTRAINT `SolicitudCategoriaEvento_categoriaEventoId_fkey` FOREIGN KEY (`categoriaEventoId`) REFERENCES `CategoriaEvento`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Evento` ADD CONSTRAINT `Evento_organizadorId_fkey` FOREIGN KEY (`organizadorId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Evento` ADD CONSTRAINT `Evento_solicitudId_fkey` FOREIGN KEY (`solicitudId`) REFERENCES `SolicitudEvento`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `FechaEvento` ADD CONSTRAINT `FechaEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CategoriaEntrada` ADD CONSTRAINT `CategoriaEntrada_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CategoriaFecha` ADD CONSTRAINT `CategoriaFecha_categoriaId_fkey` FOREIGN KEY (`categoriaId`) REFERENCES `CategoriaEntrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CategoriaFecha` ADD CONSTRAINT `CategoriaFecha_fechaId_fkey` FOREIGN KEY (`fechaId`) REFERENCES `FechaEvento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `MapaHistorial` ADD CONSTRAINT `MapaHistorial_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `MapaHistorial` ADD CONSTRAINT `MapaHistorial_solicitudId_fkey` FOREIGN KEY (`solicitudId`) REFERENCES `SolicitudEvento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `TicketPool` ADD CONSTRAINT `TicketPool_categoriaId_fkey` FOREIGN KEY (`categoriaId`) REFERENCES `CategoriaEntrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CompraEntrada` ADD CONSTRAINT `CompraEntrada_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CompraEntrada` ADD CONSTRAINT `CompraEntrada_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CompraEntradaItem` ADD CONSTRAINT `CompraEntradaItem_categoriaId_fkey` FOREIGN KEY (`categoriaId`) REFERENCES `CategoriaEntrada`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CompraEntradaItem` ADD CONSTRAINT `CompraEntradaItem_compraId_fkey` FOREIGN KEY (`compraId`) REFERENCES `CompraEntrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `CompraEntradaItem` ADD CONSTRAINT `CompraEntradaItem_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `PagoQR` ADD CONSTRAINT `PagoQR_compraId_fkey` FOREIGN KEY (`compraId`) REFERENCES `CompraEntrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Entrada` ADD CONSTRAINT `Entrada_categoriaId_fkey` FOREIGN KEY (`categoriaId`) REFERENCES `CategoriaEntrada`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Entrada` ADD CONSTRAINT `Entrada_compraId_fkey` FOREIGN KEY (`compraId`) REFERENCES `CompraEntrada`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Entrada` ADD CONSTRAINT `Entrada_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Entrada` ADD CONSTRAINT `Entrada_fechaId_fkey` FOREIGN KEY (`fechaId`) REFERENCES `FechaEvento`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Entrada` ADD CONSTRAINT `Entrada_ticketPoolId_fkey` FOREIGN KEY (`ticketPoolId`) REFERENCES `TicketPool`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Entrada` ADD CONSTRAINT `Entrada_titularId_fkey` FOREIGN KEY (`titularId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AsignacionEntrada` ADD CONSTRAINT `AsignacionEntrada_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AsignacionEntrada` ADD CONSTRAINT `AsignacionEntrada_remitenteId_fkey` FOREIGN KEY (`remitenteId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AsignacionEntrada` ADD CONSTRAINT `AsignacionEntrada_destinatarioId_fkey` FOREIGN KEY (`destinatarioId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `VerificacionIdentidadIntento` ADD CONSTRAINT `VerificacionIdentidadIntento_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `VerificacionIdentidadIntento` ADD CONSTRAINT `VerificacionIdentidadIntento_encargadoId_fkey` FOREIGN KEY (`encargadoId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `ReembolsoEntrada` ADD CONSTRAINT `ReembolsoEntrada_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `ReembolsoEntrada` ADD CONSTRAINT `ReembolsoEntrada_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Credencial` ADD CONSTRAINT `Credencial_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Manilla` ADD CONSTRAINT `Manilla_credencialId_fkey` FOREIGN KEY (`credencialId`) REFERENCES `Credencial`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Manilla` ADD CONSTRAINT `Manilla_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Manilla` ADD CONSTRAINT `Manilla_entregadaPorId_fkey` FOREIGN KEY (`entregadaPorId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Manilla` ADD CONSTRAINT `Manilla_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Manilla` ADD CONSTRAINT `Manilla_puntoRetiroId_fkey` FOREIGN KEY (`puntoRetiroId`) REFERENCES `PuntoRetiroManilla`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `PuntoRetiroManilla` ADD CONSTRAINT `PuntoRetiroManilla_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SupervisorPuntoRetiro` ADD CONSTRAINT `SupervisorPuntoRetiro_puntoRetiroId_fkey` FOREIGN KEY (`puntoRetiroId`) REFERENCES `PuntoRetiroManilla`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SupervisorPuntoRetiro` ADD CONSTRAINT `SupervisorPuntoRetiro_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoEvento` ADD CONSTRAINT `AccesoEvento_encargadoId_fkey` FOREIGN KEY (`encargadoId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoEvento` ADD CONSTRAINT `AccesoEvento_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoEvento` ADD CONSTRAINT `AccesoEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoEvento` ADD CONSTRAINT `AccesoEvento_fechaId_fkey` FOREIGN KEY (`fechaId`) REFERENCES `FechaEvento`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoRechazo` ADD CONSTRAINT `AccesoRechazo_encargadoId_fkey` FOREIGN KEY (`encargadoId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoRechazo` ADD CONSTRAINT `AccesoRechazo_entradaId_fkey` FOREIGN KEY (`entradaId`) REFERENCES `Entrada`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoRechazo` ADD CONSTRAINT `AccesoRechazo_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AccesoRechazo` ADD CONSTRAINT `AccesoRechazo_fechaId_fkey` FOREIGN KEY (`fechaId`) REFERENCES `FechaEvento`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SaldoEvento` ADD CONSTRAINT `SaldoEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SaldoEvento` ADD CONSTRAINT `SaldoEvento_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `TransaccionSaldo` ADD CONSTRAINT `TransaccionSaldo_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `TransaccionSaldo` ADD CONSTRAINT `TransaccionSaldo_operadorId_fkey` FOREIGN KEY (`operadorId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `TransaccionSaldo` ADD CONSTRAINT `TransaccionSaldo_saldoEventoId_fkey` FOREIGN KEY (`saldoEventoId`) REFERENCES `SaldoEvento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `TransaccionSaldo` ADD CONSTRAINT `TransaccionSaldo_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `TransaccionSaldo` ADD CONSTRAINT `TransaccionSaldo_ventaId_fkey` FOREIGN KEY (`ventaId`) REFERENCES `Venta`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `IncidenciaRecarga` ADD CONSTRAINT `IncidenciaRecarga_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `IncidenciaRecarga` ADD CONSTRAINT `IncidenciaRecarga_recargadorId_fkey` FOREIGN KEY (`recargadorId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `IncidenciaRecarga` ADD CONSTRAINT `IncidenciaRecarga_resueltaPorId_fkey` FOREIGN KEY (`resueltaPorId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `IncidenciaRecarga` ADD CONSTRAINT `IncidenciaRecarga_transaccionId_fkey` FOREIGN KEY (`transaccionId`) REFERENCES `TransaccionSaldo`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Negocio` ADD CONSTRAINT `Negocio_duenoId_fkey` FOREIGN KEY (`duenoId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Negocio` ADD CONSTRAINT `Negocio_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SolicitudNegocio` ADD CONSTRAINT `SolicitudNegocio_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SolicitudNegocio` ADD CONSTRAINT `SolicitudNegocio_negocioId_fkey` FOREIGN KEY (`negocioId`) REFERENCES `Negocio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SolicitudNegocio` ADD CONSTRAINT `SolicitudNegocio_respondidoPorId_fkey` FOREIGN KEY (`respondidoPorId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Producto` ADD CONSTRAINT `Producto_negocioId_fkey` FOREIGN KEY (`negocioId`) REFERENCES `Negocio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `RolNegocio` ADD CONSTRAINT `RolNegocio_negocioId_fkey` FOREIGN KEY (`negocioId`) REFERENCES `Negocio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AyudanteNegocio` ADD CONSTRAINT `AyudanteNegocio_jefeId_fkey` FOREIGN KEY (`jefeId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AyudanteNegocio` ADD CONSTRAINT `AyudanteNegocio_negocioId_fkey` FOREIGN KEY (`negocioId`) REFERENCES `Negocio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AyudanteNegocio` ADD CONSTRAINT `AyudanteNegocio_rolId_fkey` FOREIGN KEY (`rolId`) REFERENCES `RolNegocio`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `AyudanteNegocio` ADD CONSTRAINT `AyudanteNegocio_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `InvitacionAyudante` ADD CONSTRAINT `InvitacionAyudante_ayudanteId_fkey` FOREIGN KEY (`ayudanteId`) REFERENCES `AyudanteNegocio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Venta` ADD CONSTRAINT `Venta_ayudanteId_fkey` FOREIGN KEY (`ayudanteId`) REFERENCES `Usuario`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Venta` ADD CONSTRAINT `Venta_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Venta` ADD CONSTRAINT `Venta_negocioId_fkey` FOREIGN KEY (`negocioId`) REFERENCES `Negocio`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `DetalleVenta` ADD CONSTRAINT `DetalleVenta_productoId_fkey` FOREIGN KEY (`productoId`) REFERENCES `Producto`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `DetalleVenta` ADD CONSTRAINT `DetalleVenta_ventaId_fkey` FOREIGN KEY (`ventaId`) REFERENCES `Venta`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `RetiroGanancias` ADD CONSTRAINT `RetiroGanancias_negocioId_fkey` FOREIGN KEY (`negocioId`) REFERENCES `Negocio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `LiquidacionEvento` ADD CONSTRAINT `LiquidacionEvento_aprobadoPorId_fkey` FOREIGN KEY (`aprobadoPorId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `LiquidacionEvento` ADD CONSTRAINT `LiquidacionEvento_entregadoPorId_fkey` FOREIGN KEY (`entregadoPorId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `LiquidacionEvento` ADD CONSTRAINT `LiquidacionEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `Archivo` ADD CONSTRAINT `Archivo_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `BusquedaEventoReciente` ADD CONSTRAINT `BusquedaEventoReciente_usuarioId_fkey` FOREIGN KEY (`usuarioId`) REFERENCES `Usuario`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `IncidenciaEvento` ADD CONSTRAINT `IncidenciaEvento_eventoId_fkey` FOREIGN KEY (`eventoId`) REFERENCES `Evento`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

