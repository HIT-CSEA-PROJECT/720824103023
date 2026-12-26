package com.campusevent.finance.domain;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PaymentRepository extends JpaRepository<PaymentEntity, Long> {
    boolean existsByParticipantEventId(Long eventId);
    boolean existsByTransactionReferenceIgnoreCase(String transactionReference);
    @Override
    @EntityGraph(attributePaths = {
            "participant", "participant.event", "participant.event.academicYear",
            "participant.event.classes", "participant.student",
            "participant.student.studentClass",
            "participant.student.studentClass.academicYear",
            "participant.participantClass",
            "participant.participantClass.academicYear"})
    List<PaymentEntity> findAll();

    @EntityGraph(attributePaths = {
            "participant", "participant.event", "participant.event.academicYear",
            "participant.student", "participant.student.studentClass",
            "participant.student.studentClass.academicYear"})
    List<PaymentEntity> findAllByParticipantEventId(Long eventId);

    @EntityGraph(attributePaths = {
            "participant", "participant.event", "participant.event.academicYear",
            "participant.student", "participant.student.studentClass",
            "participant.student.studentClass.academicYear"})
    List<PaymentEntity> findAllByParticipantStudentId(Long studentId);

    @Override
    @EntityGraph(attributePaths = {
            "participant", "participant.event", "participant.event.academicYear",
            "participant.event.classes", "participant.student",
            "participant.student.studentClass",
            "participant.student.studentClass.academicYear"})
    Optional<PaymentEntity> findById(Long id);

    @EntityGraph(attributePaths = {
            "participant", "participant.event", "participant.event.academicYear",
            "participant.student", "participant.student.studentClass",
            "participant.student.studentClass.academicYear",
            "participant.participantClass", "participant.participantClass.academicYear"})
    List<PaymentEntity> findAllByParticipantIdOrderByPaymentDateDescIdDesc(
            Long participantId);

    List<PaymentEntity> findAllByStatus(PaymentStatus status);
}
