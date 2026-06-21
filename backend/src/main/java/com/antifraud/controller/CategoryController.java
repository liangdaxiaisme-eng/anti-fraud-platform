package com.antifraud.controller;

import com.antifraud.dto.ApiResponse;
import com.antifraud.entity.FraudCategory;
import com.antifraud.repository.FraudCategoryRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/category")
public class CategoryController {

    @Autowired
    private FraudCategoryRepository categoryRepository;

    // 分类列表
    @GetMapping("/list")
    public ApiResponse<List<FraudCategory>> list() {
        List<FraudCategory> categories = categoryRepository.findAll();
        return ApiResponse.success(categories);
    }

    // 新增分类
    @PostMapping
    public ApiResponse<FraudCategory> create(@RequestBody FraudCategory category) {
        category.setStatus(1);
        categoryRepository.save(category);
        return ApiResponse.success("新增成功", category);
    }

    // 编辑分类
    @PutMapping("/{id}")
    public ApiResponse<FraudCategory> update(@PathVariable Long id, @RequestBody FraudCategory updated) {
        return categoryRepository.findById(id)
                .map(cat -> {
                    cat.setName(updated.getName());
                    cat.setIcon(updated.getIcon());
                    cat.setSortOrder(updated.getSortOrder());
                    categoryRepository.save(cat);
                    return ApiResponse.success("更新成功", cat);
                })
                .orElse(ApiResponse.error(404, "分类不存在"));
    }

    // 删除分类
    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        if (categoryRepository.existsById(id)) {
            categoryRepository.deleteById(id);
            return ApiResponse.success("删除成功", null);
        }
        return ApiResponse.error(404, "分类不存在");
    }
}
