package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ClassRepository extends JpaRepository<ClassEntity, Long> {
    @EntityGraph(attributePaths = "academicYear")
    List<ClassEntity> findAllByOrderByAcademicYearIdAscNameAsc();

}
