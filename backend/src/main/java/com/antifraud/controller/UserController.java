package com.antifraud.controller;

import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.User;
import com.antifraud.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/user")
public class UserController {

    @Autowired
    private UserRepository userRepository;

    @GetMapping("/list")
    public ApiResponse<Page<User>> list(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "50") Integer size) {

        // 调用 JPA 自带的 findAll 方法进行分页查询
        Page<User> users = userRepository.findAll(PageRequest.of(page - 1, size));
        return ApiResponse.success(users);
    }
}