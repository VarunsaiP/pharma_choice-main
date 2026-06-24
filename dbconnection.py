import os
import re
import sqlite3
from contextlib import contextmanager
from pathlib import Path

import mysql.connector


class _SQLiteCursorProxy:
    def __init__(self, cursor):
        self._cursor = cursor

    def execute(self, query, params=()):
        query = query.replace("%s", "?")
        query = query.replace("NOW()", "CURRENT_TIMESTAMP")
        return self._cursor.execute(query, params)

    def executemany(self, query, seq_of_params):
        query = query.replace("%s", "?")
        query = query.replace("NOW()", "CURRENT_TIMESTAMP")
        return self._cursor.executemany(query, seq_of_params)

    def __getattr__(self, name):
        return getattr(self._cursor, name)


class Database:
    _backend_name = None

    def __init__(self):
        self.base_dir = Path(__file__).resolve().parent
        self.default_sqlite_name = "pharma_choice_saved.db"
        sqlite_name = self._env("SQLITE_PATH", self.default_sqlite_name)
        self.sqlite_path = Path(sqlite_name)
        if not self.sqlite_path.is_absolute():
            self.sqlite_path = self.base_dir / self.sqlite_path

    def _env(self, name, default=None):
        pharma_key = f"PHARMA_{name}"
        if pharma_key in os.environ:
            return os.getenv(pharma_key, default)
        return os.getenv(name, default)

    def _mysql_hosts_ports(self):
        host = self._env("DB_HOST", "localhost")
        raw_port = self._env("DB_PORT")
        ports = []

        if raw_port:
            try:
                ports.append(int(raw_port))
            except ValueError:
                pass

        for fallback_port in (3306, 3307):
            if fallback_port not in ports:
                ports.append(fallback_port)

        hosts = [host]
        if host == "localhost":
            hosts.append("127.0.0.1")

        return hosts, ports

    def _connect_mysql(self):
        user = self._env("DB_USER", "root")
        password = self._env("DB_PASSWORD", "")
        database = self._env("DB_NAME", Path(self.default_sqlite_name).stem)
        timeout = int(self._env("DB_CONNECTION_TIMEOUT", "2"))
        last_error = None

        hosts, ports = self._mysql_hosts_ports()
        for host in hosts:
            for port in ports:
                try:
                    connection = mysql.connector.connect(
                        host=host,
                        port=port,
                        user=user,
                        password=password,
                        database=database,
                        autocommit=False,
                        connection_timeout=timeout,
                    )
                    return connection
                except mysql.connector.Error as error:
                    last_error = error

        if last_error:
            raise last_error
        raise mysql.connector.Error("Unable to connect to the database")

    def _build_sqlite_schema(self):
        schema_path = self.base_dir / "schema.sql"
        schema = schema_path.read_text(encoding="utf-8")

        schema = re.sub(r"^CREATE DATABASE.*?;\s*", "", schema, flags=re.I | re.S | re.M)
        schema = re.sub(r"^USE .*?;\s*", "", schema, flags=re.I | re.S | re.M)
        schema = schema.replace("INT AUTO_INCREMENT PRIMARY KEY", "INTEGER PRIMARY KEY AUTOINCREMENT")
        schema = schema.replace("DECIMAL(10, 2)", "REAL")
        schema = schema.replace("DECIMAL(5, 2)", "REAL")
        schema = schema.replace("TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP", "TEXT DEFAULT CURRENT_TIMESTAMP")
        schema = schema.replace("TIMESTAMP DEFAULT CURRENT_TIMESTAMP", "TEXT DEFAULT CURRENT_TIMESTAMP")
        schema = schema.replace("ENUM('admin', 'user')", "TEXT")
        return schema

    def _ensure_sqlite(self):
        initialize = not self.sqlite_path.exists()
        connection = sqlite3.connect(self.sqlite_path)
        connection.execute("PRAGMA foreign_keys = ON")

        if not initialize:
            cursor = connection.cursor()
            cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='users'")
            initialize = cursor.fetchone() is None
            cursor.close()

        if initialize:
            connection.executescript(self._build_sqlite_schema())
            connection.commit()

        return connection

    def dbconnection(self):
        backend = (self._env("DB_BACKEND", "sqlite") or "").strip().lower() or Database._backend_name

        if backend == "sqlite":
            return self._ensure_sqlite()

        if backend == "mysql":
            return self._connect_mysql()
        raise ValueError(f"Unsupported database backend: {backend}")

    @contextmanager
    def cursor(self, buffered=True):
        connection = self.dbconnection()
        if isinstance(connection, sqlite3.Connection):
            cursor = _SQLiteCursorProxy(connection.cursor())
        else:
            cursor = connection.cursor(buffered=buffered)

        try:
            yield connection, cursor
        finally:
            try:
                cursor.close()
            finally:
                if hasattr(connection, "is_connected"):
                    if connection.is_connected():
                        connection.close()
                else:
                    connection.close()
