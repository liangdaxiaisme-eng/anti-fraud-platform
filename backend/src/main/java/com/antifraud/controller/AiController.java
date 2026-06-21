package com.antifraud.controller;

import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.AiConsultation;
import com.antifraud.repository.AiConsultationRepository;
import com.antifraud.service.DeepSeekService;
import com.antifraud.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/ai")
public class AiController {

    @Autowired
    private DeepSeekService deepSeekService;

    @Autowired
    private AiConsultationRepository consultationRepository;

    @Autowired
    private JwtUtil jwtUtil;

    @PostMapping("/chat")
    public ApiResponse<Map<String, Object>> chat(@RequestBody Map<String, String> request,
                                                  Authentication authentication) {
        try {
            String question = request.get("question");
            if (question == null || question.trim().isEmpty()) {
                return ApiResponse.error(400, "请输入您的问题");
            }

            // 调用DeepSeek API
            String answer = deepSeekService.chat(question);

            // 保存咨询记录（如果用户已登录）
            if (authentication != null) {
                Long userId = (Long) authentication.getDetails();
                AiConsultation consultation = new AiConsultation();
                consultation.setUserId(userId);
                consultation.setQuestion(question);
                consultation.setAnswer(answer);
                consultation.setModel("deepseek");
                consultationRepository.save(consultation);
            }

            Map<String, Object> result = new HashMap<>();
            result.put("answer", answer);
            result.put("question", question);
            
            return ApiResponse.success(result);
        } catch (Exception e) {
            return ApiResponse.error(500, "AI服务暂时不可用：" + e.getMessage());
        }
    }

    @GetMapping("/history")
    public ApiResponse<?> history(@RequestParam(defaultValue = "1") Integer page,
                                  @RequestParam(defaultValue = "10") Integer size,
                                  Authentication authentication) {
        Long userId = (Long) authentication.getDetails();
        return ApiResponse.success(
            consultationRepository.findByUserIdOrderByCreatedAtDesc(
                userId, 
                org.springframework.data.domain.PageRequest.of(page - 1, size)
            )
        );
    }
}
