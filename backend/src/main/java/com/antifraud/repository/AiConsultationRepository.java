package com.antifraud.repository;

import com.antifraud.entity.AiConsultation;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AiConsultationRepository extends JpaRepository<AiConsultation, Long> {
    Page<AiConsultation> findByUserIdOrderByCreatedAtDesc(Long userId, Pageable pageable);
}
