🧠 🗄️ Modelo de Base de Datos (MySQL)
📌 Entidades principales
Usuarios (padres, alumnos, admin)
Alumnos
Padres/Tutores
Grupos
Asistencias
QR Codes
Notificaciones
Configuración
📊 📋 Tablas y Estructura
👤 users (usuarios del sistema)
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('ADMIN','ALUMNO','PADRE') NOT NULL,
    status ENUM('ACTIVO','INACTIVO') DEFAULT 'ACTIVO',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
👨‍🎓 students
CREATE TABLE students (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNIQUE,
    matricula VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    grupo_id BIGINT,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (grupo_id) REFERENCES groups(id)
);
👨‍👩‍👧 parents
CREATE TABLE parents (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNIQUE,
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    telefono VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id)
);
🔗 student_parent (relación muchos a muchos)
CREATE TABLE student_parent (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT,
    parent_id BIGINT,

    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (parent_id) REFERENCES parents(id)
);
🏫 groups
CREATE TABLE groups (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50),
    grado VARCHAR(20),
    turno ENUM('MATUTINO','VESPERTINO'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
📅 attendance
CREATE TABLE attendance (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT,
    fecha DATE NOT NULL,
    hora TIME,
    estatus ENUM('PRESENTE','RETARDO','AUSENTE'),
    tipo_registro ENUM('QR','MANUAL'),
    qr_id BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE(student_id, fecha),

    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (qr_id) REFERENCES qr_codes(id)
);
🔳 qr_codes
CREATE TABLE qr_codes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    codigo TEXT NOT NULL,
    fecha DATE NOT NULL,
    hora_inicio TIME,
    hora_fin TIME,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
📩 notifications
CREATE TABLE notifications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT,
    parent_id BIGINT,
    tipo ENUM('INASISTENCIA','ASISTENCIA'),
    mensaje TEXT,
    enviado BOOLEAN DEFAULT FALSE,
    fecha_envio TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (parent_id) REFERENCES parents(id)
);
⚙️ settings
CREATE TABLE settings (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hora_limite TIME,
    hora_retardo TIME,
    radio_geolocalizacion INT, -- en metros
    notificaciones_activas BOOLEAN DEFAULT TRUE
);
🔐 Tablas opcionales (pero MUY recomendadas)
📍 attendance_logs (auditoría)
CREATE TABLE attendance_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id BIGINT,
    accion VARCHAR(50),
    usuario_id BIGINT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
📱 devices (para notificaciones push)
CREATE TABLE devices (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT,
    token TEXT,
    tipo ENUM('ANDROID','IOS'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id)
);
🔄 Relaciones clave (explicación rápida)
Un usuario puede ser:
alumno
padre
admin
Un alumno:
pertenece a un grupo
puede tener varios padres
Un padre:
puede tener varios hijos
Una asistencia:
pertenece a un alumno
puede estar asociada a un QR
⚡ Índices recomendados (IMPORTANTE)
CREATE INDEX idx_attendance_fecha ON attendance(fecha);
CREATE INDEX idx_attendance_student ON attendance(student_id);
CREATE INDEX idx_notifications_parent ON notifications(parent_id);
🚀 Flujo con este modelo
Admin genera QR → qr_codes
Alumno escanea → attendance
Sistema valida horario → define estatus
Si no hay registro → job automático:
detecta ausentes
crea registros en notifications
Se envía SMS / push