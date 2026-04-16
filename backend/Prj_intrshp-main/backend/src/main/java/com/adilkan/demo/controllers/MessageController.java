package com.adilkan.demo.controllers;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/messages")
public class MessageController {

    // Хранилище сообщений: ключ - пара пользователей, значение - список сообщений
    private static final Map<String, List<Map<String, Object>>> messages = new ConcurrentHashMap<>();
    private static final AtomicLong idGenerator = new AtomicLong(1);

    // GET /api/messages/{userId} - получить сообщения с пользователем
    @GetMapping("/{userId}")
    public ResponseEntity<List<Map<String, Object>>> getMessages(@PathVariable String userId,
                                                                  @RequestHeader("X-User-Id") String currentUserId) {
        String chatId = getChatId(currentUserId, userId);
        List<Map<String, Object>> chatMessages = messages.getOrDefault(chatId, new ArrayList<>());
        
        // Сортируем по времени
        chatMessages.sort((a, b) -> ((Long)a.get("timestamp")).compareTo((Long)b.get("timestamp")));
        
        return ResponseEntity.ok(chatMessages);
    }

    // POST /api/messages/send - отправить сообщение
    @PostMapping("/send")
    public ResponseEntity<Map<String, Object>> sendMessage(@RequestBody Map<String, String> request,
                                                            @RequestHeader("X-User-Id") String currentUserId) {
        String receiverId = request.get("receiverId");
        String text = request.get("text");
        String senderName = request.get("senderName");
        
        String chatId = getChatId(currentUserId, receiverId);
        
        Map<String, Object> message = new HashMap<>();
        message.put("id", idGenerator.getAndIncrement());
        message.put("text", text);
        message.put("senderId", currentUserId);
        message.put("senderName", senderName);
        message.put("receiverId", receiverId);
        message.put("timestamp", System.currentTimeMillis());
        
        if (!messages.containsKey(chatId)) {
            messages.put(chatId, new ArrayList<>());
        }
        messages.get(chatId).add(message);
        
        System.out.println("📨 Message saved: " + text + " from " + currentUserId + " to " + receiverId);
        
        return ResponseEntity.ok(message);
    }

    private String getChatId(String user1, String user2) {
        // Сортируем ID, чтобы чат был одинаковым для обоих пользователей
        List<String> ids = Arrays.asList(user1, user2);
        Collections.sort(ids);
        return ids.get(0) + "_" + ids.get(1);
    }
}