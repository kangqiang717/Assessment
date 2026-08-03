package com.assessment.common;

/**
 * 演示环境当前角色（请求头 X-Demo-Role）。
 */
public final class DemoRoleContext {

    public static final String ROLE_DEPT_ADMIN = "DEPT_ADMIN";
    public static final String ROLE_PLATFORM_ADMIN = "PLATFORM_ADMIN";

    private static final ThreadLocal<String> ROLE = new ThreadLocal<>();

    private DemoRoleContext() {
    }

    public static void setRole(String role) {
        ROLE.set(role);
    }

    public static String getRole() {
        return ROLE.get();
    }

    public static void clear() {
        ROLE.remove();
    }

    public static boolean isDeptAdmin() {
        return ROLE_DEPT_ADMIN.equals(getRole());
    }

    public static boolean isPlatformAdmin() {
        return ROLE_PLATFORM_ADMIN.equals(getRole());
    }
}
