package com.adilkan.demo.controllers;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

@EnableWebMvc
@CrossOrigin(origins = "*", allowedHeaders = "*")
@RestController
@RequestMapping("/api/posts")
public class PostController {

    // Хранилище постов в памяти
    private static final Map<Long, Map<String, Object>> posts = new ConcurrentHashMap<>();
    private static final AtomicLong idGenerator = new AtomicLong(1);

    // Инициализация тестовыми данными
    static {
        // Пост 1
        Map<String, Object> post1 = new HashMap<>();
        post1.put("id", 1L);
        post1.put("description", "iPhone 14 Pro - отличное состояние, полный комплект");
        post1.put("author", "Jane Smith");
        post1.put("authorId", "2");
        post1.put("price", 850);
        post1.put("likes", 45);
        post1.put("imageURL", new ArrayList<>());
        posts.put(1L, post1);

        // Пост 2
        Map<String, Object> post2 = new HashMap<>();
        post2.put("id", 2L);
        post2.put("description", "Велосипед Merida - горный, размер L");
        post2.put("author", "Jane Smith");
        post2.put("authorId", "2");
        post2.put("price", 400);
        post2.put("likes", 32);
        post2.put("imageURL", new ArrayList<>());
        posts.put(2L, post2);

        // Пост 3
        Map<String, Object> post3 = new HashMap<>();
        post3.put("id", 3L);
        post3.put("description", "Ноутбук MacBook M1, 8/256, гарантия");
        post3.put("author", "John Doe");
        post3.put("authorId", "1");
        post3.put("price", 1200);
        post3.put("likes", 89);
        post3.put("imageURL", new ArrayList<>());
        posts.put(3L, post3);
        
        // Пост 4
        Map<String, Object> post4 = new HashMap<>();
        post4.put("id", 4L);
        post4.put("description", "test2");
        post4.put("author", "Current User");
        post4.put("authorId", "1");
        post4.put("price", 0);
        post4.put("likes", 0);
        post4.put("imageURL", new ArrayList<>());
        posts.put(4L, post4);
        
        // Пост 5
        Map<String, Object> post5 = new HashMap<>();
        post5.put("id", 5L);
        post5.put("description", "test3");
        post5.put("author", "Current User");
        post5.put("authorId", "1");
        post5.put("price", 0);
        post5.put("likes", 0);
        post5.put("imageURL", new ArrayList<>());
        posts.put(5L, post5);
        
        // Обновляем счётчик ID
        idGenerator.set(6);
    }

    // GET /api/posts - получить все посты
    @GetMapping
    public List<Map<String, Object>> getAllPosts() {
        List<Map<String, Object>> allPosts = new ArrayList<>(posts.values());
        // Сортируем по id в обратном порядке (новые сверху)
        allPosts.sort((a, b) -> ((Long)b.get("id")).compareTo((Long)a.get("id")));
        System.out.println("📋 Returning " + allPosts.size() + " posts");
        
        // Выводим все посты в консоль для отладки
        for (Map<String, Object> post : allPosts) {
            System.out.println("   Post " + post.get("id") + ": " + post.get("description"));
        }
        
        return allPosts;
    }

    // GET /api/posts/{id} - получить пост по id
    @GetMapping("/{id}")
    public Map<String, Object> getPostById(@PathVariable Long id) {
        Map<String, Object> post = posts.get(id);
        if (post == null) {
            throw new RuntimeException("Post not found with id: " + id);
        }
        return post;
    }

    // POST /api/posts - создать новый пост
    @PostMapping
    public Map<String, Object> createPost(@RequestBody Map<String, Object> postDTO) {
        long newId = idGenerator.getAndIncrement();
        
        Map<String, Object> newPost = new HashMap<>();
        newPost.put("id", newId);
        newPost.put("description", postDTO.getOrDefault("description", "Без описания"));
        newPost.put("author", postDTO.getOrDefault("author", "Пользователь"));
        newPost.put("authorId", postDTO.getOrDefault("authorId", "1"));
        newPost.put("price", postDTO.getOrDefault("price", 0));
        newPost.put("likes", 0);
        newPost.put("imageURL", new ArrayList<>());
        
        posts.put(newId, newPost);
        
        System.out.println("✅ Created new post with id: " + newId + ", description: " + newPost.get("description"));
        System.out.println("📋 Total posts now: " + posts.size());
        
        return newPost;
    }

    // PUT /api/posts/{id} - обновить пост
    @PutMapping("/{id}")
    public Map<String, Object> updatePost(@PathVariable Long id, @RequestBody Map<String, Object> postDTO) {
        Map<String, Object> existingPost = posts.get(id);
        if (existingPost == null) {
            throw new RuntimeException("Post not found with id: " + id);
        }
        
        if (postDTO.containsKey("description")) {
            existingPost.put("description", postDTO.get("description"));
        }
        if (postDTO.containsKey("price")) {
            existingPost.put("price", postDTO.get("price"));
        }
        
        posts.put(id, existingPost);
        System.out.println("✏️ Updated post with id: " + id);
        
        return existingPost;
    }

    // DELETE /api/posts/{id} - удалить пост
    @DeleteMapping("/{id}")
    public void deletePost(@PathVariable Long id) {
        Map<String, Object> removed = posts.remove(id);
        if (removed == null) {
            throw new RuntimeException("Post not found with id: " + id);
        }
        System.out.println("🗑️ Deleted post with id: " + id);
    }
}