package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface AcademicYearRepository extends JpaRepository<AcademicYearEntity, Long> {
    Optional<AcademicYearEntity> findByCode(String code);
}
