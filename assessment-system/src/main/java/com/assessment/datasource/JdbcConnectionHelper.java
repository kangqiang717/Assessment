package com.assessment.datasource;

import com.assessment.common.BusinessException;
import com.assessment.dto.DbMetaNodeVO;
import com.assessment.dto.DbMetadataVO;
import com.assessment.entity.SysDatasource;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Properties;
import java.util.Set;

public final class JdbcConnectionHelper {

    private static final int LOGIN_TIMEOUT_SEC = 8;

    private JdbcConnectionHelper() {
    }

    public static String resolveJdbcUrl(SysDatasource ds) {
        if (ds.getJdbcUrl() != null && !ds.getJdbcUrl().trim().isEmpty()) {
            return ds.getJdbcUrl().trim();
        }
        DbType type = DbType.of(ds.getDbType())
                .orElseThrow(() -> new BusinessException("不支持的数据库类型: " + ds.getDbType()));
        int port = ds.getPort() != null && ds.getPort() > 0 ? ds.getPort() : type.getDefaultPort();
        String url = type.buildJdbcUrl(ds.getHost(), port, ds.getDatabaseName());
        if (ds.getExtraParams() != null && !ds.getExtraParams().trim().isEmpty()) {
            String extra = ds.getExtraParams().trim();
            if (!extra.startsWith("&") && !extra.startsWith(";") && !extra.startsWith("?")) {
                url += (url.contains("?") ? "&" : "?") + extra;
            } else {
                url += extra;
            }
        }
        return url;
    }

    public static void testConnection(SysDatasource ds) {
        try (Connection conn = openConnection(ds)) {
            if (!conn.isValid(5)) {
                throw new BusinessException("连接无效");
            }
        } catch (SQLException e) {
            throw mapSqlException(ds, e);
        }
    }

    public static Connection openConnection(SysDatasource ds) throws SQLException {
        DbType type = DbType.of(ds.getDbType())
                .orElseThrow(() -> new BusinessException("不支持的数据库类型: " + ds.getDbType()));
        loadDriver(type);
        String url = resolveJdbcUrl(ds);
        Properties props = new Properties();
        if (ds.getUsername() != null) {
            props.setProperty("user", ds.getUsername());
        }
        if (ds.getPassword() != null) {
            props.setProperty("password", ds.getPassword());
        }
        DriverManager.setLoginTimeout(LOGIN_TIMEOUT_SEC);
        return DriverManager.getConnection(url, props);
    }

    private static void loadDriver(DbType type) {
        try {
            Class.forName(type.getDriverClass());
        } catch (ClassNotFoundException e) {
            throw new BusinessException("未找到 JDBC 驱动 " + type.getDriverClass()
                    + "，请在 pom.xml 添加对应依赖或将驱动 jar 放入 classpath（" + type.getLabel() + "）");
        }
    }

    private static BusinessException mapSqlException(SysDatasource ds, SQLException e) {
        String msg = e.getMessage() != null ? e.getMessage() : e.getClass().getSimpleName();
        return new BusinessException("连接失败: " + msg + " [URL=" + maskUrl(resolveJdbcUrl(ds)) + "]");
    }

    private static String maskUrl(String url) {
        if (url == null) {
            return "";
        }
        return url.length() > 120 ? url.substring(0, 120) + "..." : url;
    }

    public static DbMetadataVO loadMetadata(SysDatasource ds, String catalog, String schema, String table) {
        try (Connection conn = openConnection(ds)) {
            DatabaseMetaData meta = conn.getMetaData();
            DbMetadataVO vo = new DbMetadataVO();
            vo.setDbProduct(meta.getDatabaseProductName());
            vo.setDbVersion(meta.getDatabaseProductVersion());

            if (table != null && !table.isEmpty()) {
                vo.setColumns(readColumns(meta, catalog, schema, table));
                return vo;
            }
            if (schema != null && !schema.isEmpty()) {
                vo.setTables(readTables(meta, catalog, schema, ds));
                return vo;
            }
            if (catalog != null && !catalog.isEmpty()) {
                vo.setSchemas(readSchemas(meta, catalog));
                return vo;
            }
            vo.setCatalogs(readCatalogs(meta));
            vo.setSchemas(readSchemas(meta, null));
            return vo;
        } catch (SQLException e) {
            throw new BusinessException("读取元数据失败: " + e.getMessage());
        }
    }

