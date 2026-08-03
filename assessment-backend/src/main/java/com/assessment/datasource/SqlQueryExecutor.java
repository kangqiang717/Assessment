package com.assessment.datasource;

import com.assessment.common.BusinessException;
import com.assessment.dto.SqlPreviewResult;
import com.assessment.entity.SysDatasource;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

public final class SqlQueryExecutor {

    private static final int DEFAULT_MAX_ROWS = 50;
    private static final int HARD_MAX_ROWS = 200;
    private static final Pattern FORBIDDEN = Pattern.compile(
            "\\b(INSERT|UPDATE|DELETE|DROP|TRUNCATE|ALTER|CREATE|REPLACE|MERGE|GRANT|REVOKE|EXEC|EXECUTE|CALL)\\b",
            Pattern.CASE_INSENSITIVE);

    private SqlQueryExecutor() {
    }

    public static SqlPreviewResult preview(SysDatasource ds, String dbCatalog, String dbSchema,
                                           String sql, Integer maxRows) {
        validateSelectOnly(sql);
        int limit = maxRows == null || maxRows <= 0 ? DEFAULT_MAX_ROWS : Math.min(maxRows, HARD_MAX_ROWS);

        long start = System.currentTimeMillis();
        SqlPreviewResult result = new SqlPreviewResult();
        List<Map<String, Object>> rows = new ArrayList<>();
        List<String> columns = new ArrayList<>();

        try (Connection conn = JdbcConnectionHelper.openConnection(ds)) {
            applyCatalogSchema(conn, dbCatalog, dbSchema);
            try (Statement stmt = conn.createStatement()) {
                stmt.setMaxRows(limit + 1);
                stmt.setQueryTimeout(30);
                try (ResultSet rs = stmt.executeQuery(sql.trim())) {
                    ResultSetMetaData meta = rs.getMetaData();
                    int colCount = meta.getColumnCount();
                    for (int i = 1; i <= colCount; i++) {
                        String label = meta.getColumnLabel(i);
                        columns.add(label != null ? label : meta.getColumnName(i));
                    }
                    int count = 0;
                    while (rs.next()) {
                        count++;
                        if (count > limit) {
                            result.setTruncated(true);
                            break;
                        }
                        Map<String, Object> row = new LinkedHashMap<>();
                        for (int i = 1; i <= colCount; i++) {
                            Object val = rs.getObject(i);
                            row.put(columns.get(i - 1), val);
                        }
                        rows.add(row);
                    }
                    result.setRowCount(rows.size());
                }
            }
        } catch (SQLException e) {
            throw new BusinessException("SQL 执行失败: " + e.getMessage());
        }

        result.setColumns(columns);
        result.setRows(rows);
        result.setElapsedMs(System.currentTimeMillis() - start);
        return result;
    }

    private static void applyCatalogSchema(Connection conn, String catalog, String schema) throws SQLException {
        if (catalog != null && !catalog.trim().isEmpty()) {
            try {
                conn.setCatalog(catalog.trim());
            } catch (SQLException ignored) {
                // 部分驱动不支持 setCatalog
            }
        }
        if (schema != null && !schema.trim().isEmpty()) {
            try {
                conn.setSchema(schema.trim());
            } catch (SQLException ignored) {
            }
        }
    }

    public static void validateSelectOnly(String sql) {
        if (sql == null || sql.trim().isEmpty()) {
            throw new BusinessException("请输入 SQL 语句");
        }
        String normalized = sql.trim().replaceAll("/\\*.*?\\*/", " ").replaceAll("--[^\n]*", " ");
        if (normalized.contains(";")) {
            String[] parts = normalized.split(";");
            int nonEmpty = 0;
            for (String p : parts) {
                if (!p.trim().isEmpty()) {
                    nonEmpty++;
                }
            }
            if (nonEmpty > 1) {
                throw new BusinessException("仅允许单条 SELECT 语句");
            }
        }
        String upper = normalized.toUpperCase(Locale.ROOT).trim();
        if (!upper.startsWith("SELECT") && !upper.startsWith("WITH")) {
            throw new BusinessException("仅允许 SELECT 查询（支持 WITH 子句）");
        }
        if (FORBIDDEN.matcher(normalized).find()) {
            throw new BusinessException("SQL 包含不允许的关键字");
        }
    }
}
