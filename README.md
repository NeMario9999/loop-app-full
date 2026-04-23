# Loop App - Full-stack приложение

**Студент:** [Ваше имя]

---

## Описание проекта

Loop App — это полнофункциональное веб-приложение для размещения объявлений и обмена сообщениями между пользователями. Проект состоит из фронтенда на Flutter и бэкенда на Spring Boot с базой данных PostgreSQL.

---

## Цели проекта

1. Разработать кроссплатформенное мобильное приложение на Flutter
2. Создать REST API на Spring Boot для обработки запросов
3. Реализовать JWT аутентификацию пользователей
4. Создать доску объявлений с CRUD операциями
5. Реализовать чат в реальном времени между пользователями
6. Настроить безопасное хранение данных (токенов)
7. Интегрировать PostgreSQL базу данных
8. Обеспечить синхронизацию данных между фронтендом и бэкендом
9. Реализовать принципы ООП (инкапсуляция, наследование, полиморфизм)
10. Подготовить проект к презентации и демонстрации

---

## Технологии

| Компонент | Технология |
|-----------|-----------|
| **Frontend** | Flutter 3.x, Dart |
| **Backend** | Spring Boot 3.x, Java 21 |
| **Database** | PostgreSQL / H2 |
| **HTTP Client** | Dio |
| **State Management** | Riverpod |
| **Authentication** | JWT |
| **Real-time** | WebSocket + Polling |

---

## ООП принципы в проекте

### 1. Инкапсуляция

Все классы в проекте используют private поля с публичными getters/setters:

```java
@Entity
public class User {
    @Id
    private Long id;           // private поле
    private String username;
    private String email;
    
    // Публичные методы доступа
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
}
