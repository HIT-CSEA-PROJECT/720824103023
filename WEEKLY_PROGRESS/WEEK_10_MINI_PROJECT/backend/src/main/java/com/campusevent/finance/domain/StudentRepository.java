package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface StudentRepository extends JpaRepository<StudentEntity, Long> {
    boolean existsByRegisterNumberIgnoreCase(String registerNumber);

    Optional<StudentEntity> findByRegisterNumberIgnoreCase(String registerNumber);

    @EntityGraph(attributePaths = {"studentClass", "studentClass.academicYear"})
    List<StudentEntity> findAllByActiveTrueOrderByNameAsc();

    @EntityGraph(attributePaths = {"studentClass", "studentClass.academicYear"})
    Optional<StudentEntity> findByIdAndActiveTrue(Long id);

    @EntityGraph(attributePaths = {"studentClass", "studentClass.academicYear"})
    List<StudentEntity> findAllByActiveTrueAndStudentClassIdOrderByNameAsc(Long classId);

    long countByActiveTrueAndStudentClassId(Long classId);

    boolean existsByStudentClassId(Long classId);
}
