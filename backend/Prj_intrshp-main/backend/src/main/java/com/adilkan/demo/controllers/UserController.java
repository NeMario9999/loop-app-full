package com.adilkan.demo.controllers;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/users")
public class UserController {

    // Данные пользователей
    private static final Map<String, Map<String, Object>> users = new HashMap<>();
    
    static {
        // Пользователь 1 (John Doe)
        Map<String, Object> user1 = new HashMap<>();
        user1.put("id", 1);
        user1.put("name", "John Doe");
        user1.put("username", "johndoe");
        user1.put("email", "john@example.com");
        user1.put("role", "USER");
        user1.put("avatar", null);
        users.put("1", user1);
        
        // Пользователь 2 (Jane Smith)
        Map<String, Object> user2 = new HashMap<>();
        user2.put("id", 2);
        user2.put("name", "Jane Smith");
        user2.put("username", "janesmith");
        user2.put("email", "jane@example.com");
        user2.put("role", "USER");
        user2.put("avatar", null);
        users.put("2", user2);
        
        // Пользователь 3 (Robert Brown)
        Map<String, Object> user3 = new HashMap<>();
        user3.put("id", 3);
        user3.put("name", "Robert Brown");
        user3.put("username", "robertbrown");
        user3.put("email", "robert@example.com");
        user3.put("role", "ADMIN");
        user3.put("avatar", null);
        users.put("3", user3);
    }

    // GET /api/users/me - получить текущего пользователя
    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> getCurrentUser() {
        // Временно возвращаем пользователя 1 (John Doe)
        // В реальном проекте нужно получать из токена
        Map<String, Object> currentUser = users.get("1");
        System.out.println("📱 Returning user: " + currentUser);
        return ResponseEntity.ok(currentUser);
    }

    // GET /api/users/me/posts - получить посты текущего пользователя
    @GetMapping("/me/posts")
    public ResponseEntity<List<Map<String, Object>>> getMyPosts() {
        // Временно возвращаем пустой список
        // В реальном проекте нужно получать из БД
        List<Map<String, Object>> myPosts = new ArrayList<>();
        
        // Добавляем тестовые посты для пользователя
        Map<String, Object> post1 = new HashMap<>();
        post1.put("id", 1);
        post1.put("description", "Мой первый пост");
        post1.put("author", "John Doe");
        post1.put("authorId", "1");
        post1.put("likes", 10);
        myPosts.add(post1);
        
        Map<String, Object> post2 = new HashMap<>();
        post2.put("id", 2);
        post2.put("description", "Мой второй пост");
        post2.put("author", "John Doe");
        post2.put("authorId", "1");
        post2.put("likes", 5);
        myPosts.add(post2);
        
        System.out.println("📱 Returning " + myPosts.size() + " posts for user");
        return ResponseEntity.ok(myPosts);
    }

    // GET /api/users/{id} - получить пользователя по ID
    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> getUserById(@PathVariable String id) {
        Map<String, Object> user = users.get(id);
        if (user == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(user);
    }
}