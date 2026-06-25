package com.assessment.datasource;

import java.util.Arrays;
import java.util.Optional;

/**
 * 支持的数据库类型及 JDBC 适配信息。
 */
public enum DbType {

    MYSQL("MySQL", "com.mysql.cj.jdbc.Driver",
            "jdbc:mysql://%s:%d/%s?useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true", 3306),
    ORACLE("Oracle", "oracle.jdbc.OracleDriver",
            "jdbc:oracle:thin:@//%s:%d/%s", 1521),
    SQLSERVER("SQL Server", "com.microsoft.sqlserver.jdbc.SQLServerDriver",
            "jdbc:sqlserver://%s:%d;databaseName=%s;encrypt=false;trustServerCertificate=true", 1433),
    POSTGRESQL("PostgreSQL", "org.postgresql.Driver",
            "jdbc:postgresql://%s:%d/%s", 5432),
    DM("达梦", "dm.jdbc.driver.DmDriver",
            "jdbc:dm://%s:%d/%s", 5236),
    KINGBASE("人大金仓", "com.kingbase8.Driver",
            "jdbc:kingbase8://%s:%d/%s", 54321),
    OCEANBASE("OceanBase", "com.mysql.cj.jdbc.Driver",
            "jdbc:mysql://%s:%d/%s?useSSL=false&serverTimezone=Asia/Shanghai", 2881),
    TIDB("TiDB", "com.mysql.cj.jdbc.Driver",
            "jdbc:mysql://%s:%d/%s?useSSL=false&serverTimezone=Asia/Shanghai", 4000),
    GBASE("GBase", "com.gbase.jdbc.Driver",
            "jdbc:gbase://%s:%d/%s", 5258),
    HBASE("HBase", "org.apache.phoenix.jdbc.PhoenixDriver",
            "jdbc:phoenix:%s:%d", 2181),
    HIVE("Hive", "org.apache.hive.jdbc.HiveDriver",
            "jdbc:hive2://%s:%d/%s", 10000);

    private final String label;
    private final String driverClass;
    private final String urlTemplate;
    private final int defaultPort;

    DbType(String label, String driverClass, String urlTemplate, int defaultPort) {
        this.label = label;
        this.driverClass = driverClass;
        this.urlTemplate = urlTemplate;
        this.defaultPort = defaultPort;
    }

    public String getLabel() {
        return label;
    }

    public String getDriverClass() {
        return driverClass;
    }

    public int getDefaultPort() {
        return defaultPort;
    }

    public String buildJdbcUrl(String host, int port, String database) {
        if (this == HBASE) {
            return String.format(urlTemplate, host, port);
        }
        String db = database != null ? database : "";
        return String.format(urlTemplate, host, port, db);
    }

    public static Optional<DbType> of(String code) {
        if (code == null || code.isEmpty()) {
            return Optional.empty();
        }
        return Arrays.stream(values())
                .filter(t -> t.name().equalsIgnoreCase(code.trim()))
                .findFirst();
    }
}
