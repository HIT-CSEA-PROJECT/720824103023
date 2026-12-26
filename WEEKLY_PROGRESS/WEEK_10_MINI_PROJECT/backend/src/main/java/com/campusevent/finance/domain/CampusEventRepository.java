package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CampusEventRepository extends JpaRepository<CampusEventEntity, Long> {
    @EntityGraph(attributePaths = {"academicYear", "classes", "classes.academicYear"})
    List<CampusEventEntity> findAllByOrderByEventDateDesc();

    @Override
    @EntityGraph(attributePaths = {"academicYear", "classes", "classes.academicYear"})
    Optional<CampusEventEntity> findById(Long id);

    boolean existsByClassesId(Long classId);
}
