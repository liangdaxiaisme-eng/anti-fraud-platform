package com.antifraud.repository;

import com.antifraud.entity.AiKnowledge;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface AiKnowledgeRepository extends JpaRepository<AiKnowledge, Long> {

    @Query("SELECT k FROM AiKnowledge k WHERE " +
           "k.status = 1 AND (" +
           "k.title LIKE %:keyword% OR " +
           "k.content LIKE %:keyword% OR " +
           "k.keywords LIKE %:keyword%)")
    List<AiKnowledge> searchByKeyword(@Param("keyword") String keyword);
}
