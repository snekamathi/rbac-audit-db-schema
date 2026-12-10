CREATE TABLE roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT UNIQUE NOT NULL
);

CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT UNIQUE NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role_id INTEGER NOT NULL,
    active INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE access_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    endpoint TEXT NOT NULL,
    ip_address TEXT,
    status TEXT NOT NULL,
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE INDEX idx_logs_user ON access_logs(user_id);
CREATE INDEX idx_logs_status ON access_logs(status);

CREATE VIEW blocked_users_report AS
SELECT
    u.username,
    r.name AS role,
    COUNT(l.id) AS total_blocks,
    MAX(l.logged_at) AS latest_block
FROM access_logs l
JOIN users u ON l.user_id = u.id
JOIN roles r ON u.role_id = r.id
WHERE l.status = 'BLOCKED'
GROUP BY u.id
HAVING COUNT(l.id) >= 3;
