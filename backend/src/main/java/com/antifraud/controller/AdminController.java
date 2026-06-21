package com.antifraud.controller;
import org.springframework.data.domain.Pageable;
import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.FraudContent;
import com.antifraud.repository.FraudContentRepository;
import com.antifraud.repository.FeedbackRepository;
import com.antifraud.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private FraudContentRepository contentRepository;

    @Autowired
    private FeedbackRepository feedbackRepository;

    @Autowired
    private UserRepository userRepository;

    // 发布内容
    @PostMapping("/content/publish")
    public ApiResponse<FraudContent> publishContent(@RequestBody FraudContent content,
                                                     Authentication authentication) {
        Long adminId = (Long) authentication.getDetails();
        content.setAuthorId(adminId);
        content.setStatus(1);
        contentRepository.save(content);
        return ApiResponse.success("发布成功", content);
    }

    // 编辑内容
    @PutMapping("/content/{id}")
    public ApiResponse<FraudContent> updateContent(@PathVariable Long id,
                                                    @RequestBody FraudContent updated) {
        return contentRepository.findById(id)
                .map(content -> {
                    content.setTitle(updated.getTitle());
                    content.setSummary(updated.getSummary());
                    content.setContent(updated.getContent());
                    content.setCoverImage(updated.getCoverImage());
                    content.setCategoryId(updated.getCategoryId());
                    content.setContentType(updated.getContentType());
                    contentRepository.save(content);
                    return ApiResponse.success("更新成功", content);
                })
                .orElse(ApiResponse.error(404, "内容不存在"));
    }

    // 置顶/取消置顶
    @PutMapping("/content/{id}/pin")
    public ApiResponse<FraudContent> togglePin(@PathVariable Long id) {
        return contentRepository.findById(id)
                .map(content -> {
                    content.setIsPinned(content.getIsPinned() == 0 ? 1 : 0);
                    contentRepository.save(content);
                    return ApiResponse.success(content.getIsPinned() == 1 ? "已置顶" : "已取消置顶", content);
                })
                .orElse(ApiResponse.error(404, "内容不存在"));
    }

    // 下架内容
    @PutMapping("/content/{id}/offline")
    public ApiResponse<FraudContent> offline(@PathVariable Long id) {
        return contentRepository.findById(id)
                .map(content -> {
                    content.setStatus(0);
                    contentRepository.save(content);
                    return ApiResponse.success("已下架", content);
                })
                .orElse(ApiResponse.error(404, "内容不存在"));
    }

    // 管理内容列表（含草稿、下架）
    @GetMapping("/content/list")
    public ApiResponse<Page<FraudContent>> adminContentList(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) Integer status) {
        
        Pageable pageable = PageRequest.of(page - 1, size);
        Page<FraudContent> result;
        
        if (status != null) {
            result = contentRepository.findByStatus(status, pageable);
        } else {
            result = contentRepository.findAll(pageable);
        }
        
        return ApiResponse.success(result);
    }

    // 仪表盘统计
    @GetMapping("/dashboard")
    public ApiResponse<Map<String, Object>> dashboard() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalUsers", userRepository.count());
        stats.put("totalContent", contentRepository.count());
        stats.put("pendingFeedback", feedbackRepository.countByStatus(0));
        stats.put("totalFeedback", feedbackRepository.count());
        return ApiResponse.success(stats);
    }
}
