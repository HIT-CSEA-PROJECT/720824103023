package com.campusevent.finance.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.math.BigDecimal;

@Entity
@Table(
        name = "event_participants",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_event_participant",
                columnNames = {"event_id", "student_id"}))
public class EventParticipantEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "event_id", nullable = false)
    private CampusEventEntity event;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "student_id", nullable = false)
    private StudentEntity student;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "class_id", nullable = false)
    private ClassEntity participantClass;

    @Column(name = "expected_amount", nullable = false, precision = 12, scale = 2)
    private BigDecimal expectedAmount;

    protected EventParticipantEntity() {
    }

    public EventParticipantEntity(
            CampusEventEntity event,
            StudentEntity student,
            ClassEntity participantClass,
            BigDecimal expectedAmount) {
        this.event = event;
        this.student = student;
        this.participantClass = participantClass;
        this.expectedAmount = expectedAmount;
    }

    public Long getId() {
        return id;
    }

    public CampusEventEntity getEvent() {
        return event;
    }

    public StudentEntity getStudent() {
        return student;
    }

    public ClassEntity getParticipantClass() {
        return participantClass;
    }

    public BigDecimal getExpectedAmount() {
        return expectedAmount;
    }
}
