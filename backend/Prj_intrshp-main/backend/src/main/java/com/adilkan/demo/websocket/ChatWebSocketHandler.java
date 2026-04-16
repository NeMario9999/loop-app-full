package com.adilkan.demo.websocket;

import org.springframework.stereotype.Component;
import org.springframework.web.socket.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;

@Component
public class ChatWebSocketHandler implements WebSocketHandler {
    
    private final Map<String, WebSocketSession> sessions = new ConcurrentHashMap<>();
    
    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        String username = getUsernameFromSession(session);
        sessions.put(username, session);
        System.out.println("✅ Connected: " + username);
    }
    
    @Override
    public void handleMessage(WebSocketSession session, WebSocketMessage<?> message) throws Exception {
        String payload = (String) message.getPayload();
        System.out.println("📨 Received from " + getUsernameFromSession(session) + ": " + payload);
        
        // Отправляем сообщение всем подключённым пользователям
        for (Map.Entry<String, WebSocketSession> entry : sessions.entrySet()) {
            try {
                WebSocketSession s = entry.getValue();
                if (s.isOpen()) {
                    s.sendMessage(new TextMessage(payload));
                }
            } catch (Exception e) {
                System.err.println("Failed to send message to " + entry.getKey() + ": " + e.getMessage());
            }
        }
    }
    
    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) throws Exception {
        String username = getUsernameFromSession(session);
        sessions.remove(username);
        System.out.println("🔌 Disconnected: " + username);
    }
    
    @Override
    public boolean supportsPartialMessages() {
        return false;  // Не поддерживаем частичные сообщения
    }
    
    @Override
    public void handleTransportError(WebSocketSession session, Throwable exception) throws Exception {
        System.err.println("❌ Transport error for " + getUsernameFromSession(session) + ": " + exception.getMessage());
    }
    
    private String getUsernameFromSession(WebSocketSession session) {
        String query = session.getUri().getQuery();
        if (query != null && query.contains("username=")) {
            return query.split("username=")[1];
        }
        return "unknown";
    }
}