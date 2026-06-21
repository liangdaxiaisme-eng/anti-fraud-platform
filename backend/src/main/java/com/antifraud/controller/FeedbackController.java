package com.antifraud.controller;

import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.Feedback;
import com.antifraud.repository.FeedbackRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/feedback")
public class FeedbackController {

    @Autowired
    private FeedbackRepository feedbackRepository;

    @PostMapping("/submit")
    public ApiResponse<Feedback> submit(@RequestBody Map<String, Object> request,
                                        Authentication authentication) {
        Long userId = (Long) authentication.getDetails();
        
        Feedback feedback = new Feedback();
        feedback.setUserId(userId);
        feedback.setContent((String) request.get("content"));
        feedback.setContentId(request.get("contentId") != null ? 
            Long.valueOf(request.get("contentId").toString()) : null);
        feedback.setStatus(0);
        
        feedbackRepository.save(feedback);
        return ApiResponse.success("反馈提交成功", feedback);
    }

    @GetMapping("/my")
    public ApiResponse<Page<Feedback>> myFeedback(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            Authentication authentication) {
        Long userId = (Long) authentication.getDetails();
        return ApiResponse.success(
            feedbackRepository.findByUserIdOrderByCreatedAtDesc(
                userId, PageRequest.of(page - 1, size))
        );
    }

    // 管理员：查看所有反馈
    @GetMapping("/admin/list")
    public ApiResponse<Page<Feedback>> adminList(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(defaultValue = "0") Integer status) {
        return ApiResponse.success(
            feedbackRepository.findByStatusOrderByCreatedAtDesc(
                status, PageRequest.of(page - 1, size))
        );
    }

    // 管理员：回复反馈
    @PostMapping("/admin/reply/{id}")
    public ApiResponse<Feedback> reply(@PathVariable Long id,
                                        @RequestBody Map<String, String> request,
                                        Authentication authentication) {
        Long adminId = (Long) authentication.getDetails();
        
        return feedbackRepository.findById(id)
                .map(feedback -> {
                    feedback.setReply(request.get("reply"));
                    feedback.setRepliedBy(adminId);
                    feedback.setStatus(1);
                    feedbackRepository.save(feedback);
                    return ApiResponse.success("回复成功", feedback);
                })
                .orElse(ApiResponse.error(404, "反馈不存在"));
    }
}
