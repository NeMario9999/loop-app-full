package com.adilkan.demo.controllers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

import com.adilkan.demo.dtos.AuthTokenDTO;
import com.adilkan.demo.entities.AuthToken;
import com.adilkan.demo.exceptions.InvalidCredentialsException;
import com.adilkan.demo.mappers.AuthTokenMapper;
import com.adilkan.demo.requests.LoginRequest;
import com.adilkan.demo.requests.RegisterRequest;
import com.adilkan.demo.services.AuthService;

import java.util.HashMap;
import java.util.Map;

@EnableWebMvc
@CrossOrigin(origins = "*", allowedHeaders = "*")
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private AuthService authService;

    @PostMapping("/login")
    public ResponseEntity<AuthTokenDTO> createAuth(@RequestBody LoginRequest loginRequest) {
        AuthToken authToken = authService.createAuthToken(loginRequest.getUsername(), loginRequest.getPassword());
        if (authToken != null) {
            return ResponseEntity.ok(AuthTokenMapper.toDTO(authToken));
        }
        throw new InvalidCredentialsException();
    }

    @PostMapping("/logout")
    public ResponseEntity<Map<String, Object>> logout(@RequestBody(required = false) String token) {
        // Не выбрасываем ошибку, если токен пустой
        Map<String, Object> response = new HashMap<>();
        response.put("success", true);
        response.put("message", "Logged out successfully");
        return ResponseEntity.ok(response);
    }

    @PostMapping("/refresh")
    public ResponseEntity<AuthTokenDTO> refresh(@RequestBody String token) {
        return ResponseEntity.ok().build();
    }
    
    @PostMapping("/register")
    public ResponseEntity<AuthTokenDTO> register(@RequestBody RegisterRequest registerRequest) {
        AuthToken authToken = authService.registerUser(registerRequest);
        return ResponseEntity.ok(AuthTokenMapper.toDTO(authToken));
    }
}