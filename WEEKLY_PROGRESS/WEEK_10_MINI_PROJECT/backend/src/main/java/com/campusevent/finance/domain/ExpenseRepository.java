package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ExpenseRepository extends JpaRepository<ExpenseEntity, Long> {
    boolean existsByEventId(Long eventId);
    @EntityGraph(attributePaths = {"event", "event.academicYear"})
    List<ExpenseEntity> findAllByEventIdOrderByExpenseDateDesc(Long eventId);

    @EntityGraph(attributePaths = {"event", "event.academicYear"})
    List<ExpenseEntity> findAllByOrderByExpenseDateDesc();
}
