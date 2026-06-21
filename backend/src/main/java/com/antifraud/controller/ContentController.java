package com.antifraud.controller;

import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.FraudCategory;
import com.antifraud.entity.FraudContent;
import com.antifraud.repository.FraudCategoryRepository;
import com.antifraud.repository.UserRepository;
import com.antifraud.repository.FraudContentRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/content")
public class ContentController {

    @Autowired
    private FraudContentRepository contentRepository;

    @Autowired
    private FraudCategoryRepository categoryRepository;

    @Autowired
    private UserRepository userRepository;

    @GetMapping("/list")
    public ApiResponse<Page<FraudContent>> list(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) String keyword) {
        
        Pageable pageable = PageRequest.of(page - 1, size);
        Page<FraudContent> result;

        if (keyword != null && !keyword.isEmpty()) {
            result = contentRepository.searchByKeyword(keyword, pageable);
        } else if (categoryId != null) {
            result = contentRepository.findByCategoryId(categoryId, pageable);
        } else {
            result = contentRepository.findByStatus(1, pageable);
        }

        return ApiResponse.success(result);
    }

    @GetMapping("/detail/{id}")
    public ApiResponse<FraudContent> detail(@PathVariable Long id) {
        return contentRepository.findById(id)
                .map(content -> {
                    // 增加浏览量
                    content.setViewCount(content.getViewCount() + 1);
                    contentRepository.save(content);
                    return ApiResponse.success(content);
                })
                .orElse(ApiResponse.error(404, "内容不存在"));
    }


    @GetMapping("/recommend")
    public ApiResponse<Page<FraudContent>> recommend(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            Authentication authentication) {
        
        Pageable pageable = PageRequest.of(page - 1, size);
        
        // 未登录或无认证信息时，返回最新内容
        if (authentication == null || authentication.getDetails() == null) {
            return ApiResponse.success(contentRepository.findByStatus(1, pageable));
        }
        
        try {
            Long userId = (Long) authentication.getDetails();
            var user = userRepository.findById(userId);
            if (user.isEmpty() || user.get().getProfession() == null || user.get().getProfession().isEmpty()) {
                return ApiResponse.success(contentRepository.findByStatus(1, pageable));
            }
            
            String profession = user.get().getProfession();
            Page<FraudContent> result = contentRepository.findByProfession(profession, pageable);
            
            if (result.isEmpty()) {
                result = contentRepository.findByStatus(1, pageable);
            }
            
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.success(contentRepository.findByStatus(1, pageable));
        }
    }

    @GetMapping("/category/list")
    public ApiResponse<List<FraudCategory>> categoryList() {
        List<FraudCategory> categories = categoryRepository.findByStatusOrderBySortOrderAsc(1);
        return ApiResponse.success(categories);
    }
}