    private static List<DbMetaNodeVO> readCatalogs(DatabaseMetaData meta) throws SQLException {
        Set<String> names = new LinkedHashSet<>();
        try (ResultSet rs = meta.getCatalogs()) {
            while (rs.next()) {
                String name = rs.getString("TABLE_CAT");
                if (name != null && !name.isEmpty()) {
                    names.add(name);
                }
            }
        }
        if (names.isEmpty()) {
            String cat = meta.getConnection().getCatalog();
            if (cat != null) {
                names.add(cat);
            }
        }
        List<DbMetaNodeVO> list = new ArrayList<>();
        for (String n : names) {
            list.add(node("CATALOG", n, n));
        }
        return list;
    }

    private static List<DbMetaNodeVO> readSchemas(DatabaseMetaData meta, String catalog) throws SQLException {
        Set<String> names = new LinkedHashSet<>();
        try (ResultSet rs = meta.getSchemas()) {
            while (rs.next()) {
                String schema = rs.getString("TABLE_SCHEM");
                if (schema != null && !schema.isEmpty()) {
                    names.add(schema);
                }
            }
        }
        List<DbMetaNodeVO> list = new ArrayList<>();
        for (String n : names) {
            list.add(node("SCHEMA", n, n));
        }
        return list;
    }

    private static List<DbMetaNodeVO> readTables(DatabaseMetaData meta, String catalog, String schema,
                                                  SysDatasource ds) throws SQLException {
        String cat = catalog;
        String sch = schema;
        if (sch == null || sch.isEmpty()) {
            sch = ds.getSchemaName();
        }
        if ((cat == null || cat.isEmpty()) && ds.getDatabaseName() != null) {
            cat = ds.getDatabaseName();
        }
        List<DbMetaNodeVO> list = new ArrayList<>();
        try (ResultSet rs = meta.getTables(cat, sch, "%", new String[]{"TABLE", "VIEW"})) {
            while (rs.next()) {
                String tableName = rs.getString("TABLE_NAME");
                String tableSchema = rs.getString("TABLE_SCHEM");
                String tableCat = rs.getString("TABLE_CAT");
                String type = rs.getString("TABLE_TYPE");
                DbMetaNodeVO node = node("TABLE", tableName, tableName);
                node.setSchema(tableSchema);
                node.setCatalog(tableCat);
                node.setTableType(type);
                list.add(node);
            }
        }
        return list;
    }

    private static List<DbMetaNodeVO> readColumns(DatabaseMetaData meta, String catalog, String schema,
                                                  String table) throws SQLException {
        List<DbMetaNodeVO> list = new ArrayList<>();
        try (ResultSet rs = meta.getColumns(catalog, schema, table, "%")) {
            while (rs.next()) {
                String col = rs.getString("COLUMN_NAME");
                DbMetaNodeVO node = node("COLUMN", col, col);
                node.setDataType(rs.getString("TYPE_NAME"));
                node.setColumnSize(rs.getInt("COLUMN_SIZE"));
                node.setNullable(rs.getInt("NULLABLE") == DatabaseMetaData.columnNullable);
                node.setRemarks(rs.getString("REMARKS"));
                list.add(node);
            }
        }
        return list;
    }

    private static DbMetaNodeVO node(String type, String name, String label) {
        DbMetaNodeVO n = new DbMetaNodeVO();
        n.setNodeType(type);
        n.setName(name);
        n.setLabel(label);
        return n;
    }
}
