package com.antifraud.repository;

import com.antifraud.entity.FraudContent;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface FraudContentRepository extends JpaRepository<FraudContent, Long> {
    
    @Query("SELECT fc FROM FraudContent fc WHERE fc.status = :status ORDER BY fc.isPinned DESC, fc.createdAt DESC")
    Page<FraudContent> findByStatus(@Param("status") Integer status, Pageable pageable);
    
    @Query("SELECT fc FROM FraudContent fc WHERE fc.status = 1 AND fc.categoryId = :categoryId ORDER BY fc.isPinned DESC, fc.createdAt DESC")
    Page<FraudContent> findByCategoryId(@Param("categoryId") Long categoryId, Pageable pageable);
    
    @Query("SELECT fc FROM FraudContent fc WHERE fc.status = 1 AND (fc.title LIKE %:keyword% OR fc.summary LIKE %:keyword%) ORDER BY fc.isPinned DESC, fc.createdAt DESC")
    Page<FraudContent> searchByKeyword(@Param("keyword") String keyword, Pageable pageable);
    
    Page<FraudContent> findByContentTypeAndStatus(Integer contentType, Integer status, Pageable pageable);

    @Query("SELECT fc FROM FraudContent fc WHERE fc.status = 1 AND fc.professionTags LIKE %:profession% ORDER BY fc.isPinned DESC, fc.createdAt DESC")
    Page<FraudContent> findByProfession(@Param("profession") String profession, Pageable pageable);
}
