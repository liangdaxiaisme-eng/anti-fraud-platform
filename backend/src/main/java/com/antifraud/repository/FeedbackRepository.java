package com.antifraud.repository;

import com.antifraud.entity.Feedback;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FeedbackRepository extends JpaRepository<Feedback, Long> {
    Page<Feedback> findByUserIdOrderByCreatedAtDesc(Long userId, Pageable pageable);
    Page<Feedback> findByStatusOrderByCreatedAtDesc(Integer status, Pageable pageable);
    long countByStatus(Integer status);
}
