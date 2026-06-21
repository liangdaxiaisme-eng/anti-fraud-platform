package com.antifraud.controller;

import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.AiKnowledge;
import com.antifraud.repository.AiKnowledgeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/admin/knowledge")
public class AiKnowledgeController {

    @Autowired
    private AiKnowledgeRepository aiKnowledgeRepository;

    // 知识库列表
    @GetMapping("/list")
    public ApiResponse<Page<AiKnowledge>> list(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size) {
        Pageable pageable = PageRequest.of(page - 1, size);
        return ApiResponse.success(aiKnowledgeRepository.findAll(pageable));
    }

    // 新增知识
    @PostMapping
    public ApiResponse<AiKnowledge> create(@RequestBody AiKnowledge knowledge) {
        knowledge.setStatus(1);
        aiKnowledgeRepository.save(knowledge);
        return ApiResponse.success("新增成功", knowledge);
    }

    // 编辑知识
    @PutMapping("/{id}")
    public ApiResponse<AiKnowledge> update(@PathVariable Long id, @RequestBody AiKnowledge updated) {
        return aiKnowledgeRepository.findById(id)
                .map(k -> {
                    k.setTitle(updated.getTitle());
                    k.setContent(updated.getContent());
                    k.setCategory(updated.getCategory());
                    k.setKeywords(updated.getKeywords());
                    aiKnowledgeRepository.save(k);
                    return ApiResponse.success("更新成功", k);
                })
                .orElse(ApiResponse.error(404, "知识不存在"));
    }

    // 删除知识
    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        if (aiKnowledgeRepository.existsById(id)) {
            aiKnowledgeRepository.deleteById(id);
            return ApiResponse.success("删除成功", null);
        }
        return ApiResponse.error(404, "知识不存在");
    }
}
