package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface EventParticipantRepository
        extends JpaRepository<EventParticipantEntity, Long> {
    boolean existsByEventIdAndStudentId(Long eventId, Long studentId);
    void deleteAllByEventId(Long eventId);
    Optional<EventParticipantEntity> findByEventIdAndStudentId(
            Long eventId,
            Long studentId);

    @EntityGraph(attributePaths = {
            "event", "event.academicYear", "student", "student.studentClass",
            "student.studentClass.academicYear", "participantClass",
            "participantClass.academicYear"})
    List<EventParticipantEntity> findAllByEventId(Long eventId);

    @EntityGraph(attributePaths = {
            "event", "event.academicYear", "student", "student.studentClass",
            "student.studentClass.academicYear", "participantClass",
            "participantClass.academicYear"})
    List<EventParticipantEntity> findAllByStudentId(Long studentId);

    @Override
    @EntityGraph(attributePaths = {
            "event", "event.academicYear", "event.classes",
            "student", "student.studentClass", "student.studentClass.academicYear",
            "participantClass", "participantClass.academicYear"})
    Optional<EventParticipantEntity> findById(Long id);
}
