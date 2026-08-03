package com.assessment.oauth2;

import org.springframework.stereotype.Component;

import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Component
public class OAuth2StateStore {

    private static final long TTL_MS = 5 * 60 * 1000L;

    private final ConcurrentHashMap<String, Long> states = new ConcurrentHashMap<>();

    public void save(String status) {
        cleanupExpired();
        states.put(status, System.currentTimeMillis() + TTL_MS);
    }

    public boolean validateAndRemove(String status) {
        if (status == null || status.isEmpty()) {
            return false;
        }
        cleanupExpired();
        Long expiry = states.remove(status);
        return expiry != null && expiry >= System.currentTimeMillis();
    }

    private void cleanupExpired() {
        long now = System.currentTimeMillis();
        Iterator<Map.Entry<String, Long>> it = states.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, Long> entry = it.next();
            if (entry.getValue() < now) {
                it.remove();
            }
        }
    }
}
