package com.antifraud.repository;

import com.antifraud.entity.FraudCategory;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface FraudCategoryRepository extends JpaRepository<FraudCategory, Long> {
    List<FraudCategory> findByStatusOrderBySortOrderAsc(Integer status);
}
