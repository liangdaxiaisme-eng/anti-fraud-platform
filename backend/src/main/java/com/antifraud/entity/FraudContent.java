package com.antifraud.entity;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "fraud_content")
public class FraudContent {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(length = 500)
    private String summary;

    @Column(columnDefinition = "TEXT")
    private String content;

    @Column(name = "cover_image", length = 500)
    private String coverImage;

    @Column(name = "category_id", nullable = false)
    private Long categoryId;

    @Column(name = "author_id", nullable = false)
    private Long authorId;

    @Column(name = "content_type", nullable = false)
    private Integer contentType = 0; // 0=案例, 1=科普, 2=公告

    @Column(name = "is_pinned", nullable = false)
    private Integer isPinned = 0;

    @Column(name = "profession_tags", length = 500)
    private String professionTags = "";

    @Column(name = "view_count", nullable = false)
    private Integer viewCount = 0;

    @Column(nullable = false)
    private Integer status = 1; // 0=下架, 1=正常, 2=草稿

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    // 修改为 EAGER 并忽略 Hibernate 代理属性，解决 Jackson 序列化崩溃
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "category_id", insertable = false, updatable = false)
    @JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
    private FraudCategory category;

    // 同上，并过滤掉敏感的 password 字段
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "author_id", insertable = false, updatable = false)
    @JsonIgnoreProperties({"hibernateLazyInitializer", "handler", "password"})
    private User author;

    // --- 增加前端强依赖的映射字段 ---
    public String getCategoryName() {
        return category != null ? category.getName() : "未分类";
    }

    public String getAuthorName() {
        return author != null ? author.getNickname() : "管理员";
    }

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}